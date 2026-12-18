-- Pure Lua 5.1 ports of geniussolution.Obfuscator.Opcodes.OpPush*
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

local PushAKey       = makeClass("PushAKey",       "Stk[Inst[OP_A]] = OP_A;",         "PushAKey")
local PushBKey       = makeClass("PushBKey",       "Stk[Inst[OP_A]] = OP_B;",         "PushBKey")
local PushCKey       = makeClass("PushCKey",       "Stk[Inst[OP_A]] = OP_C;",         "PushCKey")
local PushEnumKey    = makeClass("PushEnumKey",    "Stk[Inst[OP_A]] = OP_ENUM;",      "PushEnumKey")
local PushCache      = makeClass("PushCache",      "Stk[Inst[OP_A]] = Cache;",        "PushCache")
local PushConstCache = makeClass("PushConstCache", "Stk[Inst[OP_A]] = ConstantsCache;", "PushConstCache")
local PushConsts     = makeClass("PushConsts",     "Stk[Inst[OP_A]] = Const;",        "PushConsts")
local PushInsts      = makeClass("PushInsts",      "Stk[Inst[OP_A]] = Instr;",        "PushInsts")
local PushStk        = makeClass("PushStk",        "Stk[Inst[OP_A]] = Stk",          "PushStack")
local PushStkPersistent = makeClass("PushStkPersistent", "Stk[Inst[OP_A]] = PersistentStacks;", "PushStackPersistent")
local PushXor        = makeClass("PushXor",        "Stk[Inst[OP_A]] = BitXOR;",       "PushXor")
local PushXorKey     = makeClass("PushXorKey",     "",                                "PushXorKey")
local PushPC         = makeClass("PushPC",         "Stk[Inst[OP_A]] = InstrPoint;",   "NOP")

return {
    PushAKey = PushAKey,
    PushBKey = PushBKey,
    PushCKey = PushCKey,
    PushEnumKey = PushEnumKey,
    PushCache = PushCache,
    PushConstCache = PushConstCache,
    PushConsts = PushConsts,
    PushInsts = PushInsts,
    PushStk = PushStk,
    PushStkPersistent = PushStkPersistent,
    PushXor = PushXor,
    PushXorKey = PushXorKey,
    PushPC = PushPC,
}
