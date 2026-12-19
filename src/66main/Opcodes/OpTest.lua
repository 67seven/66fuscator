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

local Test = makeClass("Test",
    "if Stk[Inst[OP_A]] then InstrPoint=InstrPoint+1;else InstrPoint=Inst[OP_B];end;",
    function(i) return i.OpCode == "Test" and i.C == 0 end,
    function(i)
        i.B = i.PC + i.Chunk.Instructions[i.PC + 2].B + 2
        i.InstructionType = InstructionType.AsBxC
    end)

local TestC = makeClass("TestC",
    "if not Stk[Inst[OP_A]] then InstrPoint=InstrPoint+1;else InstrPoint=Inst[OP_B];end;",
    function(i) return i.OpCode == "Test" and i.C ~= 0 end,
    function(i)
        i.B = i.PC + i.Chunk.Instructions[i.PC + 2].B + 2
        i.InstructionType = InstructionType.AsBxC
    end)

local TestSet = makeClass("TestSet",
    "local B=Stk[Inst[OP_C]];if B then InstrPoint=InstrPoint+1;else Stk[Inst[OP_A]]=B;InstrPoint=Inst[OP_B];end;",
    function(i) return i.OpCode == "TestSet" and i.C == 0 end,
    function(i)
        i.C = i.B
        i.B = i.PC + i.Chunk.Instructions[i.PC + 2].B + 2
        i.InstructionType = InstructionType.AsBxC
    end)

local TestSetC = makeClass("TestSetC",
    "local B=Stk[Inst[OP_C]];if not B then InstrPoint=InstrPoint+1;else Stk[Inst[OP_A]]=B;InstrPoint=Inst[OP_B];end;",
    function(i) return i.OpCode == "TestSet" and i.C ~= 0 end,
    function(i)
        i.C = i.B
        i.B = i.PC + i.Chunk.Instructions[i.PC + 2].B + 2
        i.InstructionType = InstructionType.AsBxC
    end)

return { Test = Test, TestC = TestC, TestSet = TestSet, TestSetC = TestSetC, All = { Test, TestC, TestSet, TestSetC } }
