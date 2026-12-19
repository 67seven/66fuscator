local Opcodes = dofile("src/66main/Opcodes/init.lua")
local Chunk = dofile("Bytecode Library/IR/Chunk.lua")
local Instruction = dofile("Bytecode Library/IR/Instruction.lua")

-- Jmp mutate
local jmp = Opcodes.Jmp.Jmp.new()
local chunk = Chunk.new()
chunk.Instructions = { {}, {} }
local ins = Instruction.new(chunk, "Jmp")
ins.PC = 5
ins.B = -2
jmp:Mutate(ins)
assert(ins.B == 5 + (-2) + 1, "Jmp mutate: B="..ins.B.." expected 4")

-- Lt variants: A == 0 check
for _, t in ipairs({
    {B = 1, C = 1, expect = Opcodes.Lt.Lt},
    {B = 300, C = 1, expect = Opcodes.Lt.LtB},
    {B = 1, C = 300, expect = Opcodes.Lt.LtC},
    {B = 300, C = 300, expect = Opcodes.Lt.LtBC},
}) do
    local matched = nil
    for _, cls in ipairs(Opcodes.Lt.All) do
        if cls.new():IsInstruction({ OpCode="Lt", A=0, B=t.B, C=t.C }) then
            matched = cls; break
        end
    end
    assert(matched == t.expect, "Lt B="..t.B.." C="..t.C.." matched wrong class")
    assert(not t.expect.new():IsInstruction({ OpCode="Lt", A=5, B=t.B, C=t.C }),
           "Lt shouldn't match A!=0")
end

-- TForLoop mutate
local tfl = Opcodes.TForLoop.TForLoop.new()
ins = Instruction.new(chunk, "TForLoop")
tfl:Mutate(ins)
assert(ins.InstructionType == 3, "TForLoop InstructionType should become AsBxC (3)")

print("control_smoke OK under " .. _VERSION)
