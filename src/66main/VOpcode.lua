local VOpcode = {}
VOpcode.__index = VOpcode
function VOpcode.new() return setmetatable({ VIndex=0, Previous=nil, OverrideString="" }, VOpcode) end
function VOpcode:IsInstruction(instruction) return false end
function VOpcode:GetObfuscated(context) return "" end
function VOpcode:Mutate(instruction) end
return VOpcode
