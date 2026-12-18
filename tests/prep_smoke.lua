local Opcodes = dofile("src/66main/Opcodes/init.lua")

local prepTests = {
    {"PrepEnv", "Env = GetFEnv()", "PrepEnv"},
    {"PrepStack", "Stk = {}", "PrepStack"},
    {"PrepTop", "Top = -1", "PrepTop"},
    {"PrepVararg", "Vararg = {}", "PrepVararg"},
    {"PrepArgs", "Args = {...}", "PrepArgs"},
    {"PrepParams", "Params = Chunk[PARAMS_CHUNK];", "PrepParams"},
    {"PrepConsts", "Const = Chunk[CONST_CHUNK];", "PrepConsts"},
    {"PrepProtos", "Proto = Chunk[PROTO_CHUNK];", "PrepProtos"},
    {"PrepPCount", "PCount = Select('#', ...) - 1", "PrepPCount"},
    {"PrepVarargSize", "Varargsz = PCount - Params + 1", "PrepVarargSize"},
    {"PrepLupvals", "Lupvals = {}", "PrepLUpvals"},
}
for _, t in ipairs(prepTests) do
    local cls = Opcodes[t[1]]
    assert(cls, "missing opcode class: " .. t[1])
    local inst = cls.new()
    assert(inst.OverrideString == t[2], t[1] .. " override mismatch")
    assert(inst:IsInstruction({ OpCode = t[3] }) == true, t[1] .. " IsInstruction failed")
    assert(inst:IsInstruction({ OpCode = "Other" }) == false, t[1] .. " IsInstruction false positive")
end

local psa = Opcodes.PrepStackArgs.new()
assert(psa:IsInstruction({ OpCode = "PrepStackArgs" }))
assert(psa.OverrideString:find("for Idx = 0, PCount do"))

print("prep_smoke OK under " .. _VERSION)
