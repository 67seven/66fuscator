local Deserializer = dofile("Bytecode Library/Bytecode/Deserializer.lua")
local Serializer = dofile("Bytecode Library/Bytecode/Serializer.lua")
local Instruction = dofile("Bytecode Library/IR/Instruction.lua")
local Opcodes = dofile("src/66main/Opcodes/init.lua")
local BitCompat = dofile("src/66main/BitCompat.lua")

local d = Deserializer.new("tests/fixtures/cond2.luac")
local chunk = d:DecodeFile()
print("deserialized:", #chunk.Instructions, "instructions,", #chunk.Constants, "constants")

math.randomseed(12345)
local PrimaryXorKey = 0x5A
local ctx = {
    PrimaryXorKey = PrimaryXorKey,
    ChunkSteps = {0, 2, 3, 4},
    ConstantMapping = {0, 1, 2, 3},
    HeadChunk = chunk,
}

local prologueOps = {
    "PrepEnv", "PrepTop", "PrepLUpvals", "PrepVararg", "PrepPCount",
    "PrepStack", "PrepArgs", "PrepConsts", "PrepProtos", "PrepArgs", "PrepParams",
}
local orig = chunk.Instructions
local newIns = {}
for _, op in ipairs(prologueOps) do newIns[#newIns+1] = Instruction.new(chunk, op) end
newIns[#newIns+1] = Instruction.new(chunk, "PrepStackArgs")
for _, ins in ipairs(orig) do newIns[#newIns+1] = ins end
chunk.Instructions = newIns
chunk:UpdateMappings()

local classes = Opcodes.All
local virtuals = {}
for _, ins in ipairs(chunk.Instructions) do
    local matched = nil
    for _, cls in ipairs(classes) do
        local v = cls.new()
        if v:IsInstruction(ins) then matched = v; break end
    end
    if not matched then
        error("no VOpcode for " .. tostring(ins.OpCode) .. " B="..ins.B.." C="..ins.C)
    end
    local existing = nil
    for _, v in ipairs(virtuals) do
        if v.OpName == matched.OpName and v.OverrideString == matched.OverrideString then
            existing = v; break
        end
    end
    if not existing then
        matched.VIndex = #virtuals
        virtuals[#virtuals+1] = matched
        existing = matched
    end
    ins.CustomData = { Opcode = existing, WrittenOpcode = nil, Preprocessed = false, NopAfterMutate = false, Mutated = false }
end
print("unique virtuals:", #virtuals)

local s = Serializer.new(ctx, {}, virtuals)
local bytes = s:SerializeLChunk(chunk, true)
print("serialized:", #bytes, "bytes")

-- Decode back via the runtime's gBits* reader (with PrimaryXorKey XOR)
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

local pc = BitCompat.bxor(gBits16(), PrimaryXorKey)
print("decoded ParameterCount:", pc)
local insCount = gLEB128()
local decodedIns = {}
for i = 1, insCount do
    local desc = gBits8()
    local isData = BitCompat.band(desc, 1)
    if isData == 0 then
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
        if exp == 0 then
            decodedConst[i] = sign * frac * 2^(-1022)
        elseif exp == 2047 then
            decodedConst[i] = (frac == 0) and (sign * (1/0)) or (0/0)
        else
            decodedConst[i] = sign * (1 + frac / 2^52) * 2^(exp - 1023)
        end
    elseif ctype == 3 then
        local tamper = gBits8()
        if tamper == 1 then decodedConst[i] = {}
        else decodedConst[i] = readString() end
    end
end
print("decoded:", insCount, "ins,", constCount, "consts")
print("first ins fields:", decodedIns[1][1], decodedIns[1][2], decodedIns[1][3], decodedIns[1][4])
for i, c in ipairs(decodedConst) do print("  Const["..i.."] =", c) end

-- Register indices in the VM's Inst table
local OP_ENUM, OP_A, OP_B, OP_C = 1, 2, 3, 4

-- Build inline dispatch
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

local vmSource = [[
return function(Chunk, Env, GetFEnv, Unpack, Select, Instr, Const, Proto, Params, ...)
    local InstrPoint = 1
    local Stk = {}
    local Top = -1
    local Args, PCount, Vararg, Varargsz, Lupvals = {}, 0, {}, 0, {}
    local Inst, Enum
    local Abs = math.abs
    local function _R(...) return {...}, Select('#', ...) end
    while InstrPoint <= #Instr do
        Inst = Instr[InstrPoint]
        Enum = Inst[1]
]] .. table.concat(bodyLines, "\n") .. [[

        InstrPoint = InstrPoint + 1
    end
end
]]

local loadFn, err = loadstring(vmSource)
if not loadFn then print("load error:", err); print(vmSource); os.exit(1) end
local vmFn = loadFn()

local ChunkTable = { [91]=decodedConst, [92]={}, [93]=decodedIns, [94]=pc }
local ok, e2 = pcall(vmFn, ChunkTable, _G, getfenv, unpack, select, decodedIns, decodedConst, {}, pc, "dummy_arg")
if ok then print("execute_smoke OK under " .. _VERSION)
else print("execute_smoke FAILED:", e2) end
