local Opcodes = dofile("src/66main/Opcodes/init.lua")

local prepTests = {
    {"PrepEnv", "Env = GetFEnv()"},
    {"PrepStack", "Stk = {}"},
    {"PrepTop", "Top = -1"},
    {"PrepVararg", "Vararg = {}"},
    {"PrepArgs", "Args = {...}"},
    {"PrepParams", "Params = Chunk[PARAMS_CHUNK];"},
    {"PrepConsts", "Const = Chunk[CONST_CHUNK];"},
    {"PrepProtos", "Proto = Chunk[PROTO_CHUNK];"},
    {"PrepPCount", "PCount = Select('#', ...) - 1"},
    {"PrepVarargSize", "Varargsz = PCount - Params + 1"},
    {"PrepLupvals", "Lupvals = {}"},
}
for _, t in ipairs(prepTests) do
    local cls = Opcodes[t[1]]
    assert(cls, "missing opcode class: " .. t[1])
    local inst = cls.new()
    assert(inst.OverrideString == t[2], t[1] .. " override mismatch")
    assert(inst:IsInstruction({ OpCode = t[1] }) == true, t[1] .. " IsInstruction failed")
    assert(inst:IsInstruction({ OpCode = "Other" }) == false, t[1] .. " IsInstruction false positive")
end

local psa = Opcodes.PrepStackArgs.new()
assert(psa:IsInstruction({ OpCode = "PrepStackArgs" }))
assert(psa.OverrideString:find("for Idx = 0, PCount do"))

print("prep_smoke OK under " .. _VERSION)
