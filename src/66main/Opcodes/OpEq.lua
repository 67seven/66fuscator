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

local Eq = makeClass("Eq",
    "if (Stk[Inst[OP_B]] == Stk[Inst[OP_C]]) then InstrPoint = InstrPoint + 1; end;",
    function(i) return i.OpCode == "Eq" and i.A == 0 and i.B <= 255 and i.C <= 255 end)

local EqB = makeClass("EqB",
    "if (Const[Inst[OP_B]] == Stk[Inst[OP_C]]) then InstrPoint = InstrPoint + 1; end;",
    function(i) return i.OpCode == "Eq" and i.A == 0 and i.B > 255 and i.C <= 255 end,
    function(i) i.B = i.B - 255 end)

local EqC = makeClass("EqC",
    "if (Stk[Inst[OP_B]] == Const[Inst[OP_C]]) then InstrPoint = InstrPoint + 1; end;",
    function(i) return i.OpCode == "Eq" and i.A == 0 and i.B <= 255 and i.C > 255 end,
    function(i) i.C = i.C - 255 end)

local EqBC = makeClass("EqBC",
    "if (Const[Inst[OP_B]] == Const[Inst[OP_C]]) then InstrPoint = InstrPoint + 1; end;",
    function(i) return i.OpCode == "Eq" and i.A == 0 and i.B > 255 and i.C > 255 end,
    function(i) i.B = i.B - 255; i.C = i.C - 255 end)

return { Eq = Eq, EqB = EqB, EqC = EqC, EqBC = EqBC, All = { Eq, EqB, EqC, EqBC } }
