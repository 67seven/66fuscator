-- Lua 5.1 port target for geniussolution.Bytecode_Library.Bytecode.Deserializer
local Deserializer = {}
Deserializer.__index = Deserializer

function Deserializer.new(bytecode)
    return setmetatable({ bytecode = bytecode }, Deserializer)
end

function Deserializer:DecodeFile()
    -- TODO: port from Deserializer.cs once provided
    return { Instructions = {}, Constants = {}, Functions = {} }
end

return Deserializer
