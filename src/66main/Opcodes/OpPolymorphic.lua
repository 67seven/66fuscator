local VOpcode = dofile("src/66main/VOpcode.lua")

local OpPolymorphic = setmetatable({}, { __index = VOpcode })
OpPolymorphic.__index = OpPolymorphic
function OpPolymorphic.new()
    local self = VOpcode.new()
    self.ObfuscatedOverride = ""
    self.Owner = nil
    self.OverrideString = ""
    return setmetatable(self, OpPolymorphic)
end
function OpPolymorphic:IsInstruction(i) return i.OpCode == "Polymorphic" end
function OpPolymorphic:GetObfuscated(ctx) return self.ObfuscatedOverride end

local OpDynamic = setmetatable({}, { __index = VOpcode })
OpDynamic.__index = OpDynamic
function OpDynamic.new()
    local self = VOpcode.new()
    self.ObfuscatedOverride = ""
    self.Owner = nil
    self.OverrideString = ""
    return setmetatable(self, OpDynamic)
end
function OpDynamic:IsInstruction(i) return i.OpCode == "Dynamic" end
function OpDynamic:GetObfuscated(ctx) return self.ObfuscatedOverride end

return { OpPolymorphic = OpPolymorphic, OpDynamic = OpDynamic }
