local VOpcode = dofile("src/66main/VOpcode.lua")

local GetUpval = setmetatable({}, { __index = VOpcode })
GetUpval.__index = GetUpval
function GetUpval.new()
    local self = VOpcode.new()
    self.OverrideString = "local UV = Upvalues[Inst[OP_B]];Stk[Inst[OP_A]]=UV[1][UV[2]];"
    return setmetatable(self, GetUpval)
end
GetUpval.OpName = "GetUpval"
function GetUpval:IsInstruction(i) return i.OpCode == "GetUpval" end
function GetUpval:GetObfuscated(ctx) return self.OverrideString end

local SetUpval = setmetatable({}, { __index = VOpcode })
SetUpval.__index = SetUpval
function SetUpval.new()
    local self = VOpcode.new()
    self.OverrideString = "local UV = Upvalues[Inst[OP_B]];UV[1][UV[2]]=Stk[Inst[OP_A]];"
    return setmetatable(self, SetUpval)
end
SetUpval.OpName = "SetUpval"
function SetUpval:IsInstruction(i) return i.OpCode == "SetUpval" end
function SetUpval:GetObfuscated(ctx) return self.OverrideString end

return { GetUpval = GetUpval, SetUpval = SetUpval, All = { GetUpval, SetUpval } }
