local Opcodes = dofile("src/66main/Opcodes/init.lua")
local R = Opcodes.Core.Return
local R_B0   = Opcodes.Core.ReturnB0
local R_B1   = Opcodes.Core.ReturnB1
local R_B2   = Opcodes.Core.ReturnB2
local R_B3   = Opcodes.Core.ReturnB3
local R_Bgt3 = Opcodes.Core.ReturnBgt3

local m = Opcodes.Move.new()
assert(m.OverrideString == "Stk[Inst[OP_A]]=Stk[Inst[OP_B]];")
assert(m:IsInstruction({ OpCode = "Move" }))
assert(not m:IsInstruction({ OpCode = "LoadConst" }))

local gg = Opcodes.GetGlobal.new()
local inst = { OpCode = "GetGlobal", B = 5 }
gg:Mutate(inst)
assert(inst.B == 6)

local sg = Opcodes.SetGlobal.new()
inst = { OpCode = "SetGlobal", B = 3 }
sg:Mutate(inst)
assert(inst.B == 4)

local cases = {
    {B = 0, cls = R_B0},
    {B = 1, cls = R_B1},
    {B = 2, cls = R_B2},
    {B = 3, cls = R_B3},
    {B = 7, cls = R_Bgt3},
}
for _, c in ipairs(cases) do
    local matched = 0
    for _, cls in ipairs(R) do
        if cls.new():IsInstruction({ OpCode = "Return", B = c.B }) then
            matched = matched + 1
            assert(cls == c.cls, "B=" .. c.B .. " matched wrong class")
        end
    end
    assert(matched == 1, "B=" .. c.B .. " matched " .. matched .. " variants")
end

local r = R_Bgt3.new()
inst = { OpCode = "Return", B = 7 }
r:Mutate(inst)
assert(inst.B == 5)

local ml = Opcodes.MoveList.new()
inst = { OpCode = "MoveList", B = 10 }
ml:Mutate(inst)
assert(inst.B == 11)

local gt = Opcodes.GetTable.GetTable.new()
assert(gt:IsInstruction({ OpCode = "GetTable", C = 100 }))
assert(not gt:IsInstruction({ OpCode = "GetTable", C = 300 }))
local gtc = Opcodes.GetTable.GetTableConst.new()
inst = { OpCode = "GetTable", C = 300 }
gtc:Mutate(inst)
assert(inst.C == 45)

local st = Opcodes.SetTable.SetTable.new()
assert(st:IsInstruction({ OpCode = "SetTable", B = 100, C = 100 }))
assert(not st:IsInstruction({ OpCode = "SetTable", B = 300, C = 100 }))
local stb = Opcodes.SetTable.SetTableB.new()
inst = { OpCode = "SetTable", B = 300, C = 100 }
stb:Mutate(inst)
assert(inst.B == 45)
local stbc = Opcodes.SetTable.SetTableBC.new()
inst = { OpCode = "SetTable", B = 300, C = 400 }
stbc:Mutate(inst)
assert(inst.B == 45 and inst.C == 145)

print("core_smoke OK under " .. _VERSION)
