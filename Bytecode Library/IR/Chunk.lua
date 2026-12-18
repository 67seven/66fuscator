local Chunk = {}
Chunk.__index = Chunk
function Chunk.new()
    return setmetatable({
        Instructions = {}, Constants = {}, Functions = {},
        InstructionMap = {}, HasAntiTamper = false, PrototypeId = 0,
        StackSize = 0, ObfuscatedEnvironmentNames = {}
    }, Chunk)
end
function Chunk:UpdateMappings() end
return Chunk
