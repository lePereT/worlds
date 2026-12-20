package.path='./src/?.lua;./src/?/init.lua;'..package.path

local Persistent=require('worlds._persistent')

local base={}
for i=1,100 do base[i]=i end
local internal=Persistent.sequence_concat(base,{101})

assert(Persistent.length(internal)==101,'persistent sequence length mismatch')
assert(#internal==0,'internal sequence became a table-length proxy again')

local public=Persistent.array(internal)
assert(#public==101,'public sequence view is not a dense Lua array')
for i=1,101 do assert(public[i]==i,'public sequence view changed order') end
assert(Persistent.array(internal)==public,'public sequence materialisation is not cached')

local W=require('worlds')
local Query=require('worlds.query')

local ub=W.builder()
local um=ub:membrane(nil,'compat.u')
ub:finish()
local pt=W.minter(um)('p')

local wb=W.builder()
local wm=wb:membrane(nil,'compat.w')
local ws={}
for i=1,70 do ws[i]=wb:strand(wm,{pt},'s'..i) end
local world=wb:finish()

local db=W.development_builder()
local dm=db:membrane(nil,'compat.d')
local inp=db:strand(dm,{pt},'in')
local out=db:strand(dm,{pt},'out')
db:face(dm,{inp},{out},'f')
local dev=db:finish()

local solve=W.solve(world,dev,{{from=ws[1],to=inp}})
local tag,eqs
repeat tag,eqs=solve:step(1000) until tag~='more'
assert(tag=='yes','compat Match must solve')
local r=assert(Query.realisation_for({world,dev},eqs),'compat Realisation missing')
local live=W.boundary(r:result())
local eg=live:egress()
assert(#eg==70,'persistent boundary lost egress count')
for i=1,#eg do
  assert(live:owns_strand(eg[i]),'W.boundary failed to populate sset from persistent egress')
end

print('PASS Lua 5.1 persistent/public sequence shape',178,'assertions')
