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

-- NewTable
local NewTableB0 = makeClass("NewTableB0",
    "Stk[Inst[OP_A]]={};",
    function(i) return i.OpCode == "NewTable" and i.B == 0 end)

local NewTableB5000 = makeClass("NewTableB5000",
    "Stk[Inst[OP_A]]={};",
    function(i) return i.OpCode == "NewTable" and i.B > 5000 end)

local NewTableBElse = makeClass("NewTableBElse",
    "Stk[Inst[OP_A]]={Unpack({}, 1, Inst[OP_B])};",
    function(i) return i.OpCode == "NewTable" and i.B > 0 and i.B <= 5000 end)

-- SetList variants
local SetList = makeClass("SetList",
    "local A=Inst[OP_A];local Offset=(Inst[OP_C]-1)*50;local T=Stk[A];local B=Inst[OP_B];for Idx=1,B do T[Offset+Idx]=Stk[A+Idx] end;",
    function(i) return i.OpCode == "SetList" and i.B ~= 0 and i.C > 1 end)

local SetListC1 = makeClass("SetListC1",
    "local A=Inst[OP_A];local T=Stk[A];local B=Inst[OP_B];for Idx=1,B do T[Idx]=Stk[A+Idx] end;",
    function(i) return i.OpCode == "SetList" and i.B ~= 0 and i.C == 1 end)

local SetListB0 = makeClass("SetListB0",
    "local A=Inst[OP_A];local Offset=(Inst[OP_C]-1)*50;local T=Stk[A];local X=Top-A;for Idx=1,X do T[Offset+Idx]=Stk[A+Idx] end;",
    function(i) return i.OpCode == "SetList" and i.B == 0 and i.C ~= 0 end)

local SetListC0 = makeClass("SetListC0",
    "local A=Inst[OP_A];InstrPoint=InstrPoint+1;local Offset=(Instr[InstrPoint][OP_DATA]-1)*50;local T=Stk[A];local B=Inst[OP_B];for Idx=1,B do T[Offset+Idx]=Stk[A+Idx] end;",
    function(i) return i.OpCode == "SetList" and i.B ~= 0 and i.C == 0 end)

local SetListB0C0 = makeClass("SetListB0C0",
    "local A=Inst[OP_A];InstrPoint=InstrPoint+1;local Offset=(Instr[InstrPoint][OP_DATA]-1)*50;local T=Stk[A];local X=Top-A;for Idx=1,X do T[Offset+Idx]=Stk[A+Idx] end;",
    function(i) return i.OpCode == "SetList" and i.B == 0 and i.C == 0 end)

local SetListB0C1 = makeClass("SetListB0C1",
    "local A=Inst[OP_A];local T=Stk[A];local X=Top-A;for Idx=1,X do T[Idx]=Stk[A+Idx] end;",
    function(i) return i.OpCode == "SetList" and i.B == 0 and i.C == 1 end)

-- Self
local Self = makeClass("Self",
    "local A=Inst[OP_A];local B=Stk[Inst[OP_B]];Stk[A+1]=B;Stk[A]=B[Stk[Inst[OP_C]]];",
    function(i) return i.OpCode == "Self" and i.C <= 255 end)

local SelfC = makeClass("SelfC",
    "local A=Inst[OP_A];local B=Stk[Inst[OP_B]];Stk[A+1]=B;Stk[A]=B[Const[Inst[OP_C]]];",
    function(i) return i.OpCode == "Self" and i.C > 255 end,
    function(i) i.C = i.C - 255 end)

return {
    NewTableB0 = NewTableB0, NewTableB5000 = NewTableB5000, NewTableBElse = NewTableBElse,
    SetList = SetList, SetListC1 = SetListC1, SetListB0 = SetListB0,
    SetListC0 = SetListC0, SetListB0C0 = SetListB0C0, SetListB0C1 = SetListB0C1,
    Self = Self, SelfC = SelfC,
    All = { NewTableB0, NewTableB5000, NewTableBElse,
            SetList, SetListC1, SetListB0, SetListC0, SetListB0C0, SetListB0C1,
            Self, SelfC },
}
