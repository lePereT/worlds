local scalar=require 'tests.scalar'
local W,D,T=require 'worlds',require 'worlds.data',require 'tests.check'
local G,N,R,Q,J=W.geometry,require('worlds.geometry').surface,W.relation,W.equation,require 'worlds.support'
local I=require('worlds.support').incidence
local C=require 'clients.relay.canonical'
local function project(y,rows)
  if not y then return false end
  local out={}
  for name,set in pairs(y) do
    local col={}
    for k in pairs(rows) do col[k]=set[k] end
    out[name]=col
  end
  return out
end

-- Closure is determined by the exterior. Return all, some or no outputs.
local function encounter(r,on,b,n,returns,ground,expected,reference)
  local outside,faces=D.copy(b.rows),{}
  local before={old={},known={r=true}}
  local flat,active={},{}
  for k,v in pairs(r) do flat[k]=v end
  for f in pairs(on) do active[f]=true end
  for i=1,n do
    if i<=returns then
      local f='back'..i
      local ins={'y'..i}
      if i==1 and ground then
        outside.feed=G.S('r'); flat.feed=outside.feed; before.old.feed=2
        ins[2]='feed'
      end
      outside[f]=G.F('r',ins,{'x'..i}); flat[f]=outside[f]
      faces[f]=true; active[f]=true
    else before.old['x'..i]=2 end
  end
  local a=scalar(flat,before,active)
  local z=G.react(outside,before,faces,nil,{children={b}})
  T.eq(not not a,expected)
  T.eq(z or false,project(a,outside))
  if reference then
    local dense=G.react(outside,before,faces,nil,{children={b},reference=true})
    T.eq(z or false,dense or false)
    local p=assert(I.plan(outside,faces,outside,{b}))
    local facts=J.build(p,outside,faces,{b})
    local s=J.law(facts,before.known,true)
    local result=Q.solve(s.term,s.inputs)
    T.eq(result,R.new({},expected and {{}} or {}))
    local fast=J.law(facts,before.known,false)
    T.eq(result,Q.solve(fast.term,fast.inputs))
  end
end

