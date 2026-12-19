local VOpcode = dofile("src/66main/VOpcode.lua")
local InstructionType = dofile("Bytecode Library/IR/InstructionType.lua")

local TForLoop = setmetatable({}, { __index = VOpcode })
TForLoop.__index = TForLoop
function TForLoop.new()
    local self = VOpcode.new()
    self.OverrideString = [[
local A = Inst[OP_A];
local C = Inst[OP_C];
local Offset = A + 2;
local Result = {
    Stk[A](Stk[A + 1], Stk[Offset])
};
for Idx = 1, C do
    Stk[Offset + Idx] = Result[Idx];
end;
local R = Stk[A + 3];
if R then
    Stk[Offset] = R;
else
    InstrPoint = InstrPoint + 1;
end;
]]
    return setmetatable(self, TForLoop)
end
function TForLoop:IsInstruction(i) return i.OpCode == "TForLoop" end
function TForLoop:GetObfuscated(ctx) return self.OverrideString end
function TForLoop:Mutate(i) i.InstructionType = InstructionType.AsBxC end

return { TForLoop = TForLoop }
