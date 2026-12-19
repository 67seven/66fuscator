local VOpcode = dofile("src/66main/VOpcode.lua")

local function makeClass(name, override, matchOp)
    local cls = setmetatable({}, { __index = VOpcode })
    cls.__index = cls
    function cls.new()
        local self = VOpcode.new()
        self.OverrideString = override
        return setmetatable(self, cls)
    end
    function cls:IsInstruction(i) return matchOp(i) end
    function cls:GetObfuscated(ctx) return self.OverrideString end
    cls.OpName = name
    return cls
end

local SetFenv = makeClass("SetFenv", "Env = Stk[Inst[OP_A]];", function(i) return i.OpCode == "SetFenv" end)
local GetFEnv = makeClass("GetFEnv", "Stk[Inst[OP_A]] = Env;", function(i) return i.OpCode == "GetFEnv" end)
local NewStack = makeClass("NewStack",
    "Stk = {};for Idx = 0, PCount do if Idx < Params then Stk[Idx] = Args[Idx + 1]; else break end; end;",
    function(i) return i.OpCode == "NewStack" end)
local CallSpec = makeClass("CallSpec", "Stk[Inst[OP_C]] = Stk[Inst[OP_A]](Stk[Inst[OP_B]]);",
    function(i) return i.OpCode == "CallSpec" end)
local GetTableN = makeClass("GetTableN", "Stk[Inst[OP_A]]=Stk[Inst[OP_B]][Inst[OP_C]];",
    function(i) return i.OpCode == "GetTableN" end)
local SetTableNB = makeClass("SetTableNB", "Stk[Inst[OP_A]][Inst[OP_B]]=Stk[Inst[OP_C]];",
    function(i) return i.OpCode == "SetTableNB" end)
local SetTableNC = makeClass("SetTableNC", "Stk[Inst[OP_A]][Stk[Inst[OP_B]]]=Inst[OP_C];",
    function(i) return i.OpCode == "SetTableNC" end)
local GetInstruction = makeClass("GetInstruction", "Stk[Inst[OP_A]]=Instr[InstrPoint + Inst[OP_B]];",
    function(i) return i.OpCode == "GetInstruction" end)
local PushXorKey = makeClass("PushXorKey", "", function(i) return i.OpCode == "PushXorKey" end)

local FuncDecl1 = makeClass("FuncDecl1",
    "local CurrentInst = Inst; Stk[Inst[OP_A]]=function() return CurrentInst[OP_A] end;",
    function(i) return i.OpCode == "FuncDecl1" end)
local FuncDecl2 = makeClass("FuncDecl2",
    "local CurrentInst = Inst; Stk[Inst[OP_A]]=function() return CurrentInst[OP_A] end;",
    function(i) return i.OpCode == "FuncDecl2" end)
local FuncDecl3 = makeClass("FuncDecl3",
    "local CurrentInst = Inst; Stk[Inst[OP_A]]=function() return CurrentInst[OP_A] end;",
    function(i) return i.OpCode == "FuncDecl3" end)

local LoadConstList = makeClass("LoadConstList",
    "local off = Inst[OP_A]; for i = off, Inst[OP_C] do Stk[i] = Const[i - off + 1]; end;",
    function(i) return i.OpCode == "LoadConstList" end)

local Replay = makeClass("Replay",
    "if Inst[OP_A] ~= 0 then InstrPoint = InstrPoint + Inst[OP_B]; Inst[OP_B] = 0; end;",
    function(i) return i.OpCode == "Replay" end)

local ReplayJmp = makeClass("ReplayJmp", [=[
if Inst[OP_A] == 0 then
    InstrPoint = InstrPoint + Inst[OP_B];
    local instrPointer = Inst[InstrPoint + Inst[OP_C]];
    instrPointer[OP_A] = 1;
    Inst[OP_A] = 1;
end]=],
    function(i) return i.OpCode == "ReplayJmp" end)

local UnpackTable = makeClass("UnpackTable", "return Unpack(Stk[Inst[OP_A]]);",
    function(i) return i.OpCode == "UnpackTable" end)
local CopyTable = makeClass("CopyTable",
    "local t = Stk[Inst[OP_B]] for i,v in Next,Stk[Inst[OP_A]] do t[#t+1] = v end;",
    function(i) return i.OpCode == "CopyTable" end)

return {
    SetFenv = SetFenv, GetFEnv = GetFEnv, NewStack = NewStack, CallSpec = CallSpec,
    GetTableN = GetTableN, SetTableNB = SetTableNB, SetTableNC = SetTableNC,
    GetInstruction = GetInstruction, PushXorKey = PushXorKey,
    FuncDecl1 = FuncDecl1, FuncDecl2 = FuncDecl2, FuncDecl3 = FuncDecl3,
    LoadConstList = LoadConstList, Replay = Replay, ReplayJmp = ReplayJmp,
    UnpackTable = UnpackTable, CopyTable = CopyTable,
    All = { SetFenv, GetFEnv, NewStack, CallSpec, GetTableN, SetTableNB, SetTableNC,
            GetInstruction, PushXorKey, FuncDecl1, FuncDecl2, FuncDecl3,
            LoadConstList, Replay, ReplayJmp, UnpackTable, CopyTable },
}
