local Opcodes = {}
Opcodes.Add = dofile("src/66main/Opcodes/OpAdd.lua")
Opcodes.Polymorphic = dofile("src/66main/Opcodes/OpPolymorphic.lua")
-- Register remaining 95 opcodes here as they are ported.
return Opcodes
