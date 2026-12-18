local Opcodes = {}
Opcodes.Add = dofile("src/66main/Opcodes/OpAdd.lua")
Opcodes.Polymorphic = dofile("src/66main/Opcodes/OpPolymorphic.lua")
Opcodes.Prep = dofile("src/66main/Opcodes/OpPrep.lua")
Opcodes.Push = dofile("src/66main/Opcodes/OpPush.lua")
Opcodes.Core = dofile("src/66main/Opcodes/OpCore.lua")
Opcodes.GetTable = dofile("src/66main/Opcodes/OpGetTable.lua")
Opcodes.SetTable = dofile("src/66main/Opcodes/OpSetTable.lua")

for k, v in pairs(Opcodes.Prep) do Opcodes[k] = v end
for k, v in pairs(Opcodes.Push) do Opcodes[k] = v end
for k, v in pairs(Opcodes.GetTable) do Opcodes[k] = v end
for k, v in pairs(Opcodes.SetTable) do Opcodes[k] = v end

Opcodes.Move = Opcodes.Core.Move
Opcodes.MoveList = Opcodes.Core.MoveList
Opcodes.GetGlobal = Opcodes.Core.GetGlobal
Opcodes.SetGlobal = Opcodes.Core.SetGlobal
Opcodes.Return = Opcodes.Core.Return
Opcodes.ReturnB0 = Opcodes.Core.ReturnB0
Opcodes.ReturnB1 = Opcodes.Core.ReturnB1
Opcodes.ReturnB2 = Opcodes.Core.ReturnB2
Opcodes.ReturnB3 = Opcodes.Core.ReturnB3
Opcodes.ReturnBgt3 = Opcodes.Core.ReturnBgt3

return Opcodes
