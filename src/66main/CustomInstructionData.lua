local CustomInstructionData = {}
CustomInstructionData.__index = CustomInstructionData
function CustomInstructionData.new(opcode,writtenOpcode)
  return setmetatable({ Opcode=opcode,WrittenOpcode=writtenOpcode,Preprocessed=false,NopAfterMutate=false,Mutated=false }, CustomInstructionData)
end
return CustomInstructionData
