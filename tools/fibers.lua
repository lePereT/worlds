-- In the second run require the native reaction at every actual advance.
local W=require 'worlds'
local join=W.join
local advance,count,seeds=W.advance,0,0
function W.advance(g,d,eq)
  local joined=join({W.boundary(g),d},eq)
  local w,names=W.describe(joined)
  -- Explicit test-host authority for initialisation from the empty world.
  for _,f in ipairs(joined:faces()) do
    if #W.inputs(f)==0 then
      assert(#W.boundary(g):strands()==0,debug.traceback('source outside initialisation'))
      assert(not W.geometry.react(w.rows,w.before,w.active))
      local face=w.rows[names[f]]
      seeds=seeds+1
      local id='seed'..seeds
      w.rows[id]=W.geometry.S(face.home)
      w.before.old[id],w.before.known[face.home]=2,true
      face.inputs={id}
    end
  end
  local a,why=W.geometry.react(w.rows,w.before,w.active)
  if not a then
    print(why,debug.traceback())
    for _,f in ipairs(joined:faces()) do print(W.name(f),#W.inputs(f),#W.outputs(f)) end
    error(why)
  end
  local live={}
  for _,x in ipairs(joined:egress()) do live[#live+1]=names[x] end
  local _,b=W.geometry.boundary(w.rows,a,live)
  for _,x in ipairs(joined:strands()) do
    assert((a.old[names[x]]==2)==joined:is_terminal(x))
  end
  local nextWorld,img=advance(g,d,eq)
  assert(#nextWorld:strands()==#live)
  for _,k in ipairs(live) do assert(b.old[k]==2) end
  count=count+1
  return nextWorld,img
end
dofile('tests/run.lua')
assert(count>0)
print('PASS Fibers native replay',count,'advances',seeds,'authorised start inputs')
