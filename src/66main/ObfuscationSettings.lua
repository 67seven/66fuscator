local ObfuscationSettings = {}
ObfuscationSettings.__index = ObfuscationSettings
function ObfuscationSettings.new()
  local self = setmetatable({}, ObfuscationSettings)
  self.Watermark = "66fuscator 0.6.1"
  self.EncryptStrings = true
  self.ExtraCompression = true
  self.EnhancedSecurity = true
  self.DecryptTableLen = 500
  self.DynamicOpcodeStructure = false
  return self
end
return ObfuscationSettings
