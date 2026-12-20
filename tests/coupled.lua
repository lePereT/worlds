local scalar=require 'tests.scalar'
local W,T,D=require 'worlds',require 'tests.check',require 'worlds.data'
local J,A=require 'worlds.support',require('worlds.support').graph
local G,N=W.geometry,require('worlds.geometry').surface
local function build(n)
  local r,on,ports={r=G.M(),k=G.P('r')},{},{}
  for i=1,n do
    local x,y,f,s='x'..i,'y'..i,'f'..i,'side'..i
    r[x]=G.S('r'); r[y]=G.S('r'); r[s]=G.S('r',{{'s','k'}})
    r[f]=G.F('r',{x},{y,s}); on[f]=true
    ports[#ports+1]=x; ports[#ports+1]=y
  end
  local b=assert(N.publish(r,on,ports))
  T.eq(b.bound,1); T.eq(b.nodes,n)
  local count=T.count(b.facts.arc.rows)
  T.eq(count,2*n)
  print('coupled channels, arcs, key bytes',n,count,#D.key(b))
  return r,on,b
end

-- All set partitions, including hypotheses the paths themselves disallow.
-- Settle the hidden support but keep the remaining interface open.
local r,on,b=build(4)
local g={}
for i=1,4 do
  A.edge(g,'x'..i,'f'..i); A.edge(g,'f'..i,'y'..i); A.edge(g,'f'..i,'side'..i)
end
local labels={}
local function response(expanded)
  local graph=expanded and D.copy(g) or {}
  if not expanded then
    for arc in W.relation.rows(b.facts.arc) do A.edge(graph,arc.u,arc.v) end
  end
  local prefix=expanded and '' or ':'
  for i,x in ipairs(b.ports) do
    local y=b.ports[labels[i]]
    A.edge(graph,prefix..x,prefix..y); A.edge(graph,prefix..y,prefix..x)
  end
  local id=A.components(graph)
  local first={}
  for i,x in ipairs(b.ports) do
    local c=id[prefix..x]; first[c]=first[c] or i
    if first[c]~=labels[i] then return 'inconsistent' end
  end
  if expanded then
    for i=2,4 do if id['f'..i]~=id.f1 then return 'excluded' end end
  else
    local arcs={}
    for u,edges in pairs(graph) do for v in pairs(edges) do arcs[#arcs+1]={u=u,v=v} end end
    local at=J.query({need=b.facts.need,offer=b.facts.offer,
      arc=W.relation.new({u='string',v='string'},arcs)})
    local n=0
    for _,row in pairs(W.equation.solve(at.term,at.inputs).rows) do
      if row.m=='@1' then n=n+1 end
    end
    if n>1 then return 'excluded' end
    assert(n==1)
  end
  return 'open'
end
local counts={inconsistent=0,excluded=0,open=0}
local function visit(i)
  if i>#b.ports then
    local x=response(true)
    local y=response(false)
    T.eq(x,y)
    local key=x
    counts[key]=counts[key]+1
    return
  end
  for j=1,i do
    if j==i or labels[j]==j then labels[i]=j; visit(i+1) end
  end
end
visit(1)
T.eq(counts,{inconsistent=884,excluded=3255,open=1})
print('feedback inconsistent, excluded, open',counts.inconsistent,counts.excluded,counts.open)
T.group('All boundary partitions against the expanded law')

-- Every partial injective matching y -> x, with and without an
-- independent live ingress on each return. No caller chooses a partition.
local links,taken={},{}
local outcomes={0,0}
local function trial(ground)
  local flat,ext,act,out=D.copy(r),D.copy(b.rows),D.copy(on),{}
  local before={known={r=true},old={}}
  for i=1,4 do
    if not taken[i] then before.old['x'..i]=2 end
    if links[i] then
      local f,feed='back'..i,'feed'..i
      local inputs={'y'..i}
      if ground then
        ext[feed]=G.S('r'); flat[feed]=ext[feed]; before.old[feed]=2
        inputs[2]=feed
      end
      ext[f]=G.F('r',inputs,{'x'..links[i]}); flat[f]=ext[f]
      act[f]=true; out[f]=true
    end
  end
  local old=scalar(flat,before,act)
  local new=G.react(ext,before,out,nil,{children={b}})
  if old then
    for _,set in pairs(old) do for k in pairs(set) do if not ext[k] then set[k]=nil end end end
  end
  T.eq(old or false,new or false)
  local i=new and 1 or 2
  outcomes[i]=outcomes[i]+1
end
local function match(i)
  if i==5 then trial(false); trial(true); return end
  match(i+1)
  for j=1,4 do if not taken[j] then
    links[i]=j; taken[j]=true; match(i+1); links[i]=nil; taken[j]=nil
  end end
end
match(1)
T.eq(outcomes,{6,412})
T.group('Every partial return matching, with and without grounding')

local function ring(target,act,child,prefix)
  local at={r='r'}
  for _,x in ipairs(child.ports) do at[x]=prefix..x end
  local c=N.bind(child,at,{r=true})
  for k,v in pairs(c.rows) do target[k]=v end
  local feed=prefix..'feed'
  target[feed]=G.S('r')
  for i=1,child.nodes do
    local f=prefix..'back'..i
    target[f]=G.F('r',{prefix..'y'..i,i==1 and feed or nil},
      {prefix..'x'..(i%child.nodes+1)})
    act[f]=true
  end
  return c
end
for _,n in ipairs{4,16,64,128} do
  local _,_,child=build(n)
  local rows,active={},{}
  local one=ring(rows,active,child,'a')
  local two=ring(rows,active,child,'b')
  local before={known={r=true},old={afeed=2,bfeed=2}}
  local after=assert(G.react(rows,before,active,nil,{children={one,two}}))
  T.eq(after.known,{r=true})
  local together=assert(N.publish(rows,active,{'afeed','bfeed'},{one,two}))
  T.eq(together.bound,0)
  local answer=assert(G.react(together.rows,before,{},nil,{children={together}}))
  T.eq(answer.old,{afeed=3,bfeed=3})
end
T.group('Fresh interior per application and freshening at a later cut')
