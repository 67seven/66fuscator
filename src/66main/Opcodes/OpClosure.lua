local VOpcode = dofile("src/66main/VOpcode.lua")
local InstructionType = dofile("Bytecode Library/IR/InstructionType.lua")

local Closure = setmetatable({}, { __index = VOpcode })
Closure.__index = Closure
function Closure.new()
    local self = VOpcode.new()
    -- OverrideString has a placeholder for OP_MOVE VIndex; the emitter must
    -- call GetObfuscated after VIndex assignment with context.InstructionMapping populated.
    self.OverrideString = [[
local NewProto=Proto[Inst[OP_B]];
local uvlist = {};
local C = Inst[OP_C];
for i = 1, C, 1 do
    InstrPoint = InstrPoint + 1;
    local pseudo = Instr[InstrPoint];
    if pseudo[OP_ENUM] == OP_MOVE then
        uvlist[i - 1] = {
            Stk,
            pseudo[OP_B]
        };
    else
        uvlist[i - 1] = Upvalues[pseudo[OP_B]]
    end;
    Lupvals[(#Lupvals) + 1] = uvlist;
end;
Stk[Inst[OP_A]] = Wrap(NewProto, uvlist);]]
    return setmetatable(self, Closure)
end
function Closure:IsInstruction(i)
    if i.Junk then return false end
    local chunk = i.Chunk
    local proto = chunk and chunk.Functions and chunk.Functions[i.B + 1]
    return i.OpCode == "Closure" and proto and proto.UpvalueCount > 0
end
function Closure:GetObfuscated(ctx)
    local moveVIndex = -1
    if ctx and ctx.InstructionMapping then
        local mv = ctx.InstructionMapping["Move"]
        if mv then moveVIndex = mv.VIndex end
    end
    return self.OverrideString:gsub("OP_MOVE", tostring(moveVIndex))
end
function Closure:Mutate(i)
    i.InstructionType = InstructionType.AsBxC
    local chunk = i.Chunk
    local proto = chunk and chunk.Functions and chunk.Functions[i.B + 1]
    i.C = proto and proto.UpvalueCount or 0
end

local ClosureNU = setmetatable({}, { __index = VOpcode })
ClosureNU.__index = ClosureNU
function ClosureNU.new()
    local self = VOpcode.new()
    self.OverrideString = "Stk[Inst[OP_A]]=Wrap(Proto[Inst[OP_B]],nil);"
    return setmetatable(self, ClosureNU)
end
function ClosureNU:IsInstruction(i)
    if i.Junk then return false end
    local chunk = i.Chunk
    local proto = chunk and chunk.Functions and chunk.Functions[i.B + 1]
    return i.OpCode == "Closure" and (not proto or proto.UpvalueCount == 0)
end
function ClosureNU:GetObfuscated(ctx) return self.OverrideString end

return { Closure = Closure, ClosureNU = ClosureNU, All = { Closure, ClosureNU } }
