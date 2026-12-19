local VOpcode = dofile("src/66main/VOpcode.lua")

local function makeClass(name, override, matchOp, mutateFn)
    local cls = setmetatable({}, { __index = VOpcode })
    cls.__index = cls
    function cls.new()
        local self = VOpcode.new()
        self.OverrideString = override
        return setmetatable(self, cls)
    end
    function cls:IsInstruction(i) return matchOp(i) end
    function cls:GetObfuscated(ctx) return self.OverrideString end
    if mutateFn then
        function cls:Mutate(i) mutateFn(i) end
    end
    cls.OpName = name
    return cls
end

local ForPrep = makeClass("ForPrep",
    "local A=Inst[OP_A];Stk[A]=(Stk[A] or 0)-(Stk[A+2] or 0);InstrPoint=Inst[OP_B];",
    function(i) return i.OpCode == "ForPrep" end,
    function(i) i.B = i.B + i.PC + 1 end)

local ForLoop = makeClass("ForLoop",
    [[
local A = Inst[OP_A];
local step = Stk[A + 2];
local index = Stk[A] + step;
local limit = Stk[A + 1];
local loops;
if step == Abs(step) then
    loops = index <= limit;
else
    loops = index >= limit;
end;
if loops then
    Stk[A] = index;
    Stk[A + 3] = index;
    InstrPoint = Inst[OP_B];
end;
]],
    function(i) return i.OpCode == "ForLoop" end,
    function(i) i.B = i.B + i.PC + 1 end)

return { ForPrep = ForPrep, ForLoop = ForLoop, All = { ForPrep, ForLoop } }
