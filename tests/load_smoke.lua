local Opcodes = dofile("src/66main/Opcodes/init.lua")
local L = Opcodes.Load

-- LoadK
local lk = L.LoadK.new()
assert(lk.OverrideString == "Stk[Inst[OP_A]]=Const[Inst[OP_B]];")
assert(lk:IsInstruction({ OpCode = "LoadConst" }))
local inst = { OpCode = "LoadConst", B = 0 }
lk:Mutate(inst)
assert(inst.B == 1)

-- LoadB
local lb = L.LoadB.new()
assert(lb.OverrideString == "Stk[Inst[OP_A]]=Inst[OP_B];")
assert(lb:IsInstruction({ OpCode = "LoadN" }))
inst = { OpCode = "LoadN", B = 0 }
lb:Mutate(inst)
assert(inst.B == 1)

-- LoadBool variants
local lbool = L.LoadBool.new()
assert(lbool:IsInstruction({ OpCode = "LoadBool", C = 0 }))
assert(not lbool:IsInstruction({ OpCode = "LoadBool", C = 1 }))
local lboolc = L.LoadBoolC.new()
assert(lboolc:IsInstruction({ OpCode = "LoadBool", C = 1 }))
inst = { OpCode = "LoadBool", C = 1 }
lboolc:Mutate(inst)
assert(inst.C == 0)

-- LoadNil variants
local lnm = L.LoadNilMulti.new()
assert(lnm:IsInstruction({ OpCode = "LoadNil", A = 1, B = 5 }))
assert(not lnm:IsInstruction({ OpCode = "LoadNil", A = 1, B = 1 }))
local lns = L.LoadNilSingle.new()
assert(lns:IsInstruction({ OpCode = "LoadNil", A = 3, B = 3 }))
assert(not lns:IsInstruction({ OpCode = "LoadNil", A = 3, B = 4 }))

print("load_smoke OK under " .. _VERSION)
