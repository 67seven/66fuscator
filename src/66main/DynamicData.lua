local DynamicData = {}
DynamicData.__index = DynamicData
function DynamicData.new()
  return setmetatable({ Virtual=nil,OverrideString="",PreviousData=nil,PreviousOpcode=nil }, DynamicData)
end
return DynamicData