local function sizes(kind,n,b)
  local arcs=T.count(b.facts.arc.rows)
  local facts=arcs+T.count(b.facts.need.rows)+T.count(b.facts.offer.rows)
  local key=D.key(b)
  assert(not key:find('internal',1,true) and not key:find('secret',1,true))
  local wire=C.encode(b)
  local received=C.decode(wire)
  T.eq(D.key(received),key)
  T.eq(C.encode(received),wire)
  print('measure',kind,n,2*n,b.nodes,arcs,facts,#key,#wire)
  return arcs,facts
end
local function star(n)
  local r,ports,ins,outs={r=G.M()},{},{},{}
  for i=1,n do
    local x,y='x'..i,'y'..i
    r[x]=G.S('r'); r[y]=G.S('r')
    ins[i]=x; outs[i]=y
    ports[#ports+1]=x; ports[#ports+1]=y
  end
  r.secret=G.F('r',ins,outs)
  local on={secret=true}
  local b=assert(N.publish(r,on,ports,nil,4*n+2))
  local arcs,facts=sizes('star',n,b)
  T.eq(arcs,2*n); T.eq(facts,4*n+2); T.eq(b.nodes,1)
  local _,err=N.publish(r,on,ports,nil,facts-1)
  T.eq(err,'incomplete')
  T.eq(b,assert(N.publish(b.rows,{},ports,{b})))
  for _,v in ipairs{{0,false,true},{n-1,false,true},{n,false,false},{n,true,true}} do
    encounter(r,on,b,n,v[1],v[2],v[3],n<=8)
  end
end
print('measure kind width ports nodes arcs facts structural_key_bytes wire_bytes')
for _,n in ipairs{4,8,16,64,128,512,1024} do star(n) end
T.group('One Face with full fan-in, fan-out, returns and grounded feedback')

-- Each pair of successive layers is connected by straight and XOR edges,
-- or by every distinct edge in the dense case. Every active site demands
-- the same private mark. Only a single final class may introduce it.
local function layers(n,dense)
  local d=dense and 1 or math.floor(math.log(n,2)+0.5)
  local r,on,ports={r=G.M(),secret=G.P('r')},{},{}
  local parts={}
  local function face(k,i) return ('internal%03d.%04d'):format(k,i) end
  local function wire(s,source,target)
    r[s]=G.S('r')
    if source then table.insert(r[source].outputs,s) end
    if target then table.insert(r[target].inputs,s) end
  end
  for k=0,d do
    for i=1,n do
      local f=face(k,i)
      local side=f..'side'
      r[side]=G.S('r',{{'s','secret'}})
      r[f]=G.F('r',{},{side}); on[f]=true
    end
  end
  for i=1,n do
    local x,y='x'..i,'y'..i
    ports[#ports+1]=x; ports[#ports+1]=y
    wire(x,nil,face(0,i)); wire(y,face(d,i),nil)
  end
  for k=1,d do for i=1,n do
    local function edge(j)
      wire(face(k,i)..'e'..j,face(k-1,i),face(k,j))
    end
    if dense then for j=1,n do edge(j) end
    else edge(i); edge(((i-1)~(1<<(k-1)))+1) end
  end end
  local b=assert(N.publish(r,on,ports))
  local arcs=sizes(dense and 'dense' or 'butterfly',n,b)
  T.eq(arcs,2*n+(dense and n*n or 2*n*d))
  T.eq(b.bound,1); T.eq(b.nodes,n*(d+1))
  -- Independent cuts. No layer can hide the common mark on its own.
  for k=0,d do
    local rows,act,expose={r=r.r,secret=r.secret},{},{'secret'}
    for i=1,n do
      local f=face(k,i)
      rows[f]=r[f]; act[f]=true
      for _,bag in ipairs{r[f].inputs,r[f].outputs} do
        for _,s in ipairs(bag) do
          rows[s]=r[s]
          if s~=f..'side' then expose[#expose+1]=s end
        end
      end
    end
    local part=assert(N.publish(rows,act,expose))
    local at={}
    for name in pairs(part.rows) do at[name]=name end
    parts[#parts+1]=W.bind(part,at)
  end
  local c=assert(W.publish(W.form(parts),ports))
  T.eq(c,b)
  for _,v in ipairs{{0,false,false},{n-1,true,false},{n,false,false},{n,true,true}} do
    encounter(r,on,c,n,v[1],v[2],v[3],n<=4)
  end
end
for _,n in ipairs{4,16,64,128} do layers(n,false) end
for _,n in ipairs{4,16,32,64} do layers(n,true) end
T.group('Wide connected interiors, private dependencies and independent layer cuts')
-- Arbitrary internal arcs include cycles, parallel Strands carrying
-- different marks, self-loops and disconnected private components.
local seed=2901
local function random(n) seed=(48271*seed)%2147483647; return 1+seed%n end
local hits,misses=0,0
for trial=1,96 do
  local n=random(5)
  local r,on,names={r=G.M(),p=G.P('r'),h=G.M('r'),k=G.P('h')},{},{'p'}
  for i=1,n do
    r['f'..i]=G.F(random(4)==1 and 'h' or 'r',{},{})
    on['f'..i]=true
  end
  local function wire(s,source,target,mark)
    r[s]=G.S('r',mark and {{'s',mark}} or {})
    if source then table.insert(r['f'..source].outputs,s) end
    if target then table.insert(r['f'..target].inputs,s) end
  end
  for j=1,random(10) do wire('w'..j,random(n),random(n),({'p','k'})[random(4)]) end
  for i=1,2 do
    wire('x'..i,nil,random(n))
    wire('y'..i,random(n),nil,random(3)==1 and 'p' or nil)
    names[#names+1]='x'..i; names[#names+1]='y'..i
  end
  local b=assert(N.publish(r,on,names))
  local copy=assert(N.publish(b.rows,{},names,{b}))
  for mask=0,3 do
    local ext,back=D.copy(b.rows),{}
    local before={known={r=true},old={}}
    for i=1,2 do
      local name='ret'..i
      if mask&(1<<(i-1))~=0 then
        ext[name]=G.F('r',{'y'..i},{'x'..i})
        back[name]=true
      else before.old['x'..i]=2 end
      r[name]=ext[name]; on[name]=back[name]
    end
    local flat=scalar(r,before,on)
    local option={children={copy}}
    local fast=G.react(ext,before,back,nil,option)
    T.eq(project(flat,ext),fast or false)
    if fast then hits=hits+1 else misses=misses+1 end
    if trial<=24 then
      option.reference=true
      T.eq(Q.solve(G.condition(ext,before,back,nil,option)),R.new({},flat and {{}} or {}))
      T.eq(G.react(ext,before,back,nil,option) or false,fast or false)
    end
  end
end
assert(hits>0 and misses>0)
print('arbitrary directed outcomes',hits,misses)
T.group('Cycles, parallel offers, hidden scopes and republication')

-- At least ten separate hidden marks exercise the two binder namespaces
-- and the numeric order of positions when hiding twice.
local r,on,names={['']=G.M()},{},{}
for i=1,12 do
  local p='@'..i; r[p]=G.P('')
  for j=1,2 do
    local f=':'..i..'/'..j
    local s,x,y=f..'s',f..'x',f..'y'
    r[s]=G.S('',{{'s',p}}); r[x]=G.S(''); r[y]=G.S('')
    r[f]=G.F('',{x},{y,s}); on[f]=true
    names[#names+1]=x; names[#names+1]=y
  end
end
local b=assert(N.publish(r,on,names))
T.eq(b.bound,12)
T.eq(b,assert(N.publish(b.rows,{},names,{b})))
T.group('Multiple binders, empty and prefixed public names')
