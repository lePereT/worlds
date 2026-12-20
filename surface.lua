-- A complete small example of the common term language.
-- Run with the library on the Lua path.
local W=require 'worlds'
local G,N,Q,R=W.geometry,W.native,W.equation,W.relation

-- One published junction. Every left port can reach every right port.
local rows,left,right,ports={home=G.M()},{},{},{}
for i=1,4 do
  left[i]='a'..i; right[i]='b'..i
  rows[left[i]]=G.S('home'); rows[right[i]]=G.S('home')
  ports[#ports+1]=left[i]; ports[#ports+1]=right[i]
end
rows.producer=G.F('home',left,right)
local child=assert(N.publish(rows,{producer=true},ports))
rows.producer=nil

local top=R.new({state='string'},{{state='ready'},{state='halted'}})
local ready=R.new(top.types,{{state='ready'}})
local function programme(ground)
  -- A return alone would be a closed causal circle.
  local r={home=G.M()}
  for _,name in ipairs(ports) do r[name]=rows[name] end
  local before={known={home=true},old={}}
  local inputs={table.unpack(right)}
  if ground then
    inputs[#inputs+1]='feed'
    r.feed=G.S('home'); before.old.feed=2
  end
  r.turn=G.F('home',inputs,left)
  local ok=G.condition(r,before,{turn=true},nil,{children={child}})
  -- The Boolean native condition is a factor on the empty heading.
  -- Every future step in this question assumes a fresh encounter.
  local again=Q.cut({ready,ok,Q.var('again')},{'state'})
  return {term=Q.nu('again',top,again),observer='sustained',freshIngress=ground}
end

local original=programme(true)
local established=assert(Q.establish(original,ready))
assert(next(established(original).rows))
local revised=programme(false)
local old,reason=established(revised)
assert(old==nil and reason=='context')
local _,why,row=Q.establish(revised,ready)
assert(why=='gain' and row.state=='ready')
print('The grounded service can continue. Removing ingress invalidates the claim for '..row.state..'.')
