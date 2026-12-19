local Opcode = dofile("Bytecode Library/IR/Opcode.lua")
local InstructionType = dofile("Bytecode Library/IR/InstructionType.lua")
local Constant = dofile("Bytecode Library/IR/Constant.lua")
local ConstantType = Constant.ConstantType
local Instruction = dofile("Bytecode Library/IR/Instruction.lua")
local Chunk = dofile("Bytecode Library/IR/Chunk.lua")

local Deserializer = {}
Deserializer.__index = Deserializer

local DISK_CONST_MAP = {
    [0] = ConstantType.Nil,
    [1] = ConstantType.Boolean,
    [3] = ConstantType.Number,
    [4] = ConstantType.String,
}

local STD_LUA51_OPCODE = {
    [0]="Move",[1]="LoadConst",[2]="LoadBool",[3]="LoadNil",
    [4]="GetUpval",[5]="GetGlobal",[6]="GetTable",[7]="SetGlobal",
    [8]="SetUpval",[9]="SetTable",[10]="NewTable",[11]="Self",
    [12]="Add",[13]="Sub",[14]="Mul",[15]="Div",[16]="Mod",[17]="Pow",
    [18]="Unm",[19]="Not",[20]="Len",[21]="Concat",
    [22]="Jmp",[23]="Eq",[24]="Lt",[25]="Le",[26]="Test",[27]="TestSet",
    [28]="Call",[29]="TailCall",[30]="Return",[31]="ForLoop",[32]="ForPrep",
    [33]="TForLoop",[34]="SetList",[35]="Close",[36]="Closure",[37]="VarArg",
}

local STD_LUA51_TYPE = {
    [0]="ABC",[1]="ABx",[2]="ABC",[3]="ABC",[4]="ABC",[5]="ABx",[6]="ABC",[7]="ABx",
    [8]="ABC",[9]="ABC",[10]="ABC",[11]="ABC",[12]="ABC",[13]="ABC",[14]="ABC",[15]="ABC",
    [16]="ABC",[17]="ABC",[18]="ABC",[19]="ABC",[20]="ABC",[21]="ABC",
    [22]="AsBx",[23]="ABC",[24]="ABC",[25]="ABC",[26]="ABC",[27]="ABC",
    [28]="ABC",[29]="ABC",[30]="ABC",[31]="AsBx",[32]="AsBx",
    [33]="ABC",[34]="ABC",[35]="ABC",[36]="ABx",[37]="ABC",
}

function Deserializer.new(input)
    local data
    if type(input) == "string" then
        local f = io.open(input, "rb")
        if f then data = f:read("*a"); f:close() else data = input end
    else
        error("Deserializer expects a path or byte string")
    end
    if not data or #data < 12 then
        error("Deserializer: input too small or file missing (" .. tostring(input) .. ")")
    end
    if data:sub(1, 4) ~= "\27Lua" then
        error("Deserializer: not a luac file (first bytes: " .. string.format("%q", data:sub(1, 4)) .. ")")
    end
    return setmetatable({ data = data, Pos = 1, bigEndian = false, sizeSizeT = 4, sizeNumber = 8 }, Deserializer)
end

function Deserializer:Read(n)
    local s = self.data:sub(self.Pos, self.Pos + n - 1)
    if #s < n then error("Deserializer: unexpected EOF at " .. self.Pos) end
    self.Pos = self.Pos + n
    return s
end

function Deserializer:ReadByte()
    return string.byte(self:Read(1), 1)
end

