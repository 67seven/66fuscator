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

-- Sub
local Sub = makeClass("Sub",
    "Stk[Inst[OP_A]]=Stk[Inst[OP_B]]-Stk[Inst[OP_C]];",
    function(i) return i.OpCode == "Sub" and i.B <= 255 and i.C <= 255 end)
local SubB = makeClass("SubB",
    "Stk[Inst[OP_A]]=Const[Inst[OP_B]]-Stk[Inst[OP_C]];",
    function(i) return i.OpCode == "Sub" and i.B > 255 and i.C <= 255 end,
    function(i) i.B = i.B - 255 end)
local SubC = makeClass("SubC",
    "Stk[Inst[OP_A]]=Stk[Inst[OP_B]]-Const[Inst[OP_C]];",
    function(i) return i.OpCode == "Sub" and i.B <= 255 and i.C > 255 end,
    function(i) i.C = i.C - 255 end)
local SubBC = makeClass("SubBC",
    "Stk[Inst[OP_A]]=Const[Inst[OP_B]]-Const[Inst[OP_C]];",
    function(i) return i.OpCode == "Sub" and i.B > 255 and i.C > 255 end,
    function(i) i.B = i.B - 255; i.C = i.C - 255 end)

-- Mul
local Mul = makeClass("Mul",
    "Stk[Inst[OP_A]]=Stk[Inst[OP_B]]*Stk[Inst[OP_C]];",
    function(i) return i.OpCode == "Mul" and i.B <= 255 and i.C <= 255 end)
local MulB = makeClass("MulB",
    "Stk[Inst[OP_A]]=Const[Inst[OP_B]]*Stk[Inst[OP_C]];",
    function(i) return i.OpCode == "Mul" and i.B > 255 and i.C <= 255 end,
    function(i) i.B = i.B - 255 end)
local MulC = makeClass("MulC",
    "Stk[Inst[OP_A]]=Stk[Inst[OP_B]]*Const[Inst[OP_C]];",
    function(i) return i.OpCode == "Mul" and i.B <= 255 and i.C > 255 end,
    function(i) i.C = i.C - 255 end)
local MulBC = makeClass("MulBC",
    "Stk[Inst[OP_A]]=Const[Inst[OP_B]]*Const[Inst[OP_C]];",
    function(i) return i.OpCode == "Mul" and i.B > 255 and i.C > 255 end,
    function(i) i.B = i.B - 255; i.C = i.C - 255 end)

-- Div
local Div = makeClass("Div",
    "Stk[Inst[OP_A]]=Stk[Inst[OP_B]]/Stk[Inst[OP_C]];",
    function(i) return i.OpCode == "Div" and i.B <= 255 and i.C <= 255 end)
local DivB = makeClass("DivB",
    "Stk[Inst[OP_A]]=Const[Inst[OP_B]]/Stk[Inst[OP_C]];",
    function(i) return i.OpCode == "Div" and i.B > 255 and i.C <= 255 end,
    function(i) i.B = i.B - 255 end)
local DivC = makeClass("DivC",
    "Stk[Inst[OP_A]]=Stk[Inst[OP_B]]/Const[Inst[OP_C]];",
    function(i) return i.OpCode == "Div" and i.B <= 255 and i.C > 255 end,
    function(i) i.C = i.C - 255 end)
local DivBC = makeClass("DivBC",
    "Stk[Inst[OP_A]]=Const[Inst[OP_B]]/Const[Inst[OP_C]];",
    function(i) return i.OpCode == "Div" and i.B > 255 and i.C > 255 end,
    function(i) i.B = i.B - 255; i.C = i.C - 255 end)

-- Mod (note: C# OpModB has override using Const[OP_C] — replicating C# exactly)
local Mod = makeClass("Mod",
    "Stk[Inst[OP_A]]=Stk[Inst[OP_B]]%Stk[Inst[OP_C]];",
    function(i) return i.OpCode == "Mod" and i.B <= 255 and i.C <= 255 end)
local ModB = makeClass("ModB",
    "Stk[Inst[OP_A]]=Const[Inst[OP_B]]%Const[Inst[OP_C]];",
    function(i) return i.OpCode == "Mod" and i.B > 255 and i.C <= 255 end,
    function(i) i.B = i.B - 255 end)
local ModC = makeClass("ModC",
    "Stk[Inst[OP_A]]=Stk[Inst[OP_B]]%Const[Inst[OP_C]];",
    function(i) return i.OpCode == "Mod" and i.B <= 255 and i.C > 255 end,
    function(i) i.C = i.C - 255 end)
local ModBC = makeClass("ModBC",
    "Stk[Inst[OP_A]]=Const[Inst[OP_B]]%Const[Inst[OP_C]];",
    function(i) return i.OpCode == "Mod" and i.B > 255 and i.C > 255 end,
    function(i) i.B = i.B - 255; i.C = i.C - 255 end)

-- Pow
local Pow = makeClass("Pow",
    "Stk[Inst[OP_A]]=Stk[Inst[OP_B]]^Stk[Inst[OP_C]];",
    function(i) return i.OpCode == "Pow" and i.B <= 255 and i.C <= 255 end)
local PowB = makeClass("PowB",
    "Stk[Inst[OP_A]]=Const[Inst[OP_B]]^Stk[Inst[OP_C]];",
    function(i) return i.OpCode == "Pow" and i.B > 255 and i.C <= 255 end,
    function(i) i.B = i.B - 255 end)
local PowC = makeClass("PowC",
    "Stk[Inst[OP_A]]=Stk[Inst[OP_B]]^Const[Inst[OP_C]];",
    function(i) return i.OpCode == "Pow" and i.B <= 255 and i.C > 255 end,
    function(i) i.C = i.C - 255 end)
local PowBC = makeClass("PowBC",
    "Stk[Inst[OP_A]]=Const[Inst[OP_B]]^Const[Inst[OP_C]];",
    function(i) return i.OpCode == "Pow" and i.B > 255 and i.C > 255 end,
    function(i) i.B = i.B - 255; i.C = i.C - 255 end)

return {
    Sub = { Sub, SubB, SubC, SubBC },
    Mul = { Mul, MulB, MulC, MulBC },
    Div = { Div, DivB, DivC, DivBC },
    Mod = { Mod, ModB, ModC, ModBC },
    Pow = { Pow, PowB, PowC, PowBC },
    All = { Sub, SubB, SubC, SubBC, Mul, MulB, MulC, MulBC,
            Div, DivB, DivC, DivBC, Mod, ModB, ModC, ModBC,
            Pow, PowB, PowC, PowBC },
}
