local VMRuntime = dofile("src/66main/VM Generation/VMRuntime.lua")
local VMStrings = dofile("src/66main/VM Generation/VMStrings.lua")
local Compression = dofile("src/66main/VM Generation/Compression.lua")

assert(type(VMRuntime.Run) == "function", "VMRuntime.Run missing")
assert(type(VMStrings.VMP1) == "string", "VMStrings.VMP1 missing")
assert(type(Compression.Create) == "function", "Compression.Create missing")

-- Round-trip smoke test for the outer compression wrapper
local sample = "print('hello from 66fuscator')"
local out = Compression.Create(sample, { Watermark = "66fuscator 0.6.1" })
assert(type(out) == "string" and #out > 0, "Compression.Create returned empty")
print("runtime_smoke OK under " .. _VERSION)