local function bytesToInt(s, bigEndian)
    local b = { string.byte(s, 1, #s) }
    if bigEndian then
        local r = 0
        for i = 1, #b do r = r * 256 + b[i] end
        return r
    else
        local r = 0
        for i = #b, 1, -1 do r = r * 256 + b[i] end
        return r
    end
end

function Deserializer:ReadInt32() return bytesToInt(self:Read(4), self.bigEndian) end
function Deserializer:ReadInt64() return bytesToInt(self:Read(8), self.bigEndian) end
function Deserializer:ReadSizeT()
    if self.sizeSizeT == 4 then return self:ReadInt32() else return self:ReadInt64() end
end

function Deserializer:ReadDouble()
    local s = self:Read(self.sizeNumber)
    local b = { string.byte(s, 1, 8) }
    if self.bigEndian then b = { b[8], b[7], b[6], b[5], b[4], b[3], b[2], b[1] } end
    local lo = b[1] + b[2]*256 + b[3]*65536 + b[4]*16777216
    local hi = b[5] + b[6]*256 + b[7]*65536 + b[8]*16777216
    local sign = (hi >= 2^31) and -1 or 1
    if sign < 0 then hi = hi - 2^31 end
    local exp = math.floor(hi / 2^20)
    local frac = (hi % 2^20) * 2^32 + lo
    if exp == 0 then return sign * frac * 2^(-1022) end
    if exp == 2047 then
        if frac == 0 then return sign * (1/0) else return 0/0 end
    end
    return sign * (1 + frac / 2^52) * 2^(exp - 1023)
end

function Deserializer:ReadString()
    local count = self:ReadSizeT()
    if count == 0 then return "" end
    local s = self:Read(count)
    return s:sub(1, count - 1)
end

function Deserializer:DecodeInstruction(chunk, index)
    local code = self:ReadInt32()
    local opnum = code % 64
    local opname = STD_LUA51_OPCODE[opnum] or opnum
    local ins = Instruction.new(chunk, opname)
    ins.OpCodeNum = opnum
    ins.Data = code
    ins.A = math.floor(code / 2^6) % 256

    local tn = STD_LUA51_TYPE[opnum] or "ABC"
    if tn == "ABC" then
        ins.B = math.floor(code / 2^23) % 512
        ins.C = math.floor(code / 2^14) % 512
    elseif tn == "ABx" then
        ins.B = math.floor(code / 2^14) % 262144
        ins.C = -1
    elseif tn == "AsBx" then
        ins.B = (math.floor(code / 2^14) % 262144) - 131071
        ins.C = -1
    end

    if opnum == 34 and ins.C == 0 then  -- standard SetList
        self.expectingSetlistData = true
    end
    return ins
end

function Deserializer:DecodeInstructions(chunk)
    local list = {}
    local count = self:ReadInt32()
    for i = 1, count do list[i] = self:DecodeInstruction(chunk, i - 1) end
    return list
end

function Deserializer:DecodeConstant()
    local tag = self:ReadByte()
    local ctype = DISK_CONST_MAP[tag]
    local c = Constant.new(nil, ctype)
    if ctype == ConstantType.Nil then c.Data = nil
    elseif ctype == ConstantType.Boolean then c.Data = self:ReadByte() ~= 0
    elseif ctype == ConstantType.Number then c.Data = self:ReadDouble()
    elseif ctype == ConstantType.String then c.Data = self:ReadString()
    else error("unknown constant tag " .. tostring(tag)) end
    return c
end

function Deserializer:DecodeConstants()
    local list = {}
    local count = self:ReadInt32()
    for i = 1, count do list[i] = self:DecodeConstant() end
    return list
end

function Deserializer:DecodeChunk()
    local c = Chunk.new()
    c.Name = self:ReadString()
    c.Line = self:ReadInt32()
    c.LastLine = self:ReadInt32()
    c.UpvalueCount = self:ReadByte()
    c.ParameterCount = self:ReadByte()
    c.VarargFlag = self:ReadByte()
    c.StackSize = self:ReadByte()
    c.Instructions = self:DecodeInstructions(c)
    c.Constants = self:DecodeConstants()
    c.Functions = self:DecodeChunks()
    for _, ins in ipairs(c.Instructions) do ins.Chunk = c end
    c:UpdateMappings()
    for _, ins in ipairs(c.Instructions) do if ins.SetupReferences then ins:SetupReferences() end end
    local count = self:ReadInt32()
    for i = 1, count do c.Instructions[i].Line = self:ReadInt32() end
    count = self:ReadInt32()
    for i = 1, count do self:ReadString(); self:ReadInt32(); self:ReadInt32() end
    count = self:ReadInt32()
    for i = 1, count do c.Upvalues[#c.Upvalues+1] = self:ReadString() end
    return c
end

function Deserializer:DecodeChunks()
    local list = {}
    local count = self:ReadInt32()
    for i = 1, count do list[i] = self:DecodeChunk() end
    return list
end

function Deserializer:DecodeFile()
    local header = self:Read(4)
    if header ~= "\27Lua" then error("Invalid luac file") end
    if self:ReadByte() ~= 0x51 then error("Only Lua 5.1 is supported") end
    self:ReadByte()
    self.bigEndian = self:ReadByte() == 0
    self:ReadByte()
    self.sizeSizeT = self:ReadByte()
    self:ReadByte()
    self.sizeNumber = self:ReadByte()
    self:ReadByte()
    return self:DecodeChunk()
end

return Deserializer
