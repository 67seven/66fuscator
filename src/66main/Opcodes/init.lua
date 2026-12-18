local Opcodes = {}
Opcodes.Add = dofile("src/66main/Opcodes/OpAdd.lua")
Opcodes.Polymorphic = dofile("src/66main/Opcodes/OpPolymorphic.lua")
Opcodes.Prep = dofile("src/66main/Opcodes/OpPrep.lua")
for k, v in pairs(Opcodes.Prep) do Opcodes[k] = v end
return Opcodes
