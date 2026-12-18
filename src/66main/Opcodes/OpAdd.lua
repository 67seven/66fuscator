local VOpcode = dofile("src/66main/VOpcode.lua")

local OpAdd = setmetatable({}, { __index = VOpcode })
OpAdd.__index = OpAdd
function OpAdd.new()
    local self = VOpcode.new()
    self.OverrideString = "Stk[Inst[OP_A]]=Stk[Inst[OP_B]]+Stk[Inst[OP_C]];"
    return setmetatable(self, OpAdd)
end
function OpAdd:IsInstruction(i)
    return i.OpCode == "Add" and i.B <= 255 and i.C <= 255
end
function OpAdd:GetObfuscated(ctx) return self.OverrideString end

local OpAddB = setmetatable({}, { __index = VOpcode })
OpAddB.__index = OpAddB
function OpAddB.new()
    local self = VOpcode.new()
    self.OverrideString = "Stk[Inst[OP_A]]=Const[Inst[OP_B]]+Stk[Inst[OP_C]];"
    return setmetatable(self, OpAddB)
end
function OpAddB:IsInstruction(i)
    return i.OpCode == "Add" and i.B > 255 and i.C <= 255
end
function OpAddB:GetObfuscated(ctx) return self.OverrideString end
function OpAddB:Mutate(i) i.B = i.B - 255 end

local OpAddC = setmetatable({}, { __index = VOpcode })
OpAddC.__index = OpAddC
function OpAddC.new()
    local self = VOpcode.new()
    self.OverrideString = "Stk[Inst[OP_A]]=Stk[Inst[OP_B]]+Const[Inst[OP_C]];"
    return setmetatable(self, OpAddC)
end
function OpAddC:IsInstruction(i)
    return i.OpCode == "Add" and i.B <= 255 and i.C > 255
end
function OpAddC:GetObfuscated(ctx) return self.OverrideString end
function OpAddC:Mutate(i) i.C = i.C - 255 end

local OpAddBC = setmetatable({}, { __index = VOpcode })
OpAddBC.__index = OpAddBC
function OpAddBC.new()
    local self = VOpcode.new()
    self.OverrideString = "Stk[Inst[OP_A]]=Const[Inst[OP_B]]+Const[Inst[OP_C]];"
    return setmetatable(self, OpAddBC)
end
function OpAddBC:IsInstruction(i)
    return i.OpCode == "Add" and i.B > 255 and i.C > 255
end
function OpAddBC:GetObfuscated(ctx) return self.OverrideString end
function OpAddBC:Mutate(i) i.B = i.B - 255; i.C = i.C - 255 end

return { OpAdd = OpAdd, OpAddB = OpAddB, OpAddC = OpAddC, OpAddBC = OpAddBC }
