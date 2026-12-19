local VOpcode = dofile("src/66main/VOpcode.lua")

local function makeClass(name, override, matchOp, mutateFn)
    local cls = setmetatable({}, { __index = VOpcode })
    cls.__index = cls
    function cls.new()
        local self = VOpcode.new()
        self.OverrideString = override
        return setmetatable(self, cls)
    end
    function cls:IsInstruction(i) return matchOp(i) end
    function cls:GetObfuscated(ctx) return self.OverrideString end
    if mutateFn then
        function cls:Mutate(i) mutateFn(i) end
    end
    cls.OpName = name
    return cls
end

local TailCall = makeClass("TailCall",
    [[
local A = Inst[OP_A];
do return Stk[A](Unpack(Stk, A + 1, Inst[OP_B])) end;]],
    function(i) return i.OpCode == "TailCall" and i.B > 1 end,
    function(i) i.B = i.B + i.A - 1 end)

local TailCallB0 = makeClass("TailCallB0",
    [[
local A = Inst[OP_A];
do return Stk[A](Unpack(Stk, A + 1, Top)) end;]],
    function(i) return i.OpCode == "TailCall" and i.B == 0 end)

local TailCallB1 = makeClass("TailCallB1",
    "do return Stk[Inst[OP_A]](); end;",
    function(i) return i.OpCode == "TailCall" and i.B == 1 end)

return { TailCall = TailCall, TailCallB0 = TailCallB0, TailCallB1 = TailCallB1,
         All = { TailCall, TailCallB0, TailCallB1 } }
