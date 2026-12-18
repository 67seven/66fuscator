local ConstantType = { Nil = 0, Boolean = 1, Number = 2, String = 3 }
local Constant = {}
Constant.__index = Constant
function Constant.new(data, ctype)
    return setmetatable({ Data = data, Type = ctype or ConstantType.String, TamperConstant = false, IsEncrypted = false, EncryptionForm = 0 }, Constant)
end
Constant.ConstantType = ConstantType
return Constant
