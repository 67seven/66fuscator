-- Lua 5.1 port target for geniussolution.Bytecode_Library.Bytecode.Serializer
local Serializer = {}
Serializer.__index = Serializer

function Serializer.new(context, settings, virtuals)
    return setmetatable({ context = context, settings = settings, virtuals = virtuals }, Serializer)
end

function Serializer:SerializeLChunk(chunk)
    -- TODO: port from Serializer.cs once provided
    return ""
end

return Serializer
