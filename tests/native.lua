local scalar=require 'tests.scalar'
local W,D,T=require 'worlds',require 'worlds.data',require 'tests.check'
local G,N=W.geometry,require('worlds.geometry').surface
local M,P,S,F=G.M,G.P,G.S,G.F
local function restricted(y,public)
  if not y then return false end
  local z={}
  for _,name in ipairs{'old','part','introduced','known','binding','declared'} do
    local col={}
    for x in pairs(public) do col[x]=y[name][x] end
    z[name]=col
  end
  return z
end
local function chain(n)
  local rows={r=M(),k=P('r'),i=S('r'),o=S('r'),feed=S('r')}
  local active,prev={},'i'
  for j=1,n do
    local out=j==n and 'o' or 'internal'..j
    local ins={prev}
    if j==1 then ins[2]='feed' end
    rows[out]=S('r')
    rows['private'..j]=S('r',{{'s','k'}})
    rows['f'..j]=F('r',ins,{out,'private'..j})
    active['f'..j]=true; prev=out
  end
  return rows,active
end
local baseline
for _,n in ipairs{1,2,3,65,257,1024,4096} do
  local r,act=chain(n)
  local b=assert(N.publish(r,act,{'i','o','feed'}))
  local key=D.key(b)
  assert(not key:find('private') and not key:find('internal') and not b.rows.k)
  if n==2 then baseline=key end
  if n>2 then T.eq(key,baseline) end
  local again=assert(N.publish(b.rows,{},b.ports,{b}))
  T.eq(again,b)
  for _,back in ipairs{true,false} do
    local exterior=D.copy(b.rows)
    local before={known={r=true},old={feed=2}}
    local a={}
    if back then
      exterior.ret=F('r',{'o'},{'i'})
      a.ret=true; r.ret=exterior.ret; act.ret=true
    else
      before.old.i=2; r.ret=nil; act.ret=nil
    end
    local flat=scalar(r,before,act)
    local y=G.react(exterior,before,a,nil,{children={again}})
    T.eq(not not y,back or n==1)
    T.eq(restricted(flat,exterior),y or false)
  end
  print('chain',n,'bytes',#key)
end
T.group('Native publication, republishing and return paths')

-- The same exterior readings must survive a second cut. A hidden new
-- intermediate Strand is produced in one child and consumed in the next.
local function half(input,output)
  local rows={r=M(),[input]=S('r'),[output]=S('r'),f=F('r',{input},{output})}
  return assert(N.publish(rows,{f=true},{input,output}))
end
local b=assert(N.publish({r=M(),x=S('r'),y=S('r'),z=S('r')},{},{'x','z'},
  {half('x','y'),half('y','z')}))
T.eq(b,half('x','z'))
local mapped=N.bind(b,{r='h',x='z',z='a'})
local y=assert(G.react(mapped.rows,{known={h=true},old={z=2}},{},nil,{children={mapped}}))
T.eq(y.old,{z=3,a=2})
T.rejects(function() N.bind(b,{r='h',x='z',z='z'}) end)
T.rejects(function() N.bind(b,{r='h',x='x',z='z'},{r=true}) end)
local c=D.copy(b.rows)
c.x.scope={{'r','r'}}
T.rejects(function() G.react(c,{},{},nil,{children={b}}) end)
local missing,why=N.publish(b.rows,{},b.ports,{b},1)
T.eq(missing,nil); T.eq(why,'incomplete')
T.ok(not G.react(b.rows,{known={r=true},old={x=2}},{},nil,{children={b,b}}))
T.group('Exact correspondence, double consumption and bounded establishment')

-- Two separately sealed interiors demand the same public support.
-- An exterior that joins them into one final class changes the answer.
local function segment(x,y,feed)
  local r={r=M(),p=P('r'),i=S('r'),o=S('r'),side=S('r',{{'s','p'}})}
  local ins,ports={'i'},{'i','o','p'}
  local at={i=x,o=y,p='p',r='r'}
  if feed then ins[2]='feed'; r.feed=S('r'); ports[4]='feed'; at.feed='feed' end
  r.f=F('r',ins,{'o','side'})
  return N.bind(assert(N.publish(r,{f=true},ports)),at)
end
local children={segment('x','y',true),segment('y','z')}
local r={r=M(),p=P('r'),x=S('r'),y=S('r'),z=S('r'),feed=S('r'),ret=F('r',{'z'},{'x'})}
T.ok(not G.react(r,{known={r=true},old={x=2,feed=2}},{},nil,{children=children}))
T.ok(G.react(r,{known={r=true},old={feed=2}},{ret=true},nil,{children=children}))
T.ok(not G.react(r,{known={r=true,p=true},old={feed=2}},{ret=true},nil,{children=children}))
T.group('Pooling demands from independent publications')

-- Bare child, arbitrary two exterior links, full projected comparison.
local seed=1337
local function rand(n) seed=seed*48271%2147483647; return 1+seed%n end
local hits,misses=0,0
for trial=1,192 do
  local r={r=M(),a=M('r'),p=P('r'),k=P('a')}
  local on,names={},{'r','p'}
  for j=1,4 do
    r['s'..j]=S('r',rand(2)==1 and {{'s','p'}} or {})
    names[#names+1]='s'..j
  end
  local previous
  for j=1,3 do
    local inputs,outputs={},{}
    if previous then inputs[1]=previous end
    if j<3 then previous='inner'..j; r[previous]=S('r'); outputs[1]=previous end
    local side='side'..j
    r[side]=S('r',{{'s',rand(2)==1 and 'p' or 'k'}})
    outputs[#outputs+1]=side
    r['f'..j]=F(rand(3)==1 and 'a' or 'r',inputs,outputs)
    on['f'..j]=true
  end
  for j=1,4 do
    local f=r['f'..rand(3)]
    local bag=j<3 and f.inputs or f.outputs
    bag[#bag+1]='s'..j
  end
  local child=assert(N.publish(r,on,names))
  local ext=D.copy(child.rows)
  for j=1,2 do
    local f='return'..j; ext[f]=F('r',{'s'..(j+2)},{'s'..j});r[f]=ext[f]
  end
  for mask=0,3 do
    local outside,old={},{}
    for j=1,2 do
      if mask&(1<<(j-1))~=0 then outside['return'..j]=true
      else old['s'..j]=2 end
      on['return'..j]=outside['return'..j]
    end
    local before={old=old,known={r=true,p=true}}
    local flat=scalar(r,before,on)
    local result=G.react(ext,before,outside,nil,{children={child}})
    T.eq(restricted(flat,ext),result or false)
    if result then hits=hits+1 else misses=misses+1 end
  end
end
assert(hits>0 and misses>0)
print('generated outcomes',hits,misses)
T.group('Projected native results over 192 interiors and four exteriors')
-- A common public home does not require all channels in one table.
-- Hiding one shared support does require joint settlement.
local function channels(n,shared)
  local r,active,names,old={r=M()},{},{},{}
  if shared then r.k=P('r') end
  for i=1,n do
    local x,y,f,e='x'..i,'y'..i,'f'..i,'e'..i
    names[#names+1]=x; names[#names+1]=y
    r[x]=S('r'); r[y]=S('r'); old[x]=2
    r[e]=S('r',shared and {{'s','k'}} or {})
    r[f]=F('r',{x},{y,e}); active[f]=true
  end
  return r,active,names,{known={r=true},old=old}
end
for _,n in ipairs{16,64,128} do
  local r,act,names,before=channels(n,false)
  local b=assert(N.publish(r,act,names))
  T.eq(b.nodes,n)
  local cases=T.count(b.facts.arc.rows)
  T.eq(cases,2*n)
  local twice=assert(N.publish(b.rows,{},names,{b}))
  T.eq(twice,b)
  local a=assert(scalar(r,before,act))
  T.eq(restricted(a,b.rows),assert(G.react(b.rows,before,{},nil,{children={twice}})))
  print('independent channels, arcs, key bytes',n,cases,#D.key(b))
end
local all,on,names,before=channels(2,true)
local fresh=assert(N.publish(all,on,names))
T.eq(fresh.nodes,2); T.eq(fresh.bound,1)
local withK=D.copy(names); withK[#withK+1]='k'
local exposed=assert(N.publish(all,on,withK))
T.eq(exposed.nodes,2)
local hidden=assert(N.publish(exposed.rows,{},names,{exposed}))
T.eq(fresh,hidden)
T.ok(not G.react(hidden.rows,before,{},nil,{children={hidden}}))
-- Independent presentations become one final class through two outside
-- links. An extra old input grounds the class.
all.g=S('r'); all.f1.inputs[2]='g'; names[#names+1]='g'; withK[#withK+1]='g'
local partial=assert(N.publish(all,on,withK))
local joint=assert(N.publish(partial.rows,{},names,{partial}))
local ext=D.copy(joint.rows)
local outside={a=true,b=true}
ext.a=F('r',{'y1'},{'x2'}); ext.b=F('r',{'y2'},{'x1'})
all.a=ext.a; all.b=ext.b; on.a=true; on.b=true
before.old={g=2}
T.eq(restricted(assert(scalar(all,before,on)),ext),
  assert(G.react(ext,before,outside,nil,{children={joint}})))
local r4,a4,n4=channels(4,true)
local four=assert(N.publish(r4,a4,n4))
T.eq(four.nodes,4); T.eq(four.bound,1)
T.eq(four,assert(N.publish(four.rows,{},n4,{four})))
local coupled={r=M(),f=F('r',{},{})}
for i,s in ipairs(n4) do
  coupled[s]=S('r')
  local bag=i%2==1 and coupled.f.inputs or coupled.f.outputs
  bag[#bag+1]=s
end
local complete=assert(N.publish(coupled,{f=true},n4))
T.eq(complete.nodes,1); T.eq(T.count(complete.facts.arc.rows),8)
local failed,reason=N.publish(coupled,{f=true},n4,nil,17)
T.eq(failed,nil); T.eq(reason,'incomplete')
T.group('Factored width, hidden sharing and honest budget exhaustion')
-- The private guard must drive both publication choice and declarations.
local R=W.relation
local a,b=half('input','x'),half('input','y')
local pick=R.new({left='boolean',right='boolean',width='integer'},{
  {left=true,right=false,width=1},{left=false,right=true,width=2}})
local world={rows={r=M(),input=S('r'),x=S('r'),y=S('r')},
  before={known={r=true},old={input=2}},factors={pick},
  guard={x='left',y='right'},children={{surface=a,guard='left'},{surface=b,guard='right'}},
  read={x={'old','x'},y={'old','y'}}}
local observe={'width','x','y'}
local expected=R.new({width='integer',x='integer',y='integer'},{
  {width=1,x=2,y=0},{width=2,x=0,y=2}})
local cache=require('worlds.data').memo()
local function check()
  local ans=require('worlds.geometry').observe(world,observe,{memo=cache})
  T.eq(ans,(require('worlds.geometry').observe(world,observe)))
  return ans
end
T.eq(check(),expected)
world.factors[2]=R.new({width='integer'},{{width=2}})
T.eq(T.count(check().rows),1)
world.children[2].guard=false
T.eq(check(),R.new(expected.types,{{width=2,x=0,y=0}}))
world.children[2].guard='right'; world.guard.y=false
T.eq(check(),R.new(expected.types,{}))
world.children[1].guard='other'
T.rejects(function() require('worlds.geometry').observe(world,observe) end)
T.group('One shape witness for native choice, declaration and receiver')
