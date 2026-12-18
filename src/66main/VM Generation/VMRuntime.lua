local VMRuntime = {}
VMRuntime.Handlers = {}

function VMRuntime.Register(enum, fn) VMRuntime.Handlers[enum] = fn end

function VMRuntime.Run(bytecode, opts)
    opts = opts or {}
    local ByteString = bytecode
    local Pos = 1
    local XOR_KEY = opts.xorKey or 0
    local BitXOR = opts.bxor or function(a,b) local p,c=1,0; while a>0 and b>0 do local ra,rb=a%2,b%2; if ra~=rb then c=c+p end; a,b,p=(a-ra)/2,(b-rb)/2,p*2 end; if a<b then a=b end; while a>0 do local ra=a%2; if ra>0 then c=c+p end; a,p=(a-ra)/2,p*2 end; return c end
    local Byte = string.byte
    local Sub = string.sub
    local Char = string.char
    local Floor = math.floor
    local Select = select

    local function gBits8()
        local v = BitXOR(Byte(ByteString, Pos, Pos), XOR_KEY); Pos = Pos + 1; return v
    end

    local function Wrap(Chunk, Upvalues)
        local Instr = Chunk[1]
        local Const = Chunk[2]
        local Proto = Chunk[3]
        local Params = Chunk[4]
        return function(...)
            local InstrPoint = 1
            local Stk = {}
            local Top, PCount = 0, Select('#', ...)
            local Args = {...}
            while true do
                local Inst = Instr[InstrPoint]
                if not Inst then break end
                local Enum = Inst[1]
                local h = VMRuntime.Handlers[Enum]
                if not h then error("unknown opcode " .. tostring(Enum)) end
                h({ Inst = Inst, Instr = Instr, InstrPoint = InstrPoint, Const = Const, Proto = Proto, Params = Params, Stk = Stk, Top = Top, PCount = PCount, Args = Args, Upvalues = Upvalues })
                InstrPoint = InstrPoint + 1
            end
        end
    end
    return Wrap
end

return VMRuntime
