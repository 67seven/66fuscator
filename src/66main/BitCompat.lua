local BitCompat = {}
local function tobit(x) x=math.floor(x); local r,b=0,1; while x>0 do if x%2==1 then r=r+b end; x=math.floor(x/2); b=b*2 end; return r end
function BitCompat.bxor(a,b) a=tobit(a); b=tobit(b); local r,bv=0,1; while a>0 or b>0 do if (a%2)~=(b%2) then r=r+bv end; a=math.floor(a/2); b=math.floor(b/2); bv=bv*2 end; return r end
function BitCompat.band(a,b) a=tobit(a); b=tobit(b); local r,bv=0,1; while a>0 and b>0 do if a%2==1 and b%2==1 then r=r+bv end; a=math.floor(a/2); b=math.floor(b/2); bv=bv*2 end; return r end
function BitCompat.bor(a,b) a=tobit(a); b=tobit(b); local r,bv=0,1; while a>0 or b>0 do if a%2==1 or b%2==1 then r=r+bv end; a=math.floor(a/2); b=math.floor(b/2); bv=bv*2 end; return r end
function BitCompat.lshift(a,n) return tobit(a)*(2^n) end
function BitCompat.rshift(a,n) return math.floor(tobit(a)/(2^n)) end
return BitCompat
