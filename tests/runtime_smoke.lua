local VMRuntime = dofile("src/66main/VM Generation/VMRuntime.lua")
local VMStrings = dofile("src/66main/VM Generation/VMStrings.lua")
local Compression = dofile("src/66main/VM Generation/Compression.lua")
local Opcodes = dofile("src/66main/Opcodes/init.lua")
local Opcode = dofile("Bytecode Library/IR/Opcode.lua")
local InstructionType = dofile("Bytecode Library/IR/InstructionType.lua")
local Instruction = dofile("Bytecode Library/IR/Instruction.lua")
local Constant = dofile("Bytecode Library/IR/Constant.lua")

assert(Opcode.Move == 0)
assert(Opcode.Add == 12)
assert(Opcode.Jmp == 29)
assert(Opcode.Closure == 43)
assert(Opcode.Dynamic == 99)
assert(InstructionType.ABC == 0 and InstructionType.AsBx == 2 and InstructionType.Data == 5)
assert(Constant.ConstantType.String == 3)

local chunk = { Instructions={}, Constants={}, Functions={}, ParameterCount=0,
    UpdateMappings=function() end }
chunk.Constants[1] = Constant.new("hello", Constant.ConstantType.String)

local ins = Instruction.new(chunk, Opcode.Add)
ins.A, ins.B, ins.C = 0, 1, 2
chunk.Instructions[1] = ins

local Serializer = dofile("Bytecode Library/Bytecode/Serializer.lua")
local ctx = {
    PrimaryXorKey = 0x5A,
    ChunkSteps = {0,2,3,4}, -- ParameterCount, Instructions, Constants, Functions
    ConstantMapping = {1,2,3,4},
    HeadChunk = chunk,
}
local s = Serializer.new(ctx, {}, {})
local bytes = s:SerializeLChunk(chunk, false)
assert(#bytes > 0, "serializer produced no bytes")
print("runtime_smoke OK under " .. _VERSION .. ", serialized " .. #bytes .. " bytes")
