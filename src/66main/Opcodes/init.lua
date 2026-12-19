local Opcodes = {}
Opcodes.Add = dofile("src/66main/Opcodes/OpAdd.lua")
Opcodes.Polymorphic = dofile("src/66main/Opcodes/OpPolymorphic.lua")
Opcodes.Prep = dofile("src/66main/Opcodes/OpPrep.lua")
Opcodes.Push = dofile("src/66main/Opcodes/OpPush.lua")
Opcodes.Core = dofile("src/66main/Opcodes/OpCore.lua")
Opcodes.GetTable = dofile("src/66main/Opcodes/OpGetTable.lua")
Opcodes.SetTable = dofile("src/66main/Opcodes/OpSetTable.lua")
Opcodes.Call = dofile("src/66main/Opcodes/OpCall.lua")
Opcodes.Load = dofile("src/66main/Opcodes/OpLoad.lua")
Opcodes.Jmp = dofile("src/66main/Opcodes/OpJmp.lua")
Opcodes.TForLoop = dofile("src/66main/Opcodes/OpTForLoop.lua")
Opcodes.Lt = dofile("src/66main/Opcodes/OpLt.lua")
Opcodes.Arith = dofile("src/66main/Opcodes/OpArith.lua")
Opcodes.Eq = dofile("src/66main/Opcodes/OpEq.lua")
Opcodes.Test = dofile("src/66main/Opcodes/OpTest.lua")
Opcodes.For = dofile("src/66main/Opcodes/OpFor.lua")
Opcodes.Le = dofile("src/66main/Opcodes/OpLe.lua")
Opcodes.Unary = dofile("src/66main/Opcodes/OpUnary.lua")
Opcodes.Table = dofile("src/66main/Opcodes/OpTable.lua")
Opcodes.Upval = dofile("src/66main/Opcodes/OpUpval.lua")
Opcodes.VarArg = dofile("src/66main/Opcodes/OpVarArg.lua")
Opcodes.Closure = dofile("src/66main/Opcodes/OpClosure.lua")
Opcodes.TailCall = dofile("src/66main/Opcodes/OpTailCall.lua")
Opcodes.Close = dofile("src/66main/Opcodes/OpClose.lua")
Opcodes.Custom = dofile("src/66main/Opcodes/OpCustom.lua")
Opcodes.Reverse = dofile("src/66main/Opcodes/OpReverse.lua")

Opcodes.All = {}
local function add(ns)
    if type(ns) == "table" then
        if ns.new then table.insert(Opcodes.All, ns)
        else
            for _, v in pairs(ns) do
                if type(v) == "table" then
                    if v.new then table.insert(Opcodes.All, v)
                    else add(v) end
                end
            end
        end
    end
end

table.insert(Opcodes.All, Opcodes.Core.Move)
table.insert(Opcodes.All, Opcodes.Core.MoveList)
table.insert(Opcodes.All, Opcodes.Core.GetGlobal)
table.insert(Opcodes.All, Opcodes.Core.SetGlobal)
for _, cls in ipairs(Opcodes.Core.Return) do table.insert(Opcodes.All, cls) end
add(Opcodes.Add); add(Opcodes.Prep); add(Opcodes.Push); add(Opcodes.GetTable)
add(Opcodes.SetTable); add(Opcodes.Polymorphic); add(Opcodes.Call); add(Opcodes.Load)
add(Opcodes.Jmp); add(Opcodes.TForLoop); add(Opcodes.Lt); add(Opcodes.Arith)
add(Opcodes.Eq); add(Opcodes.Test); add(Opcodes.For); add(Opcodes.Le)
add(Opcodes.Unary); add(Opcodes.Table); add(Opcodes.Upval); add(Opcodes.VarArg)
add(Opcodes.Closure); add(Opcodes.TailCall); add(Opcodes.Close); add(Opcodes.Custom)
add(Opcodes.Reverse)

-- Convenience shortcuts for older test files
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
Opcodes.LoadK = Opcodes.Load.LoadK
Opcodes.LoadB = Opcodes.Load.LoadB
Opcodes.LoadBool = Opcodes.Load.LoadBool
Opcodes.LoadBoolC = Opcodes.Load.LoadBoolC
Opcodes.LoadNilMulti = Opcodes.Load.LoadNilMulti
Opcodes.LoadNilSingle = Opcodes.Load.LoadNilSingle

-- Flatten Prep and Push classes at top level (for prep_smoke.lua etc.)
for k, v in pairs(Opcodes.Prep) do Opcodes[k] = v end
for k, v in pairs(Opcodes.Push) do Opcodes[k] = v end

return Opcodes
