local PolymorphicData = {}
PolymorphicData.__index = PolymorphicData
function PolymorphicData.new()
  return setmetatable({
    DontOffsetA=false,DontOffsetB=false,DontOffsetC=false,DontOffsetE=false,DontOffsetF=false,
    IsASubtract=false,IsBSubtract=false,IsCSubtract=false,IsESubtract=false,IsFSubtract=false,
    OffsetA=0,OffsetB=0,OffsetC=0,OffsetE=0,OffsetF=0,Virtual=nil
  }, PolymorphicData)
end
return PolymorphicData
