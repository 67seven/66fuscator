local VMRuntime = dofile("src/66main/VM Generation/VMRuntime.lua")
local VMStrings = dofile("src/66main/VM Generation/VMStrings.lua")
local Compression = dofile("src/66main/VM Generation/Compression.lua")
local Opcodes = dofile("src/66main/Opcodes/init.lua")

assert(type(VMRuntime.Run) == "function")
assert(type(VMStrings.VMP1) == "string")
assert(type(Compression.Create) == "function")
assert(Opcodes.Add and Opcodes.Add.OpAdd, "OpAdd module missing")

local add = Opcodes.Add.OpAdd.new()
assert(add.OverrideString == "Stk[Inst[OP_A]]=Stk[Inst[OP_B]]+Stk[Inst[OP_C]];")
assert(add:IsInstruction({ OpCode = "Add", B = 1, C = 2 }) == true)
assert(add:IsInstruction({ OpCode = "Add", B = 300, C = 2 }) == false)

local addB = Opcodes.Add.OpAddB.new()
local inst = { OpCode = "Add", A = 0, B = 300, C = 2 }
addB:Mutate(inst)
assert(inst.B == 45, "Mutate should subtract 255, got " .. tostring(inst.B))

print("runtime_smoke OK under " .. _VERSION)
