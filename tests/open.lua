local W,T=require 'worlds',require 'tests.check'
local G,Q,R=W.geometry,W.equation,W.relation
local root=W.receiver{before={known={m=true},old={a=2,b=2}}}
local yes,no=R.new({},{{}}),R.new({},{})
local function answer(subject,ctx,q)
  local req=subject:at(ctx,q)
  local proof,why,bad=W.establish(req)
  if not proof then return nil,why,bad end
  return W.continue(req.ref,proof)
end
local function reject(why,...)
  local value,reason=...
  T.ok(value==nil and reason==why,tostring(reason))
end
local take=W.form{{active={f=true}},{rows={f=G.F('m',{'item'},{})}}}
local item={rows={m=G.M(),a=G.S('m'),b=G.S('m'),item=G.S('m')}}
local give={rows={g=G.F('m',{'a'},{'item'})},active={g=true}}
local use=W.form{take,item}
reject('open',answer(take,root))
reject('open',W.publish(take,{}))
reject('refuted',answer(use,root,{kind='exists'}))
local filled=W.form{use,give}
T.ok(answer(filled,root,{kind='exists'}))
local again=W.bind(take,{f='h'})
local duplicate=W.form{filled,again}
reject('refuted',answer(duplicate,root,{kind='exists'}))
T.ok(answer(W.form{filled,take},root,{kind='exists'}))
T.rejects(function() W.bind(take,{f='g'},{g=true}) end)
T.rejects(function() W.bind(take,{unused='z'}) end)
T.rejects(function() answer(W.form{take,{rows={item=G.P('m'),m=G.M()}}},root) end)
local noParts=W.form{}
local domain={empty=noParts,producer=give}
T.ok(answer(duplicate,root,{kind='impossible',exteriors=domain}))
reject('refuted',answer(use,root,{kind='impossible',exteriors=domain}))
T.ok(answer(use,root,{kind='impossible',exteriors={nothing=noParts}}))
T.rejects(function() answer(use,root,{kind='impossible'}) end)
T.rejects(function() answer(use,root,{kind='impossible',exteriors={}}) end)
T.eq(answer(use,root,{exteriors=domain}),R.new({exterior='string'},{{exterior='producer'}}))
T.group('Forward references, closing, placement and scoped impossibility')

-- Exhaust all nine prefix counts (0,1,2 of each) against four exterior
-- counts. Each possible producer has its own live seed for grounding.
local r=W.receiver{before={known={m=true},old={a=2,b=2,c=2}}}
local setup={rows={m=G.M(),item=G.S('m'),a=G.S('m'),b=G.S('m'),c=G.S('m')}}
local function arm(name,input,output)
  return {rows={[name]=G.F('m',input,output)},active={[name]=true}}
