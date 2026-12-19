local Encryption = {}

local CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"

local function randomString(len)
    local t = {}
    for i = 1, len do
        local idx = math.random(1, #CHARS)
        t[i] = CHARS:sub(idx, idx)
    end
    return table.concat(t)
end

-- Decryptor: random XOR table + random name.
Encryption.Decryptor = {}
Encryption.Decryptor.__index = Encryption.Decryptor

function Encryption.Decryptor.new(name, maxLen)
    local t = {}
    for i = 1, maxLen do t[i] = math.random(0, 255) end
    return setmetatable({ Name = name, Table = t, SLen = 0 }, Encryption.Decryptor)
end

function Encryption.Decryptor:Encrypt(bytes)
    local L = #self.Table
    local enc = {}
    for i = 1, #bytes do
        local idx = ((i - 1) % L) + 1
        enc[i] = string.char(bytes[i] ~ nil)  -- Lua 5.1 has no XOR operator; must use BitCompat
    end
    -- Rewrite using BitCompat
    local BitCompat = dofile("src/66main/BitCompat.lua")
    for i = 1, #bytes do
        local idx = ((i - 1) % L) + 1
        enc[i] = BitCompat.bxor(bytes[i], self.Table[idx])
    end
    local tableStr = {}
    for _, t in ipairs(self.Table) do tableStr[#tableStr+1] = "\\" .. t end
    local encStr = {}
    for _, e in ipairs(enc) do encStr[#encStr+1] = "\\" .. e end
    return "(DecryptStringForm(\"" .. table.concat(tableStr) .. "\",\"" .. table.concat(encStr) .. "\"," .. L .. "))"
end

-- ConstantEncryption: source-level regex-based string encryption.
Encryption.ConstantEncryption = {}
Encryption.ConstantEncryption.__index = Encryption.ConstantEncryption

function Encryption.ConstantEncryption.new(settings, source)
    return setmetatable({ _settings = settings, _src = source }, Encryption.ConstantEncryption)
end

-- Note: Lua's string patterns don't support backreferences or alternation the way .NET regex does.
-- We approximate the same regex by scanning for quoted strings and long-bracket strings separately.
function Encryption.ConstantEncryption:EncryptStrings()
    if not self._settings.EncryptStrings then return self._src end
    local src = self._src
    local matches = {}
    -- scan for '...' and "..." and [=[...]=] etc.
    -- Simple state machine: find string literal positions
    local i = 1
    while i <= #src do
        local c = src:sub(i, i)
        if c == '"' or c == "'" then
            local quote = c
            local j = i + 1
            while j <= #src do
                local ch = src:sub(j, j)
                if ch == "\\" then j = j + 2
                elseif ch == quote then break
                else j = j + 1 end
            end
            matches[#matches+1] = {start=i, stop=j, body=src:sub(i + 1, j - 1), kind="quote"}
            i = j + 1
        elseif c == "[" then
            -- check for [[ or [=*[ ... ]=*]
            local eqs = 0
            while src:sub(i + 1 + eqs, i + 1 + eqs) == "=" do eqs = eqs + 1 end
            if src:sub(i + 1 + eqs, i + 1 + eqs) == "[" then
                local closer = "]" .. ("="):rep(eqs) .. "]"
                local j = i + 2 + eqs
                local endi = src:find(closer, j, true)
                if endi then
                    matches[#matches+1] = {start=i, stop=endi + #closer - 1, body=src:sub(j, endi - 1), kind="long"}
                    i = endi + #closer
                else
                    i = i + 1
                end
            else
                i = i + 1
            end
        else
            i = i + 1
        end
    end

    -- Determine max length for the decryptor table
    local maxLen = 0
    for _, m in ipairs(matches) do
        if #m.body > maxLen then maxLen = #m.body end
    end
    if maxLen == 0 then return src end

    local dec = Encryption.Decryptor.new(randomString(50), maxLen)

    -- Replace in reverse order to keep indices valid
    for k = #matches, 1, -1 do
        local m = matches[k]
        local bytes = {}
        if m.kind == "long" then
            for j = 1, #m.body do bytes[j] = string.byte(m.body, j) end
        else
            -- Unescape Lua string escapes (approximation: treat as raw bytes for simple strings)
            for j = 1, #m.body do bytes[j] = string.byte(m.body, j) end
        end
        local enc = dec:Encrypt(bytes)
        src = src:sub(1, m.start - 1) .. enc .. src:sub(m.stop + 1)
    end

    self._src = src
    return src
end

return Encryption
