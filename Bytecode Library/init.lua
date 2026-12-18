local base = "Bytecode Library"
return {
    IR = {
        Chunk = dofile(base .. "/IR/Chunk.lua"),
        Instruction = dofile(base .. "/IR/Instruction.lua"),
        Opcode = dofile(base .. "/IR/Opcode.lua"),
        InstructionType = dofile(base .. "/IR/InstructionType.lua"),
        Constant = dofile(base .. "/IR/Constant.lua"),
    },
    Bytecode = {
        Serializer = dofile(base .. "/Bytecode/Serializer.lua"),
        Deserializer = dofile(base .. "/Bytecode/Deserializer.lua"),
    },
}
