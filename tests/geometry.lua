local scalar=require 'tests.scalar'
local T,W=require 'tests.check',require 'worlds'
local G,R,L=W.geometry,W.relation,require 'tests.finite'
local M,S,P,F=G.M,G.S,G.P,G.F
local memo,stats=require('worlds.data').memo()
local function agreement(w,observe)
  local warm=require('worlds.geometry').observe(w,observe,{memo=memo})
  T.eq(warm,(require('worlds.geometry').observe(w,observe)))
  T.eq(warm,(require('worlds.geometry').observe(w,observe,{reference=true})))
  return warm
end
local w={rows={r=M(),i=S('r'),o=S('r'),f=F('r',{'i'},{'o'})},
  before={old={i=2},known={r=true}},active={f='fire'},
  factors={R.new({fire='boolean'},{{fire=false}})},read={o={'old','o'},i={'old','i'}}}
local expected=R.new({i='integer',o='integer'},{{i=2,o=0}})
T.eq(agreement(w,{'i','o'}),expected)
w.rows.a=M('r')
T.eq(agreement(w,{'i','o'}),expected)
w.factors[1]=R.new({fire='boolean'},{{fire=true},{fire=false}})
T.eq(T.count(agreement(w,{'i','o'}).rows),2)
local v={rows={r=M(),p=P('r')},before={},guard={p='private'},
  factors={R.new({private='boolean'},{{private=false}})},read={present={'declared','p'}}}
T.eq(agreement(v,{'present'}),R.new({present='boolean'},{{present=false}}))
v.factors={R.new({present='boolean'},{{present=true}})}
v.guard={}
T.eq(agreement(v,{}),R.new({},{{}}))
v.guard.p=false
T.eq(agreement(v,{}),R.new({},{}))
v.guard.p='missing'
T.rejects(function() require('worlds.geometry').observe(v,{}) end)
local a={rows={r=M(),a=M('r'),b=M('r'),p=P('b'),s=S('b',{{'s','p'}}),
  f=F('a',{'s'},{})},before={known={r=true,b=true},old={s=2}},active={f=true}}
T.eq(T.count(agreement(a,{}).rows),0)
a.rows.s.scope[1][1]='r'
T.eq(T.count(agreement(a,{}).rows),1)
T.eq(T.count(agreement(a,{}).rows),1)
T.ok(stats.hits>0)
local rows={r=M(),observer=P('r'),q=P('r')}
rows.observer.refs={'q'}; rows.q.refs={'observer'}
local result,ports=require('worlds.geometry').observe({rows=rows,before={},read={x={'declared','observer'}}},{'x'})
T.eq(ports,{r=true,observer=true,q=true})
T.eq(result,R.new({x='boolean'},{{x=true}}))
rows.a=M('b'); rows.b=M('a')
T.rejects(function() G.react(rows,{},{}) end)
T.rejects(function() G.react({r=M(),s=S('r',{{'s','r'}})},{},{}) end)
T.rejects(function() G.react({r=M()},{old={r=2}},{}) end)
local alias={r=M(),s=S('r'),t=S('r'),f=F('r',{'s','t'},{})}
local at={r='r',s='i',t='i',f='f'}
T.ok(not G.react(require('worlds.geometry').bind(alias,at),{old={i=2},known={r=true}},{f=true}))
alias.s.scope={{'r','r'}}
T.rejects(function() require('worlds.geometry').bind(alias,at) end)
T.group('Guard, edit, scope, validation and exact correspondence')

local function compare(r,b,active)
  local y,s=G.react(r,b,active,nil,{memo=memo})
  local z=scalar(r,b,active)
  T.eq(y or false,z or false)
  return y,s
