-- One in, one out, with support on one Point. Compare full structural
-- step and an already bound native step separately. No precomputed result.
package.path=assert(arg[1])..'/?.lua;'..package.path
local W=require 'worlds'
local n=tonumber(arg[2]) or 1000
local function measure(label,step)
  for _=1,30 do step() end
  collectgarbage(); collectgarbage()
  local start=collectgarbage('count')
  collectgarbage('stop')
  local t=os.clock()
  for _=1,n do step() end
  local dt=os.clock()-t
  local allocation=(collectgarbage('count')-start)/n
  collectgarbage('restart'); collectgarbage(); collectgarbage()
  print(label,_VERSION,n,('%.6f s, %.2f KiB/step without collection, %.2f KiB retained change'):format(
    dt,allocation,collectgarbage('count')-start))
end
local function setup()
  local b=W.builder()
  local m=b:membrane()
  local p=b:point(m)
  return b,m,p
end
local b,m,p=setup()
local token=b:strand(m,{p})
local world=W.boundary(b:finish())
local d,h,x=setup()
local i,o=d:strand(h,{x}),d:strand(h,{x})
d:face(h,{i},{o})
local step=d:finish()
measure((W.version or '0.6.6')..' structural',function()
  local q=W.solve(world,step,{{from=token,to=i}})
  local kind,eq=q:step(math.huge)
  while kind=='more' do kind,eq=q:step(math.huge) end
  local image
  world,image=W.advance(world,step,eq)
  token=assert(image[o])
  assert(#world:strands()==1)
end)
if W.version~='0.7.0' then return end
local G=W.geometry
local function wire() return G.S('m',{{'s','p'}}) end
local rows={m=G.M(),p=G.P('m'),s0=wire()}
local prior={known={m=true,p=true},old={s0=2}}
local k=0
measure('0.7.0 bound native',function()
  local i='s'..k
  k=k+1
  local o,f='s'..k,'f'..k
  rows[o],rows[f]=wire(),G.F('m',{i},{o})
  local a=assert(G.react(rows,prior,{[f]=true}))
  local count
  rows,prior,count=G.boundary(rows,a,{o})
  assert(count==3 and prior.old[o]==2)
end)