end
local p={arm('p',{'a'},{'item'}),arm('q',{'b'},{'item'}),arm('u',{'c'},{'item'})}
local c={arm('f',{'item'},{}),arm('g',{'item'},{}),arm('v',{'item'},{})}
local choices={['00']=noParts,['10']=p[3],['01']=c[3],['11']=W.form{p[3],c[3]}}
local classes={}
for i=0,2 do for j=0,2 do
  local a={setup}
  for x=1,i do a[#a+1]=p[x] end
  for x=1,j do a[#a+1]=c[x] end
  local s=W.form(a)
  local result=answer(s,r,{exteriors=choices})
  local seen={}
  for row in R.rows(result) do seen[row.exterior]=true end
  local code=0
  for u=0,1 do for v=0,1 do
    local n,m=i+u,j+v
    T.eq(not not seen[u..v],n<=1 and m<=n)
    if seen[u..v] then code=code|(1<<(2*u+v)) end
  end end
  classes[code]=true
end end
T.eq(T.count(classes),5)
T.group('Exactly five distinguishable residuals for a new Strand')

-- Every future subset of named activations on a fixed five-piece ring.
local rows={m=G.M(),seed=G.S('m')}
for i=1,5 do
  rows['x'..i]=G.S('m')
  local ins={'x'..((i-2)%5+1)}
  if i==1 then ins[2]='seed' end
  rows['f'..i]=G.F('m',ins,{'x'..i})
end
local ctx=W.receiver{before={known={m=true},old={seed=2}}}
local all={}
for mask=0,31 do
  local on={}
  for i=1,5 do if mask&(1<<(i-1))~=0 then on['f'..i]=true end end
  all[tostring(mask)]={active=on}
end
local signatures={}
for name,a in pairs(all) do
  local prefix=W.form{{rows=rows,read={seed={'old','seed'}}},a,
    R.new({seed='integer'},{{seed=3}})}
  local got=answer(prefix,ctx,{exteriors=all,observe={}})
  local signature=0
  for row in R.rows(got) do signature=signature|(1<<tonumber(row.exterior)) end
  for j=0,31 do T.eq(signature&(1<<j)~=0,(tonumber(name)|j)==31) end
  signatures[signature]=true
end
T.eq(T.count(signatures),32)
T.group('Every pair of named five-piece ring fragments')

local owner,revise=W.receiver('lab',{a=yes,b=yes,unknown={domain=yes}})
local a=W.form{Q.var('a')}:at(owner,{kind='exists'})
local b=W.form{Q.var('b')}:at(owner,{kind='exists'})
local pa,pb=assert(W.establish(a)),assert(W.establish(b))
reject('binding',W.continue(a.ref,pb))
reject('binding',W.continue(b.ref,pa))
revise{b=no}
T.ok(W.continue(a.ref,pa))
reject('stale',W.continue(b.ref,pb))
local gap=W.form{Q.var('unknown')}
reject('unresolved',answer(gap,owner,{kind='impossible',exteriors={only=noParts}}))
reject('unresolved',answer(gap,owner,{kind='exists'}))
local weak=setmetatable({},{__mode='v'})
local function detached()
  local term=W.form{Q.var('a')}
  local request=term:at(owner)
  weak[1],weak[2]=term,request
  return request.ref,assert(W.establish(request))
end
local ref,proof=detached()
collectgarbage();collectgarbage()
T.ok(not weak[1] and not weak[2])
T.eq(W.continue(ref,proof),yes)
revise{a=no}
reject('stale',W.continue(ref,proof))
T.group('Proof substitution, unresolved evidence, erasure and revision')

local function bit(b) return R.new({x='boolean'},{{x=b}}) end
local both=Q.union(bit(true),bit(false))
local left,right={offers={catalogue=bit(false)}},{offers={catalogue=bit(true)}}
local question={term=Q.var('catalogue'),kind='equal',target=Q.solve(both)}
reject('refuted',answer(W.form{left},owner,question))
T.eq(answer(W.form{right,left},owner,question),question.target)
T.eq(answer(W.form{left,right,bit(true)},owner,{term=question.term}),bit(true))
T.eq(answer(W.form{bit(false),bit(true)},owner),R.new({x='boolean'},{}))
local x=bit(true)
local mixed=W.form{filled,x}
local published=assert(W.publish(mixed,{'a','b'},{observe={'x'}}))
T.eq(answer(published,root),x)
T.eq(answer(W.form{published,bit(false)},root),R.new({x='boolean'},{}))
reject('unsupported',W.publish(mixed,{'a','b'}))
reject('unsupported',W.publish(W.form{left},{}))
local dead=assert(W.publish(W.form{filled,no},{'a','b'},{observe={}}))
T.eq(answer(dead,root),no)
local copy=W.form{x}
x.rows={}
T.eq(answer(copy,owner),bit(true))
T.rejects(function() copy.rows={} end)
T.rejects(function() W.form{{valid=function() return true end}} end)
local cycle={}; cycle.c=cycle
T.rejects(function() W.form{cycle} end)
T.group('Complementary offers, correlated constraints and publication')

local long=W.form{}
for i=1,10000 do long=W.form{long,noParts} end
T.eq(answer(long,owner),yes)
T.group('Ten thousand open extensions without recursive traversal')

-- Changing a declaration which no factor consulted must not stale a proof.
local lab,patch=W.receiver('offers',{x=yes,y=yes})
local offer=W.form{{offers={one=Q.var('x'),two=Q.var('y')}}}
local req=offer:at(lab,{term=Q.var('one'),kind='exists'})
local token=assert(W.establish(req))
patch{y=no}
T.ok(W.continue(req.ref,token))
patch{x=no}
reject('stale',W.continue(req.ref,token))
reject('refuted',W.establish(req))
reject('open',answer(W.form{Q.var('later')},lab))
reject('open',answer(take,root,{kind='impossible',exteriors={empty=noParts}}))
local conflicting=W.receiver('facts',{v={domain=yes,evidence={a={yes=yes},b={no=yes}}}})
reject('conflict',answer(W.form{Q.var('v')},conflicting,{kind='exists'}))
T.rejects(function() W.form{{offers={x=true}}}:at(lab,{kind='other'}) end)
T.group('Offer dependency, partial absence and conflict')

-- Each exterior can choose a different witness. Requiring one policy
-- shared before disclosure is a strictly stronger undertaking.
local states={l=bit(false),r=bit(true)}
local scope=W.form{Q.solve(both)}
local good=answer(scope,owner,{exteriors=states,observe={'x'}})
T.eq(T.count(good.rows),2)
T.ok(answer(scope,owner,{kind='exists',exteriors=states}))
local need=R.new({exterior='string'},{{exterior='l'},{exterior='r'}})
local fixed=Q.solve(W.cover.all(Q.solve(both),R.cut({need,Q.solve(both)},{'exterior','x'}),good))
T.ok(R.empty(fixed))
T.eq(Q.solve(W.cover.all(yes,need,good)),yes)
T.group('One common decision versus a decision after disclosure')
