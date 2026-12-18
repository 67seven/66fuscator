local Opcodes = dofile("src/66main/Opcodes/init.lua")
local Call = Opcodes.Call

-- Test the 15 variants by B/C discrimination
local matrix = {
    {B=1, C=1, expect="CallB1C1"},
    {B=1, C=2, expect="CallB1C2"},
    {B=1, C=0, expect="CallB1C0"},
    {B=1, C=5, expect="CallB1"},
    {B=2, C=1, expect="CallC1B2"},
    {B=2, C=2, expect="CallC2B2"},
    {B=2, C=0, expect="CallC0B2"},
    {B=2, C=5, expect="CallB2"},
    {B=0, C=1, expect="CallB0C1"},
    {B=0, C=2, expect="CallB0C2"},
    {B=0, C=0, expect="CallB0C0"},
    {B=0, C=5, expect="CallB0"},
    {B=5, C=1, expect="CallC1"},
    {B=5, C=2, expect="CallC2"},
    {B=5, C=0, expect="CallC0"},
    {B=5, C=5, expect="Call"},
}
for _, t in ipairs(matrix) do
    local matched = 0
    local found = nil
    for _, cls in ipairs(Call.All) do
        if cls.new():IsInstruction({ OpCode="Call", B=t.B, C=t.C }) then
            matched = matched + 1
            found = cls.OpName
        end
    end
    assert(matched == 1, "B="..t.B.." C="..t.C.." matched "..matched.." (expected 1 for "..t.expect..")")
    assert(found == t.expect, "B="..t.B.." C="..t.C.." matched "..tostring(found).." expected "..t.expect)
end

-- Mutate tests
local c = Call.Call.new()
local inst = { OpCode="Call", A=3, B=5, C=5 }
c:Mutate(inst)
assert(inst.B == 5 + 3 - 1, "B mutate")
assert(inst.C == 5 + 3 - 2, "C mutate")

local c2 = Call.CallB2.new()
inst = { OpCode="Call", A=4, B=2, C=6 }
c2:Mutate(inst)
assert(inst.C == 6 + 4 - 2)

print("call_smoke OK under " .. _VERSION)
