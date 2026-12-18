local Opcodes = dofile("src/66main/Opcodes/init.lua")

-- Move
local m = Opcodes.Move.new()
assert(m.OverrideString == "Stk[Inst[OP_A]]=Stk[Inst[OP_B]];")
assert(m:IsInstruction({ OpCode = "Move" }))
assert(not m:IsInstruction({ OpCode = "LoadConst" }))

-- GetGlobal mutate
local gg = Opcodes.GetGlobal.new()
local inst = { OpCode = "GetGlobal", B = 5 }
gg:Mutate(inst)
assert(inst.B == 6, "GetGlobal Mutate should increment B")

-- SetGlobal mutate
local sg = Opcodes.SetGlobal.new()
inst = { OpCode = "SetGlobal", B = 3 }
sg:Mutate(inst)
assert(inst.B == 4)

-- Return variants
local R = Opcodes.Return
local insts = {
    {B = 0, expect = R.ReturnB0},
    {B = 1, expect = R.ReturnB1},
    {B = 2, expect = R.ReturnB2},
    {B = 3, expect = R.ReturnB3},
    {B = 7, expect = R.ReturnBgt3},
}
for _, c in ipairs(insts) do
    local matched = 0
    for _, cls in ipairs(R) do
        local obj = cls.new()
        if obj:IsInstruction({ OpCode = "Return", B = c.B }) then
            matched = matched + 1
            assert(cls == c.expect, "B=" .. c.B .. " matched wrong class")
        end
    end
    assert(matched == 1, "B=" .. c.B .. " matched " .. matched .. " variants")
end

-- ReturnBgt3 mutate (B=7 -> 5)
local r = R.ReturnBgt3.new()
inst = { OpCode = "Return", B = 7 }
r:Mutate(inst)
assert(inst.B == 5)

-- MoveList mutate
local ml = Opcodes.MoveList.new()
inst = { OpCode = "MoveList", B = 10 }
ml:Mutate(inst)
assert(inst.B == 11)

print("core_smoke OK under " .. _VERSION)
