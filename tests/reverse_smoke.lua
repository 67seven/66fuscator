local Opcodes = dofile("src/66main/Opcodes/init.lua")

-- Each Reverse class
local RCB = Opcodes.Reverse.ReverseConstB.new()
assert(RCB:IsInstruction({ OpCode = "ReverseConstBInt" }))
assert(RCB.OverrideString == "Const[Inst[OP_B]] = -Const[Inst[OP_B]];")

local RCC = Opcodes.Reverse.ReverseConstC.new()
assert(RCC:IsInstruction({ OpCode = "ReverseConstCInt" }))
assert(RCC.OverrideString == "Const[Inst[OP_C]] = -Const[Inst[OP_C]];")

local RSB = Opcodes.Reverse.ReverseStkB.new()
assert(RSB:IsInstruction({ OpCode = "ReverseStkBInt" }))
assert(RSB.OverrideString == "Stk[Inst[OP_B]] = -Stk[Inst[OP_B]];")

local RSC = Opcodes.Reverse.ReverseStkC.new()
assert(RSC:IsInstruction({ OpCode = "ReverseStkCInt" }))
assert(RSC.OverrideString == "Stk[Inst[OP_C]] = -Stk[Inst[OP_C]];")

-- Mutate variants
local inst = { OpCode = "ReverseConstBInt", B = 300, C = 5 }
RCB:Mutate(inst)
assert(inst.B == 45 and inst.C == 5)

inst = { OpCode = "ReverseConstBInt", B = 5, C = 300 }
RCB:Mutate(inst)
assert(inst.B == 5 and inst.C == 45)

inst = { OpCode = "ReverseConstBInt", B = 300, C = 400 }
RCB:Mutate(inst)
assert(inst.B == 45 and inst.C == 145)

print("reverse_smoke OK under " .. _VERSION)
