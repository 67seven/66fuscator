-- Pure Lua 5.1 ports of OpLoadK, OpLoadB, OpLoadBool, OpLoadBoolC, OpLoadNilMulti, OpLoadNilSingle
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

local LoadK = makeClass("LoadK",
    "Stk[Inst[OP_A]]=Const[Inst[OP_B]];",
    function(i) return i.OpCode == "LoadConst" end,
    function(i) i.B = i.B + 1 end)

local LoadB = makeClass("LoadB",
    "Stk[Inst[OP_A]]=Inst[OP_B];",
    function(i) return i.OpCode == "LoadN" end,
    function(i) i.B = i.B + 1 end)

local LoadBool = makeClass("LoadBool",
    "Stk[Inst[OP_A]]=(Inst[OP_B]~=0);",
    function(i) return i.OpCode == "LoadBool" and i.C == 0 end)

local LoadBoolC = makeClass("LoadBoolC",
    "Stk[Inst[OP_A]]=(Inst[OP_B]~=0);InstrPoint=InstrPoint+1;",
    function(i) return i.OpCode == "LoadBool" and i.C ~= 0 end,
    function(i) i.C = 0 end)

local LoadNilMulti = makeClass("LoadNilMulti",
    "for Idx=Inst[OP_A],Inst[OP_B] do Stk[Idx]=nil;end;",
    function(i) return i.OpCode == "LoadNil" and i.A ~= i.B end)

local LoadNilSingle = makeClass("LoadNilSingle",
    "Stk[Inst[OP_A]]=nil;",
    function(i) return i.OpCode == "LoadNil" and i.A == i.B end)

return {
    LoadK = LoadK,
    LoadB = LoadB,
    LoadBool = LoadBool,
    LoadBoolC = LoadBoolC,
    LoadNilMulti = LoadNilMulti,
    LoadNilSingle = LoadNilSingle,
    All = { LoadK, LoadB, LoadBool, LoadBoolC, LoadNilMulti, LoadNilSingle },
}
