local Instruction = {}
Instruction.__index = Instruction
function Instruction.new(chunk, opcode)
    return setmetatable({
        Chunk = chunk, OpCode = opcode,
        A = 0, B = 0, C = 0, D = 0, Bx = 0, E = 0, F = 0,
        InstructionType = 0, Untouched = false, HasObfuscation = false,
        ObfuscatedBy = nil, CustomData = nil, PolymorphicData = nil,
        ConstantReference = nil, KBReference = nil, KCReference = nil,
        PrototypeReference = nil
    }, Instruction)
end
function Instruction:UpdateReferences() end
function Instruction:SetupReferences() end
return Instruction
