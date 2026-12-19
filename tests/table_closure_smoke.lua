local Opcodes = dofile("src/66main/Opcodes/init.lua")

-- NewTable
local nt0 = Opcodes.Table.NewTableB0.new()
assert(nt0:IsInstruction({ OpCode="NewTable", B=0 }))
assert(nt0.OverrideString == "Stk[Inst[OP_A]]={};")

local ntb = Opcodes.Table.NewTableBElse.new()
assert(ntb:IsInstruction({ OpCode="NewTable", B=100 }))
assert(ntb.OverrideString == "Stk[Inst[OP_A]]={Unpack({}, 1, Inst[OP_B])};")

-- SetList
local sl = Opcodes.Table.SetList.new()
assert(sl:IsInstruction({ OpCode="SetList", B=5, C=2 }))
local slc1 = Opcodes.Table.SetListC1.new()
assert(slc1:IsInstruction({ OpCode="SetList", B=5, C=1 }))
local slb0 = Opcodes.Table.SetListB0.new()
assert(slb0:IsInstruction({ OpCode="SetList", B=0, C=2 }))
local slc0 = Opcodes.Table.SetListC0.new()
assert(slc0:IsInstruction({ OpCode="SetList", B=5, C=0 }))

-- Self
local self1 = Opcodes.Table.Self.new()
assert(self1:IsInstruction({ OpCode="Self", C=10 }))
assert(not self1:IsInstruction({ OpCode="Self", C=300 }))
local selfC = Opcodes.Table.SelfC.new()
assert(selfC:IsInstruction({ OpCode="Self", C=300 }))
local inst = { OpCode="Self", C=300 }
selfC:Mutate(inst)
assert(inst.C == 45)

-- Upval
local gu = Opcodes.Upval.GetUpval.new()
assert(gu:IsInstruction({ OpCode="GetUpval" }))
assert(gu.OverrideString:find("UV%[1%]%[UV%[2%]%]"))
local su = Opcodes.Upval.SetUpval.new()
assert(su:IsInstruction({ OpCode="SetUpval" }))
assert(su.OverrideString:find("UV%[1%]%[UV%[2%]%]="))

-- VarArg
local va = Opcodes.VarArg.VarArg.new()
assert(va:IsInstruction({ OpCode="VarArg", B=5 }))
assert(not va:IsInstruction({ OpCode="VarArg", B=0 }))
inst = { OpCode="VarArg", A=2, B=5 }
va:Mutate(inst)
assert(inst.B == 5 + 2 - 2)

local vab0 = Opcodes.VarArg.VarArgB0.new()
assert(vab0:IsInstruction({ OpCode="VarArg", B=0 }))

print("table_closure_smoke OK under " .. _VERSION)
