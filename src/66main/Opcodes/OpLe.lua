local VOpcode = dofile("src/66main/VOpcode.lua")
local InstructionType = dofile("Bytecode Library/IR/InstructionType.lua")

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

local Le = makeClass("Le",
    "if(Stk[Inst[OP_A]]<=Stk[Inst[OP_C]])then InstrPoint=InstrPoint+1;else InstrPoint=Inst[OP_B];end;",
    function(i) return i.OpCode == "Le" and i.A == 0 and i.B <= 255 and i.C <= 255 end,
    function(i)
        i.A = i.B
        i.B = i.PC + i.Chunk.Instructions[i.PC + 2].B + 2
        i.InstructionType = InstructionType.AsBxC
    end)

local LeB = makeClass("LeB",
    "if(Const[Inst[OP_A]]<=Stk[Inst[OP_C]])then InstrPoint=InstrPoint+1;else InstrPoint=Inst[OP_B];end;",
    function(i) return i.OpCode == "Le" and i.A == 0 and i.B > 255 and i.C <= 255 end,
    function(i)
        i.A = i.B - 255
        i.B = i.PC + i.Chunk.Instructions[i.PC + 2].B + 2
        i.InstructionType = InstructionType.AsBxC
    end)

local LeC = makeClass("LeC",
    "if(Stk[Inst[OP_A]]<=Const[Inst[OP_C]])then InstrPoint=InstrPoint+1;else InstrPoint=Inst[OP_B];end;",
    function(i) return i.OpCode == "Le" and i.A == 0 and i.B <= 255 and i.C > 255 end,
    function(i)
        i.A = i.B
        i.C = i.C - 255
        i.B = i.PC + i.Chunk.Instructions[i.PC + 2].B + 2
        i.InstructionType = InstructionType.AsBxC
    end)

local LeBC = makeClass("LeBC",
    "if(Const[Inst[OP_A]]<=Const[Inst[OP_C]])then InstrPoint=InstrPoint+1;else InstrPoint=Inst[OP_B];end;",
    function(i) return i.OpCode == "Le" and i.A == 0 and i.B > 255 and i.C > 255 end,
    function(i)
        i.A = i.B - 255
        i.C = i.C - 255
        i.B = i.PC + i.Chunk.Instructions[i.PC + 2].B + 2
        i.InstructionType = InstructionType.AsBxC
    end)

return { Le = Le, LeB = LeB, LeC = LeC, LeBC = LeBC, All = { Le, LeB, LeC, LeBC } }
