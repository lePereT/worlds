local T,W,D=require 'tests.check',require 'worlds',require 'worlds.data'
local R,Q,G,N=W.relation,W.equation,W.geometry,require('worlds.geometry').surface
local scalar=require 'tests.scalar'
local J,I=require 'worlds.support',require('worlds.support').incidence

-- A dormant body can escape its domain without affecting the initial iterate.
local yes,no=R.new({},{{}}),R.new({},{})
local v=Q.var('p')
local a=R.new({x='string'},{{x='a'}})
local edge=R.new({u='string',x='string'},{{u='a',x='b'}})
local bad=Q.cut({Q.rename(v,{x='u'}),edge},{'x'})
T.rejects(function() Q.solve(Q.mu('p',a,bad)) end)
-- The greatest outer iteration sees only true. At false the inner body
-- escapes. The two differences make the outer occurrence positive.
local dual=Q.minus(yes,Q.mu('q',no,Q.minus(yes,v)))
T.rejects(function() Q.solve(Q.nu('p',yes,dual)) end)
T.rejects(function() Q.solve(Q.mu('p',yes,Q.nu('q',no,v))) end)
T.eq(Q.solve(Q.nu('p',yes,Q.minus(yes,Q.nu('q',yes,Q.minus(yes,v))))),yes)
T.eq(Q.solve(Q.mu('p',yes,Q.cut({v,Q.nu('p',no,Q.var('p'))},{}))),no)
T.rejects(function() Q.solve(Q.rename(a,{x=false})) end)
T.rejects(function() D.key({[{}]=true}) end)
T.rejects(function() G.react({m=G.M(),s=G.S('m',false)},{},{}) end)
local H=require('worlds').host()
local k=H.step(function(t) return t.issue('body',{},42,{}) end)
T.rejects(function() H.withdraw(k,false) end)
T.ok(H.select(k))
local escaped
T.rejects(function() H.step(function(t) escaped=t; error('abandon') end) end)
T.rejects(escaped.wire)
T.ok(H.select(k))
T.rejects(function() G.react({},{},{},nil,{flat=true}) end)
T.rejects(function() require("tests.equality")({term=yes},a) end)
T.group('Dormant domain escapes, shadowing and abandoned encounters')

