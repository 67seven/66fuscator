local VOpcode = dofile("src/66main/VOpcode.lua")

local function makeClass(name, override, matchOp)
    local cls = setmetatable({}, { __index = VOpcode })
    cls.__index = cls
    function cls.new()
        local self = VOpcode.new()
        self.OverrideString = override
        return setmetatable(self, cls)
    end
    function cls:IsInstruction(i) return matchOp(i) end
    function cls:GetObfuscated(ctx) return self.OverrideString end
    cls.OpName = name
    return cls
end

local Unm = makeClass("Unm",
    "Stk[Inst[OP_A]]=-Stk[Inst[OP_B]];",
    function(i) return i.OpCode == "Unm" end)

local Not = makeClass("Not",
    "Stk[Inst[OP_A]]=(not Stk[Inst[OP_B]]);",
    function(i) return i.OpCode == "Not" end)

local Len = makeClass("Len",
    "Stk[Inst[OP_A]]=#Stk[Inst[OP_B]];",
    function(i) return i.OpCode == "Len" end)

local ConcatMulti = makeClass("ConcatMulti",
    "local B=Inst[OP_B];local K=Stk[B] for Idx=B+1,Inst[OP_C] do K=K..Stk[Idx];end;Stk[Inst[OP_A]]=K;",
    function(i) return i.OpCode == "Concat" and i.B ~= i.C - 1 end)

local ConcatSingle = makeClass("ConcatSingle",
    "local B=Inst[OP_B];Stk[Inst[OP_A]] = Stk[B] .. Stk[B+1];",
    function(i) return i.OpCode == "Concat" and i.B == i.C - 1 end)

return {
    Unm = Unm, Not = Not, Len = Len,
    ConcatMulti = ConcatMulti, ConcatSingle = ConcatSingle,
    All = { Unm, Not, Len, ConcatMulti, ConcatSingle },
}
