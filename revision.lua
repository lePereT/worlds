-- A response at i needs both rights. Either known absence forbids it.
local W=require 'worlds'
local R,Q,C=W.relation,W.equation,W.cover
local function indices(...)
  local rows={}
  for i,v in ipairs{...} do rows[i]={i=v} end
  return R.new({i='integer'},rows)
end
local yes=R.new({},{{}})
local V=Q.var
local t=W.track({domain=indices(1,2),absentX=indices(1,2),absentY=indices(1)},{
  {'covered',Q.union(V('absentX'),V('absentY'))},
  {'gap',C.gap(V('domain'),V('covered'),{'i'})},
  {'refused',Q.minus(yes,Q.cut({V('gap')},{}))}
})
local at={observer='any response',owner='A'}
local use=assert(t.retain('refused',at,yes))
local function check(edit,expected,count)
  local stats=t.revise(edit)
  local result=use(at)
  assert((result~=nil)==expected and stats.checked==count)
  print('Refusal established',expected,'equations checked',count)
end
check({absentX=indices(2)},true,1)   -- another absence still covers 1
check({absentY=indices()},false,3)   -- lost the last reason
check({absentY=indices(1)},true,3)   -- recovered
check({domain=indices(1,2,3)},false,2) -- new obligation
