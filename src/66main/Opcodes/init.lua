local Opcodes = {}
Opcodes.Add = dofile("src/66main/Opcodes/OpAdd.lua")
Opcodes.Polymorphic = dofile("src/66main/Opcodes/OpPolymorphic.lua")
Opcodes.Prep = dofile("src/66main/Opcodes/OpPrep.lua")
Opcodes.Push = dofile("src/66main/Opcodes/OpPush.lua")
Opcodes.Core = dofile("src/66main/Opcodes/OpCore.lua")
Opcodes.GetTable = dofile("src/66main/Opcodes/OpGetTable.lua")
Opcodes.SetTable = dofile("src/66main/Opcodes/OpSetTable.lua")

-- Flatten everything into All[]
Opcodes.All = {}
local function add(ns)
    if type(ns) == "table" then
        for _, v in pairs(ns) do
            if type(v) == "table" and v.new then
                table.insert(Opcodes.All, v)
            elseif type(v) == "table" then
                add(v)  -- nested namespace like Return = { ReturnBgt3, ReturnB2, ... }
            end
        end
    end
end

-- Add non-namespace singleton classes
table.insert(Opcodes.All, Opcodes.Core.Move)
table.insert(Opcodes.All, Opcodes.Core.MoveList)
table.insert(Opcodes.All, Opcodes.Core.GetGlobal)
table.insert(Opcodes.All, Opcodes.Core.SetGlobal)
for _, cls in ipairs(Opcodes.Core.Return) do table.insert(Opcodes.All, cls) end
add(Opcodes.Add)
add(Opcodes.Prep)
add(Opcodes.Push)
add(Opcodes.GetTable)
add(Opcodes.SetTable)
add(Opcodes.Polymorphic)

-- Common shortcuts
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
