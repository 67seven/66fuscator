local Opcodes = dofile("src/66main/Opcodes/init.lua")
local Chunk = dofile("Bytecode Library/IR/Chunk.lua")
local Instruction = dofile("Bytecode Library/IR/Instruction.lua")

-- Le variants
for _, t in ipairs({
    {B=1, C=1, expect=Opcodes.Le.Le},
    {B=300, C=1, expect=Opcodes.Le.LeB},
    {B=1, C=300, expect=Opcodes.Le.LeC},
    {B=300, C=300, expect=Opcodes.Le.LeBC},
}) do
    local matched
    for _, cls in ipairs(Opcodes.Le.All) do
        if cls.new():IsInstruction({ OpCode="Le", A=0, B=t.B, C=t.C }) then matched = cls; break end
    end
    assert(matched == t.expect, "Le mismatch")
end

-- Le mutate folds next Jmp
local chunk = Chunk.new()
local nextJmp = Instruction.new(chunk, "Jmp"); nextJmp.B = 3
chunk.Instructions = { {}, nextJmp, {} }

local le = Opcodes.Le.Le.new()
local ins = Instruction.new(chunk, "Le"); ins.A = 0; ins.B = 5; ins.C = 7; ins.PC = 2
le:Mutate(ins)
assert(ins.A == 5, "A should be 5, got " .. ins.A)
assert(ins.B == 2 + 3 + 2, "B should be 7, got " .. ins.B)
assert(ins.InstructionType == 3, "should become AsBxC")

-- Unary
local u = Opcodes.Unary.Unm.new()
assert(u:IsInstruction({ OpCode="Unm" }))
assert(u.OverrideString == "Stk[Inst[OP_A]]=-Stk[Inst[OP_B]];")

local n = Opcodes.Unary.Not.new()
assert(n:IsInstruction({ OpCode="Not" }))
assert(n.OverrideString == "Stk[Inst[OP_A]]=(not Stk[Inst[OP_B]]);")

local l = Opcodes.Unary.Len.new()
assert(l:IsInstruction({ OpCode="Len" }))
assert(l.OverrideString == "Stk[Inst[OP_A]]=#Stk[Inst[OP_B]];")

-- Concat
local cs = Opcodes.Unary.ConcatSingle.new()
assert(cs:IsInstruction({ OpCode="Concat", B=1, C=2 }))
assert(not cs:IsInstruction({ OpCode="Concat", B=1, C=3 }))
assert(cs.OverrideString == "local B=Inst[OP_B];Stk[Inst[OP_A]] = Stk[B] .. Stk[B+1];")

local cm = Opcodes.Unary.ConcatMulti.new()
assert(cm:IsInstruction({ OpCode="Concat", B=1, C=3 }))
assert(not cm:IsInstruction({ OpCode="Concat", B=1, C=2 }))

print("le_unary_smoke OK under " .. _VERSION)
