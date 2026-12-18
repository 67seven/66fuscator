local Deserializer = dofile("Bytecode Library/Bytecode/Deserializer.lua")
local Serializer = dofile("Bytecode Library/Bytecode/Serializer.lua")
local BitCompat = dofile("src/66main/BitCompat.lua")

local d = Deserializer.new("examples/hello.luac")
local chunk = d:DecodeFile()
assert(#chunk.Instructions > 0, "no instructions decoded")

local ctx = {
    PrimaryXorKey = 0x5A,
    ChunkSteps = {0,2,3,4},  -- ParameterCount, Instructions, Constants, Functions
    ConstantMapping = {1,2,3,4},
    HeadChunk = chunk,
}
local s = Serializer.new(ctx, {}, {})
local bytes = s:SerializeLChunk(chunk, false)
assert(#bytes > 0, "serializer produced no bytes")

local pc = bytes[1] + bytes[2]*256
local raw = BitCompat.bxor(pc, 0x5A)
print("serialized " .. #bytes .. " bytes; first int16 ^ key = " .. pc .. " => paramcount ~ " .. raw)
print("roundtrip_smoke OK under " .. _VERSION)
