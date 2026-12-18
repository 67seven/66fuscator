-- Pure Lua 5.1 ports of geniussolution.Obfuscator.Opcodes.OpPrep*
local VOpcode = dofile("src/66main/VOpcode.lua")

local function makeClass(name, override, matchOp)
    local cls = setmetatable({}, { __index = VOpcode })
    cls.__index = cls
    function cls.new()
        local self = VOpcode.new()
        self.OverrideString = override
        return setmetatable(self, cls)
    end
    function cls:IsInstruction(i) return i.OpCode == matchOp end
    function cls:GetObfuscated(ctx) return self.OverrideString end
    cls.OpName = name
    return cls
end

local PrepArgs = makeClass("PrepArgs", "Args = {...}", "PrepArgs")
local PrepConsts = makeClass("PrepConsts", "Const = Chunk[CONST_CHUNK];", "PrepConsts")
local PrepEnv = makeClass("PrepEnv", "Env = GetFEnv()", "PrepEnv")
local PrepParams = makeClass("PrepParams", "Params = Chunk[PARAMS_CHUNK];", "PrepParams")
local PrepPCount = makeClass("PrepPCount", "PCount = Select('#', ...) - 1", "PrepPCount")
local PrepProtos = makeClass("PrepProtos", "Proto = Chunk[PROTO_CHUNK];", "PrepProtos")
local PrepStack = makeClass("PrepStack", "Stk = {}", "PrepStack")
local PrepTop = makeClass("PrepTop", "Top = -1", "PrepTop")
local PrepVararg = makeClass("PrepVararg", "Vararg = {}", "PrepVararg")
local PrepVarargSize = makeClass("PrepVarargSize", "Varargsz = PCount - Params + 1", "PrepVarargSize")
local PrepLupvals = makeClass("PrepLupvals", "Lupvals = {}", "PrepLUpvals")
local PrepStackArgs = makeClass("PrepStackArgs", [[
for Idx = 0, PCount do
    if (Idx >= Params) then
        Vararg[Idx - Params] = Args[Idx + 1];
    else
        Stk[Idx] = Args[Idx + 1];
    end;
end;
]], "PrepStackArgs")

return {
    PrepArgs = PrepArgs,
    PrepConsts = PrepConsts,
    PrepEnv = PrepEnv,
    PrepParams = PrepParams,
    PrepPCount = PrepPCount,
    PrepProtos = PrepProtos,
    PrepStack = PrepStack,
    PrepStackArgs = PrepStackArgs,
    PrepTop = PrepTop,
    PrepVararg = PrepVararg,
    PrepVarargSize = PrepVarargSize,
    PrepLupvals = PrepLupvals,
}
