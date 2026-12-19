local Opcodes = dofile("src/66main/Opcodes/init.lua")
local Chunk = dofile("Bytecode Library/IR/Chunk.lua")
local Instruction = dofile("Bytecode Library/IR/Instruction.lua")

-- Eq variants
for _, t in ipairs({
    {B=1, C=1, expect=Opcodes.Eq.Eq},
    {B=300, C=1, expect=Opcodes.Eq.EqB},
    {B=1, C=300, expect=Opcodes.Eq.EqC},
    {B=300, C=300, expect=Opcodes.Eq.EqBC},
}) do
    local matched
    for _, cls in ipairs(Opcodes.Eq.All) do
        if cls.new():IsInstruction({ OpCode="Eq", A=0, B=t.B, C=t.C }) then matched = cls; break end
    end
    assert(matched == t.expect, "Eq mismatch")
end

-- Test variants
for _, t in ipairs({
    {C=0, expect=Opcodes.Test.Test},
    {C=1, expect=Opcodes.Test.TestC},
}) do
    local matched
    for _, cls in ipairs(Opcodes.Test.All) do
        if cls.new():IsInstruction({ OpCode="Test", A=1, C=t.C }) then matched = cls; break end
    end
    assert(matched == t.expect, "Test mismatch")
end

-- TestSet variants
for _, t in ipairs({
    {C=0, expect=Opcodes.Test.TestSet},
    {C=1, expect=Opcodes.Test.TestSetC},
}) do
    local matched
    for _, cls in ipairs(Opcodes.Test.All) do
        if cls.new():IsInstruction({ OpCode="TestSet", A=1, C=t.C }) then matched = cls; break end
    end
    assert(matched == t.expect, "TestSet mismatch")
end

-- ForPrep / ForLoop mutate
local chunk = Chunk.new()
local nextJmp = Instruction.new(chunk, "Jmp"); nextJmp.B = 5
chunk.Instructions = { {}, nextJmp, {} }

local fp = Opcodes.For.ForPrep.new()
local ins = Instruction.new(chunk, "ForPrep"); ins.PC = 3; ins.B = -2
fp:Mutate(ins)
assert(ins.B == 3 + (-2) + 1)

local fl = Opcodes.For.ForLoop.new()
ins = Instruction.new(chunk, "ForLoop"); ins.PC = 8; ins.B = -5
fl:Mutate(ins)
assert(ins.B == 8 + (-5) + 1)

print("flow_smoke OK under " .. _VERSION)
