local Opcodes = dofile("src/66main/Opcodes/init.lua")
local A = Opcodes.Arith

local function testOp(name, B, C, expectStr, expectMutatedB, expectMutatedC)
    local matched = nil
    for _, cls in ipairs(A.All) do
        if cls.new():IsInstruction({ OpCode=name, B=B, C=C }) then
            matched = cls; break
        end
    end
    assert(matched, name.." B="..B.." C="..C.." no match")
    assert(matched.new().OverrideString == expectStr,
        name.." override mismatch: got "..matched.new().OverrideString)
    local inst = { OpCode=name, B=B, C=C }
    if matched.new().Mutate then matched.new():Mutate(inst) end
    if expectMutatedB ~= nil then assert(inst.B == expectMutatedB, name.." B mutate wrong") end
    if expectMutatedC ~= nil then assert(inst.C == expectMutatedC, name.." C mutate wrong") end
end

testOp("Sub", 1, 2, "Stk[Inst[OP_A]]=Stk[Inst[OP_B]]-Stk[Inst[OP_C]];")
testOp("Sub", 300, 2, "Stk[Inst[OP_A]]=Const[Inst[OP_B]]-Stk[Inst[OP_C]];", 45, nil)
testOp("Sub", 1, 300, "Stk[Inst[OP_A]]=Stk[Inst[OP_B]]-Const[Inst[OP_C]];", nil, 45)
testOp("Sub", 300, 400, "Stk[Inst[OP_A]]=Const[Inst[OP_B]]-Const[Inst[OP_C]];", 45, 145)

testOp("Mul", 1, 2, "Stk[Inst[OP_A]]=Stk[Inst[OP_B]]*Stk[Inst[OP_C]];")
testOp("Div", 1, 2, "Stk[Inst[OP_A]]=Stk[Inst[OP_B]]/Stk[Inst[OP_C]];")
testOp("Mod", 1, 2, "Stk[Inst[OP_A]]=Stk[Inst[OP_B]]%Stk[Inst[OP_C]];")
testOp("Pow", 1, 2, "Stk[Inst[OP_A]]=Stk[Inst[OP_B]]^Stk[Inst[OP_C]];")
testOp("Pow", 300, 400, "Stk[Inst[OP_A]]=Const[Inst[OP_B]]^Const[Inst[OP_C]];", 45, 145)

print("arith_smoke OK under " .. _VERSION)
