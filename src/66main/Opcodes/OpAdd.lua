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

local Add = makeClass("Add",
    "Stk[Inst[OP_A]]=Stk[Inst[OP_B]]+Stk[Inst[OP_C]];",
    function(i) return i.OpCode == "Add" and i.B <= 255 and i.C <= 255 end)

local AddB = makeClass("AddB",
    "Stk[Inst[OP_A]]=Const[Inst[OP_B]]+Stk[Inst[OP_C]];",
    function(i) return i.OpCode == "Add" and i.B > 255 and i.C <= 255 end,
    function(i) i.B = i.B - 255 end)

local AddC = makeClass("AddC",
    "Stk[Inst[OP_A]]=Stk[Inst[OP_B]]+Const[Inst[OP_C]];",
    function(i) return i.OpCode == "Add" and i.B <= 255 and i.C > 255 end,
    function(i) i.C = i.C - 255 end)

local AddBC = makeClass("AddBC",
    "Stk[Inst[OP_A]]=Const[Inst[OP_B]]+Const[Inst[OP_C]];",
    function(i) return i.OpCode == "Add" and i.B > 255 and i.C > 255 end,
    function(i) i.B = i.B - 255; i.C = i.C - 255 end)

return { OpAdd = Add, OpAddB = AddB, OpAddC = AddC, OpAddBC = AddBC,
         Add = { Add, AddB, AddC, AddBC },
         All = { Add, AddB, AddC, AddBC } }
