-- Mechanical content digests. No Relay or Worlds semantics live here.
-- CubeHash16/32-512 is used for portable content identity.
local M={}
local MOD=4294967296
local bit=rawget(_G,'bit') or rawget(_G,'bit32')
if not bit and rawget(_G,'jit') then bit=require('bit') end

local bxor,lshift,rshift
if bit then
  bxor=bit.bxor
  lshift=bit.lshift
  rshift=bit.rshift
else
  local function u32(x) return x%MOD end
  local function bxor2(a,b)
    a,b=u32(a),u32(b)
    local out,place=0,1
    for _=1,32 do
      local aa,bb=a%2,b%2
      if aa~=bb then out=out+place end
      a=(a-aa)/2 b=(b-bb)/2 place=place*2
    end
    return out
  end
  bxor=function(a,b,...)
    local out=bxor2(a,b)
    for i=1,select('#',...) do out=bxor2(out,select(i,...)) end
    return out
  end
  lshift=function(a,n) return (u32(a)*(2^n))%MOD end
  rshift=function(a,n) return math.floor(u32(a)/(2^n)) end
end

local function u32(x) return x%MOD end
local function rol(x,n)
  x=u32(x) n=n%32
  if n==0 then return x end
  return u32(lshift(x,n)+rshift(x,32-n))
end
local function le32(a,b,c,d) return a+b*256+c*65536+d*16777216 end
local function emit32(n)
  n=u32(n)
  local a=n%256 n=(n-a)/256
  local b=n%256 n=(n-b)/256
  local c=n%256 n=(n-c)/256
  local d=n%256
  return string.char(a,b,c,d)
end

local function rounds(x,count)
  local y={}
  for _=1,count do
    for i=0,15 do x[i+16]=u32(x[i+16]+x[i]) end
    for i=0,15 do y[bxor(i,8)]=x[i] end
    for i=0,15 do x[i]=rol(y[i],7) end
    for i=0,15 do x[i]=u32(bxor(x[i],x[i+16])) end
    for i=0,15 do y[bxor(i,2)]=x[i+16] end
    for i=0,15 do x[i+16]=y[i] end
    for i=0,15 do x[i+16]=u32(x[i+16]+x[i]) end
    for i=0,15 do y[bxor(i,4)]=x[i] end
    for i=0,15 do x[i]=rol(y[i],11) end
    for i=0,15 do x[i]=u32(bxor(x[i],x[i+16])) end
    for i=0,15 do y[bxor(i,1)]=x[i+16] end
    for i=0,15 do x[i+16]=y[i] end
  end
end

local function absorb_block(x,block)
  for i=0,7 do
    local o=i*4+1
    local a,b,c,d=block:byte(o,o+3)
    x[i]=u32(bxor(x[i],le32(a,b,c,d)))
  end
  rounds(x,16)
end

function M.cubehash512(input)
  assert(type(input)=='string','CubeHash512 input must be a string')
  local x={}
  for i=0,31 do x[i]=0 end
  x[0]=64
  x[1]=32
  x[2]=16
  rounds(x,160)

  local pos=1
  while #input-pos+1>=32 do
    absorb_block(x,input:sub(pos,pos+31))
    pos=pos+32
  end
  local tail=input:sub(pos)..string.char(0x80)
  tail=tail..string.rep('\0',32-#tail)
  absorb_block(x,tail)
  x[31]=u32(bxor(x[31],1))
  rounds(x,160)

  local raw={}
  for i=0,15 do raw[#raw+1]=emit32(x[i]) end
  local bytes=table.concat(raw)
  return (bytes:gsub('.',function(c) return string.format('%02x',c:byte()) end))
end

function M.content(domain,bytes)
  assert(type(domain)=='string' and domain~='','digest domain required')
  assert(type(bytes)=='string','digest bytes required')
  return M.cubehash512(domain..bytes)
end

return M
