local Deserializer = {}
Deserializer.__index = Deserializer

function Deserializer.new(bytecode)
    return setmetatable({ bytecode = bytecode, Pos = 1 }, Deserializer)
end

function Deserializer:ReadByte()
    local b = string.byte(self.bytecode, self.Pos)
    self.Pos = self.Pos + 1
    return b or 0
end

function Deserializer:DecodeFile()
    -- Placeholder; will be replaced by the gBits*/gLEB128 logic in VMStrings.VMP1
    return { Instructions = {}, Constants = {}, Functions = {} }
end

return Deserializer
