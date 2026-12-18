local Constant = {}
Constant.__index = Constant
function Constant.new(data)
    return setmetatable({ Data = data, TamperConstant = false }, Constant)
end
return Constant
