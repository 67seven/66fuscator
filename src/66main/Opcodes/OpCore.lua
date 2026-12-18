-- Pure Lua 5.1 ports of: OpMove, OpMoveList, OpGetGlobal, OpSetGlobal, OpReturn*
local VOpcode = dofile("src/66main/VOpcode.lua")

local function makeClass(name, override, matchOp, mutateFn)
    local cls = setmetatable({}, { __index = VOpcode })
    cls.__index = cls
    function cls.new()
        local self = VOpcode.new()
        self.OverrideString = override
        return setmetatable(self, cls)
    end
    function cls:IsInstruction(i)
        return matchOp(i)
    end
    function cls:GetObfuscated(ctx) return self.OverrideString end
    if mutateFn then
        function cls:Mutate(i) mutateFn(i) end
    end
    cls.OpName = name
    return cls
end

-- Move
local Move = makeClass("Move", "Stk[Inst[OP_A]]=Stk[Inst[OP_B]];",
    function(i) return i.OpCode == "Move" end)

-- MoveList
local MoveList = makeClass("MoveList", [[
local A = Inst[OP_A];
local B = Inst[OP_B];
local diff = Inst[OP_C];
for i = A, B do
    Stk[i] = Stk[i - diff];
end;
]], function(i) return i.OpCode == "MoveList" end,
    function(i) i.B = i.B + 1 end)

-- GetGlobal
local GetGlobal = makeClass("GetGlobal", "Stk[Inst[OP_A]]=Env[Const[Inst[OP_B]]];",
    function(i) return i.OpCode == "GetGlobal" end,
    function(i) i.B = i.B + 1 end)

-- SetGlobal
local SetGlobal = makeClass("SetGlobal", "Env[Const[Inst[OP_B]]]=Stk[Inst[OP_A]];",
    function(i) return i.OpCode == "SetGlobal" end,
    function(i) i.B = i.B + 1 end)

-- Return variants
local ReturnBgt3 = makeClass("Return",
    [[
local A = Inst[OP_A];
do return Unpack(Stk, A, A + Inst[OP_B]) end;
]],
    function(i) return i.OpCode == "Return" and i.B > 3 end,
    function(i) i.B = i.B - 2 end)

local ReturnB2 = makeClass("ReturnB2",
    [[do return Stk[Inst[OP_A]] end]],
    function(i) return i.OpCode == "Return" and i.B == 2 end)

local ReturnB3 = makeClass("ReturnB3",
    [[
local A = Inst[OP_A];
do return Stk[A], Stk[A + 1] end
]],
    function(i) return i.OpCode == "Return" and i.B == 3 end)

local ReturnB0 = makeClass("ReturnB0",
    [[
local A = Inst[OP_A];
do return Unpack(Stk, A, Top) end;
]],
    function(i) return i.OpCode == "Return" and i.B == 0 end)

local ReturnB1 = makeClass("ReturnB1", "do return end;",
    function(i) return i.OpCode == "Return" and i.B == 1 end)

return {
    Move = Move,
    MoveList = MoveList,
    GetGlobal = GetGlobal,
    SetGlobal = SetGlobal,
    Return = { ReturnBgt3, ReturnB2, ReturnB3, ReturnB0, ReturnB1 },
    ReturnBgt3 = ReturnBgt3,
    ReturnB2 = ReturnB2,
    ReturnB3 = ReturnB3,
    ReturnB0 = ReturnB0,
    ReturnB1 = ReturnB1,
}
