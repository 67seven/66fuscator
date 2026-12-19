local VOpcode = dofile("src/66main/VOpcode.lua")

local Close = setmetatable({}, { __index = VOpcode })
Close.__index = Close
function Close.new()
    local self = VOpcode.new()
    self.OverrideString = "local A=Inst[OP_A];local Cls={};for Idx=1,#Lupvals do local List=Lupvals[Idx];for Idz=0,#List do local Upv=List[Idz];local NStk=Upv[1];local Pos=Upv[2]; if NStk==Stk and Pos>=A then Cls[Pos]=NStk[Pos];Upv[1]=Cls;end;end;end;"
    return setmetatable(self, Close)
end
Close.OpName = "Close"
function Close:IsInstruction(i) return i.OpCode == "Close" end
function Close:GetObfuscated(ctx) return self.OverrideString end

return { Close = Close, All = { Close } }