-- All finite binary Boolean relations, including empty and duplicate rows.
for mask=0,15 do
  local rows,want={},{}
  for i=0,3 do if mask&(1<<i)~=0 then
    local r={k=i>=2,v=i%2==1}
    rows[#rows+1]=r; rows[#rows+1]=r
  end end
  if mask&3==3 then want[#want+1]={k=false} end
  if mask&12==12 then want[#want+1]={k=true} end
  local a=R.new({k='boolean',v='boolean'},rows)
  T.eq(Q.solve(Q.repeated(a,'k')),R.new({k='boolean'},want))
end
T.rejects(function() Q.solve(Q.repeated(no,'absent')) end)
T.group('Repeated keys against exhaustive truth tables')

local function project(z,ext)
  if not z then return false end
  local y={}
  for field,set in pairs(z) do
    y[field]={}
    for k in pairs(ext) do y[field][k]=set[k] end
  end
  return y
end
local counts,pass,fail={0,0,0},0,0
local function test(n,arcs,mask,offers,input,wide)
  local rows,on={h=G.M(),p=G.P('h')},{}
  local function strand(k,u,v,mark)
    rows[k]=G.S('h',mark and {{'s','p'}} or {})
    if u then table.insert(rows['f'..u].outputs,k) end
    if v then table.insert(rows['f'..v].inputs,k) end
  end
  for i=1,n do
    local f='f'..i
    rows[f]=G.F('h',{},{}); on[f]=true
    if wide or mask&(1<<(i-1))~=0 then strand('side'..i,i,nil,true) end
  end
  for i,pair in ipairs(arcs) do
    strand('w'..i,pair[1],pair[2],offers&(1<<(i-1))~=0)
  end
  strand('x',nil,1,input); strand('feed',nil,1,false); strand('y',n,nil,false)
  local ports={'x','feed','y','p'}
  local b=assert(N.publish(rows,on,ports))
  T.ok(b.nodes>=1 and b.nodes<=3)
  counts[b.nodes]=counts[b.nodes]+1
  local again=assert(N.publish(b.rows,{},ports,{b}))
  T.eq(again,b)
  if wide then print('parallel interior, expanded and retained junctions',n,b.nodes) end

  -- Compare the unclosed introduction counts as well as legality.
  local function signature(r,act,children)
    local plan=assert(I.plan(r,act,r,children))
    local facts=J.build(plan,r,act,children)
    local at=J.query(facts)
    return require('worlds.relation').multiplicity(Q.solve(at.term,at.inputs),'m')
  end
  T.eq(signature(rows,on,{}),signature(b.rows,{},{again}))
  for mode=1,6 do
    local before={known={h=true},old={}}
    if input and mode<=2 or mode==2 or mode==4 then before.known.p=true end
    local ext,back=D.copy(b.rows),{}
    local function exterior(x,r)
      ext[x]=r; rows[x]=r
      if r.kind=='F' then on[x]=true; back[x]=true end
    end
    if mode<=2 then before.old.x=2
    else exterior('turn',G.F('h',{'y'},mode==5 and {'x','feed'} or {'x'})) end
    if mode~=5 then before.old.feed=2 end
    if mode==6 then
      exterior('i',G.S('h')); before.old.i=2
      exterior('o',G.S('h',{{'s','p'}}))
      exterior('other',G.F('h',{'i'},{'o'}))
    end
    local direct=scalar(rows,before,on)
    local sealed=G.react(ext,before,back,nil,{children={again}})
    T.eq(project(direct,ext),sealed or false)
    if sealed then pass=pass+1 else fail=fail+1 end
    for x in pairs(ext) do if not b.rows[x] then rows[x]=nil; on[x]=nil end end
  end
end
local diamond={{1,2},{1,3},{2,4},{3,4}}
local cycle={{1,2},{1,3},{2,4},{3,4},{2,3},{3,2}}
local spine={{1,2},{2,3},{3,4}}
for _,arcs in ipairs{diamond,cycle,spine} do
  for mask=0,15 do for _,offers in ipairs{0,1,6,63} do
    for _,input in ipairs{false,true} do test(4,arcs,mask,offers,input) end
  end end
end
local fork={}
for i=2,1025 do
  fork[#fork+1]={1,i}; fork[#fork+1]={i,1026}
end
test(1026,fork,0,0,false,true)
for _,n in ipairs(counts) do T.ok(n>0) end
print('one, two, three junctions',table.unpack(counts))
print('admitted, excluded',pass,fail)
T.ok(pass>0 and fail>0)
-- Every junction must lie on an entrance to exit walk. An ungrounded
-- disconnected cycle survives the cut even when the spine is live.
local r={h=G.M(),x=G.S('h'),y=G.S('h'),z=G.S('h'),s=G.S('h'),
  a=G.F('h',{'x'},{'z'}),b=G.F('h',{'z'},{'y'}),c=G.F('h',{'s'},{'s'})}
local b=assert(N.publish(r,{a=true,b=true,c=true},{'x','y'}))
T.eq(b.nodes,3)
T.ok(not G.react(b.rows,{known={h=true},old={x=2}},{},nil,{children={b}}))
T.group('Heterogeneous cuts, returns, extra introducers and cycles')
-- Shared private obligations all impose the very same return. Independent
-- private marks must not become shared by duplicating the pooled demand.
local function private(n,shared)
  local rows={h=G.M(),x=G.S('h'),y=G.S('h'),z=G.S('h'),feed=G.S('h'),
    a=G.F('h',{'x','feed'},{'z'}),b=G.F('h',{'z'},{'y'})}
  for i=1,n do
    local k='k'..i
    rows[k]=G.P('h')
    for _,f in ipairs(i<=shared and {'a','b'} or {'a'}) do
      local s=f..i
      rows[s]=G.S('h',{{'s',k}})
      table.insert(rows[f].outputs,s)
    end
  end
  local active={a=true,b=true}
  local b=assert(N.publish(rows,active,{'x','feed','y'}))
  for _,back in ipairs{false,true} do
    local ext,act=D.copy(b.rows),{}
    local before={known={h=true},old={feed=2}}
    if back then
      ext.turn=G.F('h',{'y'},{'x'}); rows.turn=ext.turn
      active.turn=true; act.turn=true
    else before.old.x=2 end
    local direct=scalar(rows,before,active)
    T.eq(not not direct,back or shared==0)
    T.eq(project(direct,ext),G.react(ext,before,act,nil,{children={b}}) or false)
  end
  return b
end
T.eq(private(1024,0),private(0,0))
T.eq(private(1024,512),private(1,1))
T.group('Private demands and the single observable return obligation')