end
-- A return path removes inheritance at the consumer. If the first Face
-- inherits k from outside the cycle, neither may introduce it again.
local function ring(n,back,ingress,share)
  local r,b,active={r=M(),k=P('r'),s0=S('r')},{known={r=true},old={}},{}
  if ingress then
    r.ing=S('r',share and {{'s','k'}} or {})
    if share then b.known.k=true end
    b.old.ing=2
  end
  for i=1,n do
    local input={'s'..(i-1)}
    if i==1 and ingress then input[#input+1]='ing' end
    r['s'..i]=S('r')
    r['side'..i]=S('r',{{'s','k'}})
    r['f'..i]=F('r',input,{'s'..i,'side'..i})
    active['f'..i]=true
  end
  if back then
    r.close=F('r',{'s'..n},{'s0'}); active.close=true
  else b.old.s0=2 end
  return compare(r,b,active)
end
for _,n in ipairs{1,2,3,9,37,256,1024} do
  T.eq(not not ring(n,false,true),n==1)
  local y=assert(ring(n,true,true))
  T.ok(y.introduced.k and y.old.side1==2 and y.old.s0==3)
  T.ok(not ring(n,true,false))
  T.ok(ring(n,true,true,true))
end
-- Crossed cycle split among nested membranes. All active markings.
local r={r=M(),a=M('r'),b=M('r'),c=M('a'),d=M('b'),p=P('c'),
  i=S('r'),u=S('r'),v=S('r'),w=S('r'),x=S('r'),
  s=S('c',{{'s','p'}}),t=S('a',{{'s','p'}}),
  f=F('c',{'i','x'},{'u','s'}),g=F('b',{'u'},{'v'}),
  h=F('a',{'v'},{'w','t'}),j=F('d',{'w'},{'x'})}
for mask=0,15 do
  local on={}
  for i,f in ipairs{'f','g','h','j'} do if mask & (1<<(i-1))~=0 then on[f]=true end end
  local y,s=compare(r,{old={i=2},known={r=true}},on)
  if mask==15 then T.ok(y and y.introduced.p and s.ports>0 and s.arcs>0) end
end
-- Known support on an internal wire alone cannot seed the whole cycle.
r.u.scope={{'s','p'}}
local all={f=true,g=true,h=true,j=true}
T.ok(not compare(r,{old={i=2},known={r=true,a=true,c=true,p=true}},all))
r.i.scope={{'s','p'}}
T.ok(compare(r,{old={i=2},known={r=true,a=true,c=true,p=true}},all))
T.group('Long chains, return paths, private support and feedback')

-- All independent configurations at 3 x 3, plus dense and sparse controls.
local function wide(n)
  local t,old={r=M(),a=M('r')},{}
  for i=1,n do
    t['i'..i]=S('a'); t['o'..i]=S('r'); old['i'..i]=2
    for j=1,n do t['f'..i..'_'..j]=F('a',{'i'..i},{'o'..j}) end
  end
  local function check(on)
    local used,expected={},true
    for f in pairs(on) do
      local u,v=t[f].inputs[1],t[f].outputs[1]
      if used[u] or used[v] then expected=false end
      used[u],used[v]=true,true
    end
    local y=compare(t,{old=old,known={r=true,a=true}},on)
    T.eq(not not y,expected)
  end
  local dense,diagonal={},{}
  for k,f in pairs(t) do if f.kind=='F' then dense[k]=true end end
  for i=1,n do diagonal['f'..i..'_'..i]=true end
  check(diagonal); check(dense)
  if n==3 then
    for mask=0,511 do
      local on={}
      for i=0,8 do if mask & (1<<i)~=0 then on['f'..(1+i//3)..'_'..(1+i%3)]=true end end
      check(on)
    end
  end
end
wide(3); wide(16); wide(32)
-- Enumerate every subset of eight independently spendable rights.
local rights,old,known={r=M(),root=P('r')},{},{r=true}
for i=1,8 do
  rights['p'..i]=P('r'); known['p'..i]=true
  rights['s'..i]=S('r',{{'r','root'},{'s','p'..i}}); old['s'..i]=2
  rights['f'..i]=F('r',{'s'..i},{})
end
local states={}
for mask=0,255 do
  local spent={}
  for i=1,8 do if mask & (1<<(i-1))~=0 then spent['f'..i]=true end end
  local y=assert(G.react(rights,{old=old,known=known},spent))
  local signature=''
  for i=1,8 do
    local f='f'..i
    local ok=G.react(rights,y,{[f]=true})
    T.eq(not not ok,not spent[f])
    signature=signature..(ok and '1' or '0')
  end
  states[signature]=true
end
T.eq(T.count(states),256)
T.group('Independent incidence guards and exact scarce subsets')

-- Preference is evaluated at one antecedent. Permuting the factors must
-- leave both signs unchanged. Losing the receiver enables fallback.
local channels={r=M(),a=M('r'),b=M('r'),send=S('r'),recv=S('r'),joint=S('r'),
  f=F('a',{'send'},{'joint'}),g=F('b',{'joint','recv'},{})}
local fire=R.new({a='boolean'},{{a=true}})
local accept=R.new({b='boolean'},{{b=true}})
local function prefer(receiver,order)
  local start={known={r=true},old={send=2,recv=receiver and 2 or 1}}
  local coalition=require('worlds.geometry').observe({rows=channels,before=start,active={f='a',g='b'},factors=order},{})
  local U={joint=true,rival=true}
  local fact=next(coalition.rows) and {joint=true} or {}
  local p,n=L.evidence(U,L.either(L.atom(fact),L.pre({rival={joint=true}},L.var('no'))),'no')
  T.eq(not not p.rival,not receiver); T.eq(not not n.rival,receiver)
  T.eq(start.old.send,2)
end
for _,has in ipairs{true,false} do prefer(has,{fire,accept}); prefer(has,{accept,fire}) end
T.group('Cross-branch rendezvous and preference')
local g={r=M(),i=S('r'),o=S('r'),f=F('r',{'i'},{'o'})}
local y=assert(G.react(g,{known={r=true},old={i=2}},{f=true}))
g.i.scope={{'r','r'}}
T.rejects(function() G.react(g,y,{}) end)
T.rejects(function() require('worlds.geometry').bind(g,{r='m',i='i',o='o',f='f'},{r=true}) end)
T.rejects(function() require('worlds.geometry').observe({rows=g,before={old={r=2}},factors={R.new({},{})}},{}) end)
-- Lift only actual responses into the continuing judgement. Without the
-- private constraint the false return edge would make a spurious loop.
local choices=R.new({from='string',to='string',fire='boolean'},
  {{from='x',to='y',fire=true},{from='y',to='x',fire=false}})
local spec={rows=g,before={old={i=2},known={r=true}},active={f='fire'},
  read={o={'old','o'}},factors={choices,R.new({o='integer'},{{o=2}})}}
local visible=require('worlds.geometry').observe(spec,{'from','to'})
local edges={}
for row in R.rows(visible) do
  edges[row.from]=edges[row.from] or {}
  edges[row.from][row.to]=true
end
T.eq(edges,{x={y=true}})
T.eq(L.solve({x=true,y=true},L.nu('service',L.pre(edges,L.var('service')))),{})
T.group('Rigid history and joint native transitions')
-- Check the path decomposition independently of occupancy and demand.
-- Give each directed arc a fresh Strand, then compare every pair of
-- vertices with dense transitive closure, including isolated Faces.
local classes=require 'tests.paths'
local seed=793
local function random(n)
  seed=(seed*48271)%2147483647
  return 1+seed%n
end
for trial=1,128 do
  local t={m1=M(),m2=M()}
  for i=3,9 do t['m'..i]=M('m'..random(i-1)) end
  local vertices,reach,on={},{},{}
  local function node(x)
    vertices[#vertices+1]=x
    reach[x]={[x]=true}
  end
  for i=1,8 do
    local f='f'..i
    node(f); on[f]=true; t[f]=F('m'..random(9),{},{})
  end
  for i=1,random(25) do
    local x,y,s='f'..random(8),'f'..random(8),'s'..i
    node(s); t[s]=S('m'..random(9))
    table.insert(t[x].outputs,s); table.insert(t[y].inputs,s)
    reach[x][s]=true; reach[s][y]=true
  end
  for _,k in ipairs(vertices) do
    for _,i in ipairs(vertices) do
      if reach[i][k] then for j in pairs(reach[k]) do reach[i][j]=true end end
    end
  end
  local ids=classes(t,on,false,memo)
  for _,i in ipairs(vertices) do
    assert(ids[i])
    for _,j in ipairs(vertices) do
      assert((ids[i]==ids[j])==(not not (reach[i][j] and reach[j][i])),'class mismatch')
    end
  end
  T.eq(T.count(ids),#vertices)
end
T.group('Nested port equivalence against dense reachability')
