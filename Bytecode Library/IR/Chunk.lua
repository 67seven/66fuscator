local Chunk = {}
Chunk.__index = Chunk

local CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"

local function randomString(len)
    local t = {}
    for i = 1, len do
        local idx = math.random(1, #CHARS)
        t[i] = CHARS:sub(idx, idx)
    end
    return table.concat(t)
end

local function randInt(a, b)
    return math.random(a, b)
end

function Chunk.new()
    local self = setmetatable({
        Name = "", Line = 0, LastLine = 0,
        UpvalueCount = 0, ParameterCount = 0, VarargFlag = 0, StackSize = 0,
        CurrentOffset = 0, CurrentParamOffset = 0,
        Instructions = {}, InstructionMap = {},
        Constants = {}, ConstantMap = {},
        Functions = {}, FunctionMap = {},
        Upvalues = {},
        FinalAntiTamperInstruction = nil,
        PrototypeId = 0,
        HasAntiTamper = false,
        ObfuscatedEnvironmentNames = {},
    }, Chunk)

    for _, name in ipairs({ "math","string","table","coroutine","debug","os","task","buffer","bit","bit32" }) do
        self.ObfuscatedEnvironmentNames[name] = randomString(randInt(2, 12))
    end
    return self
end

function Chunk:UpdateMappings()
    self.InstructionMap = {}
    self.ConstantMap = {}
    self.FunctionMap = {}
    for i, ins in ipairs(self.Instructions) do
        ins.PC = i - 1
        self.InstructionMap[ins] = i - 1
    end
    for i, c in ipairs(self.Constants) do self.ConstantMap[c] = i - 1 end
    for i, f in ipairs(self.Functions) do self.FunctionMap[f] = i - 1 end
end

Chunk.String = randomString

return Chunk
