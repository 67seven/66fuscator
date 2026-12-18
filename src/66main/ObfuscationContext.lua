local ObfuscationContext = {}
ObfuscationContext.__index = ObfuscationContext
local ChunkStep = { ParameterCount=0,StringTable=1,Instructions=2,Constants=3,Functions=4,LineInfo=5,StepCount=6 }
local InstructionStep1 = { Type=0,A=1,B=2,C=3,StepCount=4 }
local InstructionStep2 = { Op=0,Bx=1,D=2,StepCount=3 }
local function shuffle(t) for i=#t,2,-1 do local j=math.random(i); t[i],t[j]=t[j],t[i] end; return t end
function ObfuscationContext.new(chunk)
  local self = setmetatable({}, ObfuscationContext)
  self.HeadChunk = chunk
  self.ChunkSteps = shuffle({0,1,2,3,4,5})
  self.InstructionSteps1 = shuffle({0,1,2,3})
  self.InstructionSteps2 = shuffle({0,1,2})
  self.ConstantMapping = shuffle({0,1,2,3})
  self.PolymorphicOffsets = { math.random(1,100),math.random(1,100),math.random(1,100),math.random(1,100) }
  self.InstructionMapping = {}
  self.PrimaryXorKey = math.random(0,255)
  self.IXorKey1 = math.random(0,255)
  self.IXorKey2 = math.random(0,255)
  return self
end
ObfuscationContext.ChunkStep = ChunkStep
ObfuscationContext.InstructionStep1 = InstructionStep1
ObfuscationContext.InstructionStep2 = InstructionStep2
return ObfuscationContext
