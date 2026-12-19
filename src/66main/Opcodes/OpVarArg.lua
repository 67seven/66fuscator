local VOpcode = dofile("src/66main/VOpcode.lua")

local VarArg = setmetatable({}, { __index = VOpcode })
VarArg.__index = VarArg
function VarArg.new()
    local self = VOpcode.new()
    self.OverrideString = [=[
local A = Inst[OP_A];
local B = Inst[OP_B];
for Idx = A, B do
    Stk[Idx] = Vararg[Idx - A];
end;]=]
    return setmetatable(self, VarArg)
end
VarArg.OpName = "VarArg"
function VarArg:IsInstruction(i) return i.OpCode == "VarArg" and i.B ~= 0 end
function VarArg:GetObfuscated(ctx) return self.OverrideString end
function VarArg:Mutate(i) i.B = i.B + i.A - 2 end

local VarArgB0 = setmetatable({}, { __index = VOpcode })
VarArgB0.__index = VarArgB0
function VarArgB0.new()
    local self = VOpcode.new()
    self.OverrideString = [=[
local A = Inst[OP_A];
Top = A + Varargsz - 1;
for Idx = A, Top do
    local VA = Vararg[Idx - A];
    Stk[Idx] = VA;
end;]=]
    return setmetatable(self, VarArgB0)
end
VarArgB0.OpName = "VarArgB0"
function VarArgB0:IsInstruction(i) return i.OpCode == "VarArg" and i.B == 0 end
function VarArgB0:GetObfuscated(ctx) return self.OverrideString end

return { VarArg = VarArg, VarArgB0 = VarArgB0, All = { VarArg, VarArgB0 } }
