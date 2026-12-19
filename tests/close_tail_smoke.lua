local Opcodes = dofile("src/66main/Opcodes/init.lua")
local Encryption = dofile("src/66main/Encryption/Encryption.lua")

-- TailCall
local tc = Opcodes.TailCall.TailCall.new()
assert(tc:IsInstruction({ OpCode="TailCall", B=3 }))
assert(not tc:IsInstruction({ OpCode="TailCall", B=0 }))
local inst = { OpCode="TailCall", A=2, B=5 }
tc:Mutate(inst)
assert(inst.B == 5 + 2 - 1)

local tcb0 = Opcodes.TailCall.TailCallB0.new()
assert(tcb0:IsInstruction({ OpCode="TailCall", B=0 }))
local tcb1 = Opcodes.TailCall.TailCallB1.new()
assert(tcb1:IsInstruction({ OpCode="TailCall", B=1 }))

-- Close
local cls = Opcodes.Close.Close.new()
assert(cls:IsInstruction({ OpCode="Close" }))

-- Custom
local newstk = Opcodes.Custom.NewStack.new()
assert(newstk:IsInstruction({ OpCode="NewStack" }))
assert(newstk.OverrideString:find("for Idx = 0, PCount"))

local unpacktbl = Opcodes.Custom.UnpackTable.new()
assert(unpacktbl:IsInstruction({ OpCode="UnpackTable" }))

-- Encryption: encrypt + decrypt roundtrip via BitCompat
local BitCompat = dofile("src/66main/BitCompat.lua")
local dec = Encryption.Decryptor.new("testname", 16)
local plain = { 72, 101, 108, 108, 111 }  -- "Hello"
local expr = dec:Encrypt(plain)
assert(expr:sub(1, 1) == "(", "Encrypt should return parenthesized expression")
print("Encrypt output:", expr:sub(1, 60) .. "...")

-- Verify the encrypted bytes XOR back to plain
local enc = expr:match('^%(DecryptStringForm%(".-","(.-)",%d+%)%)')
local encBytes = {}
for n in enc:gmatch("\\(%d+)") do encBytes[#encBytes+1] = tonumber(n) end
assert(#encBytes == #plain, "encrypted length mismatch")
for i = 1, #plain do
    local decrypted = BitCompat.bxor(encBytes[i], dec.Table[(i-1) % #dec.Table + 1])
    assert(decrypted == plain[i], "roundtrip failed at " .. i)
end
print("Encryption roundtrip OK")

-- ConstantEncryption: simple string encryption test
local settings = { EncryptStrings = true }
local src = 'local x = "hello" local y = "world" print(x, y)'
local ce = Encryption.ConstantEncryption.new(settings, src)
local out = ce:EncryptStrings()
print("EncryptStrings replaced:", (out:find("DecryptStringForm") ~= nil))
assert(out:find("DecryptStringForm"), "strings should be encrypted")

print("close_tail_smoke OK under " .. _VERSION)
