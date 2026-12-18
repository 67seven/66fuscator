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

local GetTable = makeClass("GetTable",
    "Stk[Inst[OP_A]]=Stk[Inst[OP_B]][Stk[Inst[OP_C]]];",
    function(i) return i.OpCode == "GetTable" and i.C <= 255 end)

local GetTableConst = makeClass("GetTableConst",
    "Stk[Inst[OP_A]]=Stk[Inst[OP_B]][Const[Inst[OP_C]]];",
    function(i) return i.OpCode == "GetTable" and i.C > 255 end,
    function(i) i.C = i.C - 255 end)

return {
    GetTable = GetTable,
    GetTableConst = GetTableConst,
}
