local Compression = {}
local BASE36 = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"

local function toBase36(value)
    local s = ""
    repeat
        local idx = (value % 36) + 1
        s = BASE36:sub(idx, idx) .. s
        value = math.floor(value / 36)
    until value == 0
    return s
end

local function compress(bytes)
    local dict = {}
    for i = 0, 255 do dict[string.char(i)] = i end
    local w, out = "", {}
    for i = 1, #bytes do
        local b = bytes:sub(i, i)
        local wc = w .. b
        if dict[wc] then w = wc
        else
            out[#out+1] = dict[w]
            dict[wc] = #dict
            w = b
        end
    end
    if #w > 0 then out[#out+1] = dict[w] end
    return out
end

function Compression.CompressedToString(list)
    local parts = {}
    for _, n in ipairs(list) do
        local b = toBase36(n)
        parts[#parts+1] = toBase36(#b) .. b
    end
    return table.concat(parts)
end

function Compression.Create(script, settings)
    local compressed = Compression.CompressedToString(compress(script))
    local out = {
        "local GetFEnv = getfenv;",
        "local Char = string.char;",
        "local Ver = GetFEnv()['_VERSION'];",
        "local function decompress(b) local c,d,e='','',{} local f=tonumber(string.sub(Ver,1,1))-tonumber(string.sub(Ver,2,2))+207 local g={} for h=0,f-1 do g[h]=Char(h) end local i=tonumber(string.sub(Ver,1,1)) local function k() local l=tonumber(string.sub(b,i,i),36) i=i+1 local m=tonumber(string.sub(b,i,i+l-1),36) i=i+l return m end c=Char(k()) e[1]=c while i<#b do local n=k() local dd if g[n] then dd=g[n] else dd=c..string.sub(c,1,1) end g[f]=c..string.sub(dd,1,1) e[#e+1],c,f=dd,dd,f+1 end return table.concat(e) end;",
        "local ByteString=decompress('77FUS|" .. compressed .. "');",
        "return loadstring(ByteString)(string.byte,Char,string.sub,table.concat,math.ldexp,GetFEnv,setmetatable,select,unpack,tonumber,next,table.insert,math.floor,nil,nil,nil,string.gsub,math.abs,nil,nil)"
    }
    return table.concat(out, "\n")
end

return Compression
