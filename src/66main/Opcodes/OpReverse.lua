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

-- All 4 Reverse classes share the same Mutate (adjust B/C by -255 for constants)
local function reverseMutate(i)
    if i.B > 255 and i.C <= 255 then
        i.B = i.B - 255
    elseif i.B <= 255 and i.C > 255 then
        i.C = i.C - 255
    elseif i.B > 255 and i.C > 255 then
        i.B = i.B - 255
        i.C = i.C - 255
    end
end

local ReverseConstB = makeClass("ReverseConstBInt",
    "Const[Inst[OP_B]] = -Const[Inst[OP_B]];",
    function(i) return i.OpCode == "ReverseConstBInt" end,
    reverseMutate)

local ReverseConstC = makeClass("ReverseConstCInt",
    "Const[Inst[OP_C]] = -Const[Inst[OP_C]];",
    function(i) return i.OpCode == "ReverseConstCInt" end,
    reverseMutate)

local ReverseStkB = makeClass("ReverseStkBInt",
    "Stk[Inst[OP_B]] = -Stk[Inst[OP_B]];",
    function(i) return i.OpCode == "ReverseStkBInt" end,
    reverseMutate)

local ReverseStkC = makeClass("ReverseStkCInt",
    "Stk[Inst[OP_C]] = -Stk[Inst[OP_C]];",
    function(i) return i.OpCode == "ReverseStkCInt" end,
    reverseMutate)

return {
    ReverseConstB = ReverseConstB,
    ReverseConstC = ReverseConstC,
    ReverseStkB = ReverseStkB,
    ReverseStkC = ReverseStkC,
    All = { ReverseConstB, ReverseConstC, ReverseStkB, ReverseStkC },
}
