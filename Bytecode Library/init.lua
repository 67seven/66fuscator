local base = ...
return {
    IR = {
        Chunk = require(base .. ".IR.Chunk"),
        Instruction = require(base .. ".IR.Instruction"),
        Opcode = require(base .. ".IR.Opcode"),
        InstructionType = require(base .. ".IR.InstructionType"),
        Constant = require(base .. ".IR.Constant"),
    },
    Bytecode = {
        Serializer = require(base .. ".Bytecode.Serializer"),
        Deserializer = require(base .. ".Bytecode.Deserializer"),
    },
}
