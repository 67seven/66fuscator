local InstructionType = dofile("Bytecode Library/IR/InstructionType.lua")
local Opcode = dofile("Bytecode Library/IR/Opcode.lua")

local InstructionMappings = {
    [Opcode.Move]=InstructionType.ABC, [Opcode.LoadConst]=InstructionType.ABx,
    [Opcode.LoadBool]=InstructionType.ABC, [Opcode.LoadNil]=InstructionType.ABC,
    [Opcode.GetUpval]=InstructionType.ABC, [Opcode.GetGlobal]=InstructionType.ABx,
    [Opcode.GetTable]=InstructionType.ABC, [Opcode.SetGlobal]=InstructionType.ABx,
    [Opcode.SetUpval]=InstructionType.ABC, [Opcode.SetTable]=InstructionType.ABC,
    [Opcode.NewTable]=InstructionType.ABC, [Opcode.Self]=InstructionType.ABC,
    [Opcode.Add]=InstructionType.ABC, [Opcode.Sub]=InstructionType.ABC,
    [Opcode.Mul]=InstructionType.ABC, [Opcode.Div]=InstructionType.ABC,
    [Opcode.Mod]=InstructionType.ABC, [Opcode.Pow]=InstructionType.ABC,
    [Opcode.BOR]=InstructionType.ABC, [Opcode.BAND]=InstructionType.ABC,
    [Opcode.BXOR]=InstructionType.ABC, [Opcode.BLSHFT]=InstructionType.ABC,
    [Opcode.BRSHFT]=InstructionType.ABC, [Opcode.BNOT]=InstructionType.ABC,
    [Opcode.INTDIV]=InstructionType.ABC, [Opcode.Unm]=InstructionType.ABC,
    [Opcode.Not]=InstructionType.ABC, [Opcode.Len]=InstructionType.ABC,
    [Opcode.Concat]=InstructionType.ABC, [Opcode.Jmp]=InstructionType.AsBx,
    [Opcode.Eq]=InstructionType.ABC, [Opcode.Lt]=InstructionType.ABC,
    [Opcode.Le]=InstructionType.ABC, [Opcode.Test]=InstructionType.ABC,
    [Opcode.TestSet]=InstructionType.ABC, [Opcode.Call]=InstructionType.ABC,
    [Opcode.TailCall]=InstructionType.ABC, [Opcode.Return]=InstructionType.ABC,
    [Opcode.ForLoop]=InstructionType.AsBx, [Opcode.ForPrep]=InstructionType.AsBx,
    [Opcode.TForLoop]=InstructionType.ABC, [Opcode.SetList]=InstructionType.ABC,
    [Opcode.Close]=InstructionType.ABC, [Opcode.Closure]=InstructionType.ABx,
    [Opcode.VarArg]=InstructionType.ABC,
}

local Instruction = {}
Instruction.__index = Instruction

function Instruction.new(chunk, opcode)
    local self = setmetatable({
        Chunk = chunk, OpCode = opcode,
        InstructionType = InstructionMappings[opcode] or InstructionType.ABC,
        A = 0, B = 0, C = 0, E = 0, F = 0, Data = 0,
        Untouched = false, HasObfuscation = false, ObfuscationType = nil,
        ObfuscatedBy = nil, CustomData = nil, PolymorphicData = nil,
        ConstantReference = nil, KBReference = nil, KCReference = nil,
        PrototypeReference = nil, InstructionReference = nil,
    }, Instruction)
    return self
end

function Instruction:UpdateReferences() end
function Instruction:SetupReferences() end

Instruction.Mappings = InstructionMappings
return Instruction
