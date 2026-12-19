local Deserializer = dofile("Bytecode Library/Bytecode/Deserializer.lua")
local Serializer = dofile("Bytecode Library/Bytecode/Serializer.lua")
local Instruction = dofile("Bytecode Library/IR/Instruction.lua")
local Opcodes = dofile("src/66main/Opcodes/init.lua")
local BitCompat = dofile("src/66main/BitCompat.lua")

local inputFile = (arg and arg[1]) or "examples/hello.luac"

local d = Deserializer.new(inputFile)
local chunk = d:DecodeFile()
print("deserialized:", #chunk.Instructions, "instructions,", #chunk.Constants, "constants,", #chunk.Functions, "functions")

math.randomseed(12345)
local PrimaryXorKey = 0x5A
local ctx = {
    PrimaryXorKey = PrimaryXorKey,
    ChunkSteps = {0, 2, 3, 4},
    ConstantMapping = {0, 1, 2, 3},
    HeadChunk = chunk,
    InstructionMapping = {},
}

local prologueOps = {
    "PrepEnv", "PrepTop", "PrepLUpvals", "PrepVararg", "PrepPCount",
    "PrepStack", "PrepArgs", "PrepConsts", "PrepProtos", "PrepArgs", "PrepParams",
}
local function prependPrologue(ch)
    local orig = ch.Instructions
    local newIns = {}
    for _, op in ipairs(prologueOps) do newIns[#newIns+1] = Instruction.new(ch, op) end
    newIns[#newIns+1] = Instruction.new(ch, "PrepVarargSize")  -- runs after PrepParams
    newIns[#newIns+1] = Instruction.new(ch, "PrepStackArgs")   -- runs after PrepVarargSize
    for _, ins in ipairs(orig) do newIns[#newIns+1] = ins end
    ch.Instructions = newIns
    ch:UpdateMappings()
    for _, f in ipairs(ch.Functions) do prependPrologue(f) end
end
prependPrologue(chunk)

local classes = Opcodes.All
local virtuals = {}
local virtualByName = {}
local function assignVirtuals(ch)
    for _, ins in ipairs(ch.Instructions) do
        local matched = nil
        for _, cls in ipairs(classes) do
            local v = cls.new()
            if v:IsInstruction(ins) then matched = v; break end
        end
        if not matched then
            error("no VOpcode for " .. tostring(ins.OpCode) .. " B="..ins.B.." C="..ins.C)
        end
        local existing = virtualByName[matched.OpName]
        if not existing then
            matched.VIndex = #virtuals
            virtuals[#virtuals+1] = matched
            existing = matched
            virtualByName[matched.OpName] = matched
        end
        ins.CustomData = { Opcode = existing, WrittenOpcode = nil, Preprocessed = false, NopAfterMutate = false, Mutated = false }
    end
    for _, f in ipairs(ch.Functions) do assignVirtuals(f) end
end
assignVirtuals(chunk)
print("unique virtuals:", #virtuals)

for name, v in pairs(virtualByName) do ctx.InstructionMapping[name] = v end

local s = Serializer.new(ctx, {}, virtuals)
local bytes = s:SerializeLChunk(chunk, true)
print("serialized:", #bytes, "bytes")

local Pos = 1
local function gBits8() local b = BitCompat.bxor(bytes[Pos], PrimaryXorKey); Pos = Pos + 1; return b end
local function gBits16()
    local w = BitCompat.bxor(bytes[Pos], PrimaryXorKey)
    local x = BitCompat.bxor(bytes[Pos+1], PrimaryXorKey)
    Pos = Pos + 2
    return x*256 + w
end
local function gBits32()
    local w = BitCompat.bxor(bytes[Pos], PrimaryXorKey)
    local x = BitCompat.bxor(bytes[Pos+1], PrimaryXorKey)
    local y = BitCompat.bxor(bytes[Pos+2], PrimaryXorKey)
    local z = BitCompat.bxor(bytes[Pos+3], PrimaryXorKey)
    Pos = Pos + 4
    return z*16777216 + y*65536 + x*256 + w
end
local function readU24()
    local v = 0
    for i = 0, 2 do
        v = v + BitCompat.lshift(BitCompat.bxor(bytes[Pos], PrimaryXorKey), 8*i)
        Pos = Pos + 1
    end
    return v
end
local function gLEB128()
    local result, shift = 0, 0
    local bv
    repeat
        bv = BitCompat.bxor(bytes[Pos], PrimaryXorKey); Pos = Pos + 1
        result = result + BitCompat.band(bv, 127) * 2^shift
        shift = shift + 7
    until BitCompat.band(bv, 128) == 0
    return result
end
local function readString()
    local len = gBits32()
    local out = {}
    for i = 1, len do out[i] = string.char(BitCompat.bxor(bytes[Pos], PrimaryXorKey)); Pos = Pos + 1 end
    return table.concat(out)
end

local function decodeChunk()
    local params = BitCompat.bxor(gBits16(), PrimaryXorKey)
    local insCount = gLEB128()
    local decodedIns = {}
    for i = 1, insCount do
        local desc = gBits8()
        if BitCompat.band(desc, 1) == 0 then
            local typ = math.floor(desc / 2) % 4
            local enumIdx = gLEB128()
            local A = gBits16()
            local ins = { [1]=enumIdx, [2]=A }
            if typ == 0 then ins[3] = readU24(); ins[4] = readU24(); ins[5] = gBits16(); ins[6] = gBits32()
            elseif typ == 1 then ins[3] = gBits32()
            elseif typ == 2 then ins[3] = gBits32() - 65536
            elseif typ == 3 then ins[3] = gBits32() - 65536; ins[4] = readU24(); ins[5] = gBits16(); ins[6] = gBits32() end
            decodedIns[i] = ins
        end
    end
    local constCount = gBits32()
    local decodedConst = {}
    for i = 1, constCount do
        local ctype = gBits8()
        if ctype == 1 then decodedConst[i] = (gBits8() ~= 0)
        elseif ctype == 2 then
            local lo, hi = gBits32(), gBits32()
            local sign = (hi >= 2^31) and -1 or 1
            if sign < 0 then hi = hi - 2^31 end
            local exp = math.floor(hi / 2^20)
            local frac = (hi % 2^20) * 2^32 + lo
            if exp == 0 then decodedConst[i] = sign * frac * 2^(-1022)
            elseif exp == 2047 then decodedConst[i] = (frac == 0) and (sign * (1/0)) or (0/0)
            else decodedConst[i] = sign * (1 + frac / 2^52) * 2^(exp - 1023) end
        elseif ctype == 3 then
            local tamper = gBits8()
            if tamper == 1 then decodedConst[i] = {}
            else decodedConst[i] = readString() end
        end
    end
    local fnCount = gLEB128()
    local decodedFns = {}
    for i = 1, fnCount do
        decodedFns[i] = decodeChunk()
    end
    return { [93]=decodedIns, [91]=decodedConst, [92]=decodedFns, [94]=params }
end

local decodedRoot = decodeChunk()
print("decoded root:", #decodedRoot[93], "ins,", #decodedRoot[91], "consts,", #decodedRoot[92], "fn")

-- Build VM dispatch (OpClosure body references Wrap as upvalue)
local OP_ENUM, OP_A, OP_B, OP_C = 1, 2, 3, 4
local bodyLines = {}
for _, v in ipairs(virtuals) do
    local body = v:GetObfuscated(ctx)
    body = body:gsub("OP_ENUM", tostring(OP_ENUM))
    body = body:gsub("OP_A", tostring(OP_A))
    body = body:gsub("OP_B", tostring(OP_B))
    body = body:gsub("OP_BX", tostring(OP_B))
    body = body:gsub("OP_C", tostring(OP_C))
    body = body:gsub("OP_E", "5")
    body = body:gsub("OP_F", "6")
    body = body:gsub("OP_DATA", "7")
    body = body:gsub("CONST_CHUNK", "91")
    body = body:gsub("PROTO_CHUNK", "92")
    body = body:gsub("INSTR_CHUNK", "93")
    body = body:gsub("PARAMS_CHUNK", "94")
    bodyLines[#bodyLines+1] = "if Enum == " .. v.VIndex .. " then " .. body .. " end"
end
local dispatchSrc = table.concat(bodyLines, "\n")

-- Wrap-based recursive VM
local vmSource = [[
return function(RootChunk, Env0, GetFEnv, Unpack, Select, Abs)
    local Lupvals = {}
    local function _R(...) return {...}, Select("#", ...) end
    local function Wrap(Chunk, Upvalues)
        local Instr = Chunk[93]
        local Const = Chunk[91]
        local Proto = Chunk[92]
        local Params = Chunk[94]
        return function(...)
            local Env, Stk, Top, InstrPoint, Inst, Enum
            local Args, PCount, Vararg, Varargsz
            Env = Env0
            Stk = {}
            Top = -1
            InstrPoint = 1
            Args = {...}
            PCount = Select('#', ...) - 1
            Vararg = {}
            Varargsz = 0
            while InstrPoint <= #Instr do
                Inst = Instr[InstrPoint]
                Enum = Inst[1]
]] .. dispatchSrc .. [[

                InstrPoint = InstrPoint + 1
            end
        end
    end
    local root = Wrap(RootChunk, {})
    return root()
end
]]

local loadFn, err = loadstring(vmSource)
if not loadFn then print("load error:", err); os.exit(1) end
local vmFn = loadFn()


local ok, e2 = pcall(vmFn, decodedRoot, _G, getfenv, unpack, select, math.abs)
if ok then print("execute_smoke OK under " .. _VERSION)
else print("execute_smoke FAILED:", e2) end
