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

-- helper: B>2, C>2
local Call = makeClass("Call",
    "local A = Inst[OP_A]; local Results = { Stk[A](Unpack(Stk, A + 1, Inst[OP_B])) }; local Edx = 0; for Idx = A, Inst[OP_C] do Edx = Edx + 1; Stk[Idx] = Results[Edx]; end",
    function(i) return i.OpCode == "Call" and i.B > 2 and i.C > 2 end,
    function(i) i.B = i.B + i.A - 1; i.C = i.C + i.A - 2 end)

local CallB2 = makeClass("CallB2",
    "local A = Inst[OP_A]; local Results = { Stk[A](Stk[A + 1]) }; local Edx = 0; for Idx = A, Inst[OP_C] do Edx = Edx + 1; Stk[Idx] = Results[Edx]; end",
    function(i) return i.OpCode == "Call" and i.B == 2 and i.C > 2 end,
    function(i) i.C = i.C + i.A - 2 end)

local CallB0 = makeClass("CallB0",
    "local A = Inst[OP_A]; local Results = { Stk[A](Unpack(Stk, A + 1, Top)) }; local Edx = 0; for Idx = A, Inst[OP_C] do Edx = Edx + 1; Stk[Idx] = Results[Edx]; end",
    function(i) return i.OpCode == "Call" and i.B == 0 and i.C > 2 end,
    function(i) i.C = i.C + i.A - 2 end)

local CallB1 = makeClass("CallB1",
    "local A = Inst[OP_A]; local Results = { Stk[A]() }; local Limit = Inst[OP_C]; local Edx = 0; for Idx = A, Limit do Edx = Edx + 1; Stk[Idx] = Results[Edx]; end",
    function(i) return i.OpCode == "Call" and i.B == 1 and i.C > 2 end,
    function(i) i.C = i.C + i.A - 2 end)

local CallC0 = makeClass("CallC0",
    "local A = Inst[OP_A]; local Results, Limit = _R(Stk[A](Unpack(Stk, A + 1, Inst[OP_B]))); Top = Limit + A - 1; local Edx = 0; for Idx = A, Top do Edx = Edx + 1; Stk[Idx] = Results[Edx]; end;",
    function(i) return i.OpCode == "Call" and i.B > 2 and i.C == 0 end,
    function(i) i.B = i.B + i.A - 1 end)

local CallC0B2 = makeClass("CallC0B2",
    "local A = Inst[OP_A]; local Results, Limit = _R(Stk[A](Stk[A + 1])); Top = Limit + A - 1; local Edx = 0; for Idx = A, Top do Edx = Edx + 1; Stk[Idx] = Results[Edx]; end;",
    function(i) return i.OpCode == "Call" and i.B == 2 and i.C == 0 end,
    function(i) i.B = i.B + i.A - 1 end)

local CallC1 = makeClass("CallC1",
    "local A = Inst[OP_A]; Stk[A](Unpack(Stk, A + 1, Inst[OP_B]))",
    function(i) return i.OpCode == "Call" and i.B > 2 and i.C == 1 end,
    function(i) i.B = i.B + i.A - 1 end)

local CallC1B2 = makeClass("CallC1B2",
    "local A = Inst[OP_A]; Stk[A](Stk[A + 1])",
    function(i) return i.OpCode == "Call" and i.B == 2 and i.C == 1 end)

local CallB0C0 = makeClass("CallB0C0",
    "local A = Inst[OP_A]; local Results, Limit = _R(Stk[A](Unpack(Stk, A + 1, Top))); Top = Limit + A - 1; local Edx = 0; for Idx = A, Top do Edx = Edx + 1; Stk[Idx] = Results[Edx]; end;",
    function(i) return i.OpCode == "Call" and i.B == 0 and i.C == 0 end)

local CallB0C1 = makeClass("CallB0C1",
    "local A = Inst[OP_A]; Stk[A](Unpack(Stk, A + 1, Top))",
    function(i) return i.OpCode == "Call" and i.B == 0 and i.C == 1 end)

local CallB1C0 = makeClass("CallB1C0",
    "local A = Inst[OP_A]; local Results, Limit = _R(Stk[A]()); Top = Limit + A - 1; local Edx = 0; for Idx = A, Top do Edx = Edx + 1; Stk[Idx] = Results[Edx]; end;",
    function(i) return i.OpCode == "Call" and i.B == 1 and i.C == 0 end)

local CallB1C1 = makeClass("CallB1C1",
    "Stk[Inst[OP_A]]();",
    function(i) return i.OpCode == "Call" and i.B == 1 and i.C == 1 end)

local CallC2 = makeClass("CallC2",
    "local A = Inst[OP_A]; Stk[A] = Stk[A](Unpack(Stk, A + 1, Inst[OP_B]))",
    function(i) return i.OpCode == "Call" and i.B > 2 and i.C == 2 end,
    function(i) i.B = i.B + i.A - 1 end)

local CallC2B2 = makeClass("CallC2B2",
    "local A = Inst[OP_A]; Stk[A] = Stk[A](Stk[A + 1])",
    function(i) return i.OpCode == "Call" and i.B == 2 and i.C == 2 end)

local CallB0C2 = makeClass("CallB0C2",
    "local A = Inst[OP_A]; Stk[A] = Stk[A](Unpack(Stk, A + 1, Top))",
    function(i) return i.OpCode == "Call" and i.B == 0 and i.C == 2 end)

local CallB1C2 = makeClass("CallB1C2",
    "local A = Inst[OP_A]; Stk[A] = Stk[A]()",
    function(i) return i.OpCode == "Call" and i.B == 1 and i.C == 2 end)

return {
    Call = Call,
    CallB2 = CallB2,
    CallB0 = CallB0,
    CallB1 = CallB1,
    CallC0 = CallC0,
    CallC0B2 = CallC0B2,
    CallC1 = CallC1,
    CallC1B2 = CallC1B2,
    CallB0C0 = CallB0C0,
    CallB0C1 = CallB0C1,
    CallB1C0 = CallB1C0,
    CallB1C1 = CallB1C1,
    CallC2 = CallC2,
    CallC2B2 = CallC2B2,
    CallB0C2 = CallB0C2,
    CallB1C2 = CallB1C2,
    All = { Call, CallB2, CallB0, CallB1, CallC0, CallC0B2, CallC1, CallC1B2,
            CallB0C0, CallB0C1, CallB1C0, CallB1C1, CallC2, CallC2B2, CallB0C2, CallB1C2 },
}
