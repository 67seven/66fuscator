local Opcodes = dofile("src/66main/Opcodes/init.lua")

local cases = {
    {"PushAKey", "PushAKey", "Stk[Inst[OP_A]] = OP_A;"},
    {"PushBKey", "PushBKey", "Stk[Inst[OP_A]] = OP_B;"},
    {"PushCKey", "PushCKey", "Stk[Inst[OP_A]] = OP_C;"},
    {"PushEnumKey", "PushEnumKey", "Stk[Inst[OP_A]] = OP_ENUM;"},
    {"PushCache", "PushCache", "Stk[Inst[OP_A]] = Cache;"},
    {"PushConstCache", "PushConstCache", "Stk[Inst[OP_A]] = ConstantsCache;"},
    {"PushConsts", "PushConsts", "Stk[Inst[OP_A]] = Const;"},
    {"PushInsts", "PushInsts", "Stk[Inst[OP_A]] = Instr;"},
    {"PushStk", "PushStack", "Stk[Inst[OP_A]] = Stk"},
    {"PushStkPersistent", "PushStackPersistent", "Stk[Inst[OP_A]] = PersistentStacks;"},
    {"PushXor", "PushXor", "Stk[Inst[OP_A]] = BitXOR;"},
    {"PushXorKey", "PushXorKey", ""},
    {"PushPC", "NOP", "Stk[Inst[OP_A]] = InstrPoint;"},
}
for _, c in ipairs(cases) do
    local cls = Opcodes[c[1]]
    assert(cls, "missing: " .. c[1])
    local inst = cls.new()
    assert(inst.OverrideString == c[3], c[1] .. " override mismatch: " .. inst.OverrideString)
    assert(inst:IsInstruction({ OpCode = c[2] }) == true, c[1] .. " IsInstruction false neg")
    assert(inst:IsInstruction({ OpCode = "Unrelated" }) == false, c[1] .. " IsInstruction false pos")
end
print("push_smoke OK under " .. _VERSION)
