local W,T,D=require 'worlds',require 'tests.check',require 'worlds.data'
local C,Q,R,G,N=W.cover,W.equation,W.relation,W.geometry,require('worlds.geometry').surface
local J,A=require 'worlds.support',require('worlds.support').graph
local direct=require 'tests.scalar'
local V=Q.var
local yes,no=R.new({},{{}}),R.new({},{})
local function truth(x) return x and yes or no end

-- Path and closed-set certificates as ordinary covers. A different edge
-- in the same graph may change the full partition but leave either valid.
local es={u='string',v='string'}
local function arc(u,v) return R.new(es,{{u=u,v=v}}) end
local function term(xs)
  local r={}
  for _,x in ipairs(xs) do r[#r+1]={v=x} end
  return R.new({v='string'},r)
end
local path=R.new(es,{{u='a',v='b'},{u='b',v='c'}})
local cut=term{'a','b','c'}
local inside=Q.cut({V('arcs'),Q.rename(cut,{v='u'})},{'u','v'})
local stay=Q.cut({inside,cut},{'u','v'})
local t=W.track({arcs=path},{
  {'path',C.all(yes,path,V('arcs'))},
  {'closed',C.all(yes,inside,stay,{}, {'u','v'})},
  {'both',Q.cut({V('closed'),V('path')},{})}})
local cycle=Q.solve(Q.union(path,arc('c','a')))
T.eq(t.revise{arcs=cycle}.checked,2)
T.eq(t.read('both'),yes)
local extra=Q.solve(Q.union(cycle,arc('c','d')))
T.eq(t.revise{arcs=extra}.checked,3)
T.eq(t.read('path'),yes); T.eq(t.read('closed'),no)
T.eq(t.revise{arcs=arc('c','a')}.checked,3)
T.eq(t.read('closed'),yes); T.eq(t.read('path'),no)
T.group('Retained path and closed-set guards on opposite edits')

-- For a fixed anchor derive introductions without observing any SCC
-- label. An offer into its class enters iff the source is unreachable.
local function anchor(vertices,a)
  local seed=term{a}
  local function reach(edge)
    local ext=Q.cut({Q.rename(V('x'),{v='u'}),edge},{'v'})
    return Q.mu('x',vertices,Q.union(seed,ext))
  end
  return {
    {'out',reach(V('arc'))},
    {'back',reach(Q.rename(V('arc'),{u='v',v='u'}))},
    {'class',Q.cut({V('out'),V('back')},{'v'})},
    {'demand',Q.cut({V('need'),V('class')},{'m'})},
    {'inClass',Q.cut({V('offer'),V('class')},{'u','v','m'})},
    {'internal',Q.cut({V('inClass'),Q.rename(V('out'),{v='u'})},{'u','v','m'})},
    {'enter',C.gap(V('inClass'),V('internal'),{'u','v','m'})},
    {'new',C.gap(V('demand'),V('enter'),{'m'})}}
end
local names={'a','b','c','d'}
local seed=817
local function nextBit() seed=seed*48271%2147483647; return seed%4==1 end
local function random()
  local g,d={},{}
  for _,x in ipairs(names) do
    g[x]={}; d[x]={['']=true}
    if nextBit() then d[x].k=true end
    for _,y in ipairs(names) do if nextBit() then
      g[x][y]={['']=true}
      if nextBit() then g[x][y].k=true; d[x].k=true end
    end end
  end
  return J.facts(g,d),g
end
local trackers={}
for j=1,96 do
  local facts,g=random()
  local ids=A.components(g)
  local at=J.query(facts)
  local actual=Q.solve(at.term,at.inputs)
  for _,a in ipairs(names) do
    if trackers[a] then trackers[a].revise(facts)
    else trackers[a]=W.track(facts,anchor(term(names),a)) end
    local marks={}
    for _,r in pairs(actual.rows) do if r.c==ids[a] then marks[#marks+1]={m=r.m} end end
    T.eq(trackers[a].read('new'),R.new({m='string'},marks))
  end
end
T.group('Anchored introductions against fresh sparse class pooling')

-- Physical multi-entry construction. No private clause is ever offered
-- on a connecting Strand. All x_i reach y, regardless of the clauses.
local function family(n,clauses)
  local rows={h=G.M(),k=G.P('h'),y=G.S('h'),last=G.F('h',{}, {'y'})}
  local on,ports={last=true},{'y'}
  local function wire(name,from,to,mark)
    rows[name]=G.S('h',mark and {{'s','k'}} or {})
    table.insert(rows[from].outputs,name)
    if to then table.insert(rows[to].inputs,name) end
  end
  wire('side','last',nil,true)
  for i=1,n do
    local a,x='a'..i,'x'..i
    rows[x]=G.S('h'); ports[#ports+1]=x
    rows[a]=G.F('h',{x},{}); on[a]=true
    wire('direct'..i,a,'last')
  end
  for j,s in ipairs(clauses) do
    local c='clause'..j
    rows[c]=G.F('h',{},{}); on[c]=true
    for i=1,n do if s&(1<<(i-1))~=0 then wire(c..'/'..i,'a'..i,c) end end
    wire(c..'side',c,nil,true); wire(c..'link',c,'last')
  end
  local b=assert(N.publish(rows,on,ports))
  local twice=assert(N.publish(b.rows,{},ports,{b}))
  return function(z,ground)
    local ext,flat,act,old=D.copy(twice.rows),D.copy(rows),D.copy(on),{}
    local ins,outs={'y'},{}
    if ground then
      ext.feed=G.S('h'); flat.feed=ext.feed; ins[2]='feed'; old.feed=2
    end
    for i=1,n do
      local x='x'..i
      if z&(1<<(i-1))~=0 then outs[#outs+1]=x else old[x]=2 end
    end
    ext.turn=G.F('h',ins,outs); flat.turn=ext.turn; act.turn=true
    local before={old=old,known={h=true}}
    local y=G.react(ext,before,{turn=true},nil,{children={twice}})
    local full=direct(flat,before,act)
    if full then for _,set in pairs(full) do
      for k in pairs(set) do if not ext[k] then set[k]=nil end end
    end end
    T.eq(y or false,full or false)
    return not not y
  end
end
-- The first obligation needs x1. The second needs x2 or x3. Their
-- combination with grounding excludes h=0,x2=x3=1 after hiding x1.
local physical=family(3,{1,6})
local demand=R.new({outer='integer',bit='integer'},{})
local cases,missing,public,allowed={}, {},{},{}
for j=0,7 do
  public[#public+1]={outer=j}
  local h=j>=4
  for bit=0,1 do
    local z=2*(j%4)+bit
    local ok=physical(z,h)
    T.eq(ok,bit==1 and z>1 and (z~=7 or h))
    cases[#cases+1]={outer=j,bit=bit}
    if not ok then missing[#missing+1]={outer=j,bit=bit} end
  end
  if j%4==0 or j==3 then allowed[#allowed+1]={outer=j} end
end
local sh={outer='integer'}
local refusal=C.all(R.new(sh,public),R.new(demand.types,cases),R.new(demand.types,missing))
T.eq(Q.solve(refusal),R.new(sh,allowed))
-- At z2=z3=true, deleting the first private obligation and adding an
-- ingress repair different completions. Derive the witnesses physically.
local hidden={bit='integer'}
local left,right=R.new(hidden,{{bit=0}}),R.new(hidden,{{bit=1}})
local empty=R.new(hidden,{})
local revised=W.track({private=left,ground=right},{
  {'possible',C.gap(Q.union(left,right),Q.union(V('private'),V('ground')),{'bit'})},
  {'refuse',Q.minus(yes,Q.cut({V('possible')},{}))}
})
local withoutFirst=family(3,{6})
local function compare(edit,model,ingress)
  revised.revise(edit)
  local rows={}
  for bit=0,1 do
    if model(6+bit,ingress) then rows[#rows+1]={bit=bit} end
  end
  T.eq(revised.read('possible'),R.new(hidden,rows))
  T.eq(revised.read('refuse'),truth(#rows==0))
end
compare({},physical,false)
compare({ground=empty},physical,true)
T.eq(revised.read('possible'),right)
compare({ground=right,private=empty},withoutFirst,false)
T.eq(revised.read('possible'),left)
T.group('Private support and grounding discover a new public exclusion')

-- 7 inputs, 1 output, 35 individually distinguishable obligations.
local sets={}
for s=1,127 do
  local width=0
  for i=0,6 do if s&(1<<i)~=0 then width=width+1 end end
  if width==3 then sets[#sets+1]=s end
end
T.eq(#sets,35)
local full=family(7,sets)
local hits=0
for z=0,127 do
  local expected=true
  for _,s in ipairs(sets) do if s&z==0 then expected=false end end
  T.eq(full(z,true),expected)
  if expected then hits=hits+1 end
end
for i,s in ipairs(sets) do
  local smaller=D.copy(sets); table.remove(smaller,i)
  local without=family(7,smaller)
  local probe=127~s
  T.ok(not full(probe,true)); T.ok(without(probe,true))
end
T.eq(hits,29)
print('eight ports, returns, admitted, individually distinguished',128,hits,#sets)
T.group('Eight ports with identical paths and independent return obligations')
