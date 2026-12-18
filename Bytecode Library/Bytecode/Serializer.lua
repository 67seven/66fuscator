local Serializer = {}
Serializer.__index = Serializer

local ConstantType = { Boolean = 0, Number = 1, String = 2 }
local InstructionType = { ABC = 0, ABx = 1, AsBx = 2, AsBxC = 3, Data = 4 }
local ChunkStep = { ParameterCount = 0, StringTable = 1, Instructions = 2, Constants = 3, Functions = 4, LineInfo = 5, StepCount = 6 }

function Serializer.new(context, settings, virtuals)
    return setmetatable({ context = context, settings = settings, virtuals = virtuals }, Serializer)
end

function Serializer:SerializeLChunk(chunk, factorXor)
    if factorXor == nil then factorXor = true end
    local ctx = self.context
    local bytes = {}
    local function pushByte(b)
        if factorXor then b = b ~ ctx.PrimaryXorKey end
        bytes[#bytes+1] = b
    end
    local function pushBytes(arr)
        for _, b in ipairs(arr) do pushByte(b) end
    end
    local function int32(i)
        local sign = 1
        if i < 0 then sign = -1; i = -i end
        local out = {}
        for k = 1, 4 do out[k] = i % 256; i = math.floor(i / 256) end
        pushBytes(out)
    end
    local function int16(i)
        if i < 0 then i = i + 65536 end
        pushBytes({ i % 256, math.floor(i / 256) % 256 })
    end
    local function writeNumber(d)
        -- IEEE-754 little endian via string.pack if available; fallback not needed on Lua 5.1 for smoke
        if string.pack then
            local s = string.pack("<d", d)
            local out = {}
            for k = 1, #s do out[k] = string.byte(s, k) end
            pushBytes(out)
        else
            error("float serialization requires string.pack (Lua 5.3+) or a pure 5.1 IEEE-754 encoder")
        end
    end
    local function writeU24(u24)
        for k = 0, 2 do pushByte(math.floor(u24 / (2 ^ (8*k))) % 256) end
    end
    local function writeULEB128(v)
        repeat
            local b = v % 128
            v = math.floor(v / 128)
            if v ~= 0 then b = b + 128 end
            pushByte(b)
        until v == 0
    end
    local function writeString(s)
        local sb = {}
        for k = 1, #s do sb[k] = string.byte(s, k) end
        int32(#sb)
        for _, b in ipairs(sb) do if factorXor then b = b ~ ctx.PrimaryXorKey end; bytes[#bytes+1] = b end
    end

    chunk:UpdateMappings()

    local function serializeInstruction(inst)
        if inst.InstructionType == InstructionType.Data then
            pushByte(1); return
        end
        if inst.UpdateReferences then inst:UpdateReferences() end
        local cData = inst.CustomData
        local opCode = inst.OpCode
        if cData then
            local v = cData.Opcode
            opCode = v.VIndex
            if not inst.Mutated and not cData.Preprocessed then
                cData.Mutated = true; inst.Mutated = true
                if v.Mutate then v:Mutate(inst) end
            end
            if cData.NopAfterMutate then opCode = 1 end
        end

        if inst.HasObfuscation then
            local t = inst.ObfuscationType
            if t == "ShuffleAB" then inst.B, inst.A = inst.A, inst.B
            elseif t == "ShuffleAC" then inst.C, inst.A = inst.A, inst.C
            elseif t == "ShuffleABC" then inst.C, inst.A, inst.B = inst.A, inst.B, inst.C
            elseif t == "ShuffleBAC" then inst.B, inst.A, inst.C = inst.A, inst.C, inst.B
            elseif t == "ShuffleBC" then inst.C, inst.B = inst.B, inst.C
            -- Redirect/ResetOpcodeData/RegisterReload/DynamicHandler/Polymorphic require
            -- the instruction sequence; port those cases when you paste the corresponding opcodes.
            end
        end

        local it = inst.InstructionType
        pushByte(it * 2)
        writeULEB128(opCode)
        int16(inst.A)

        local b, c = inst.B, inst.C
        if it == InstructionType.AsBx then
            b = b + 65536; int32(b)
        elseif it == InstructionType.AsBxC then
            b = b + 65536; int32(b); writeU24(c); int16(inst.E); int32(inst.F)
        elseif it == InstructionType.ABC then
            writeU24(b); writeU24(c); int16(inst.E); int32(inst.F)
        elseif it == InstructionType.ABx then
            int32(b)
        end
    end

    for i = 0, ChunkStep.StepCount - 1 do
        local step = ctx.ChunkSteps[i + 1]
        if step == ChunkStep.ParameterCount then
            int16(chunk.ParameterCount)
        elseif step == ChunkStep.Constants then
            int32(#chunk.Constants)
            for _, c in ipairs(chunk.Constants) do
                pushByte(ctx.ConstantMapping[c.Type + 1])
                if c.Type == ConstantType.Boolean then
                    pushByte(c.Data and 1 or 0)
                elseif c.Type == ConstantType.Number then
                    writeNumber(c.Data)
                elseif c.Type == ConstantType.String then
                    if c.TamperConstant then pushByte(1)
                    else pushByte(0); writeString(c.Data) end
                end
            end
        elseif step == ChunkStep.Instructions then
            writeULEB128(#chunk.Instructions)
            for _, ins in ipairs(chunk.Instructions) do serializeInstruction(ins) end
        elseif step == ChunkStep.Functions then
            writeULEB128(#chunk.Functions)
            for _, c in ipairs(chunk.Functions) do
                -- nested chunks are already XORed by parent, so factorXor=false for inner bytes
                local inner = self:SerializeLChunk(c, false)
                for _, b in ipairs(inner) do pushByte(b) end
            end
        end
    end

    return bytes
end

return Serializer
