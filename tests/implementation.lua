local W,T=require 'worlds',require 'tests.check'
local G,N,R,Q=W.geometry,require('worlds.geometry').surface,W.relation,W.equation
local M,P,S,F=G.M,G.P,G.S,G.F
local rows={m=M(),i=S('m'),n=M('m'),o=S('n'),f=F('m',{'i'},{'o'})}
local before={known={m=true},old={i=2}}
local active={f=true}
local function check(expected)
  T.eq(not not G.react(rows,before,active),expected)
  T.eq(not not next(Q.solve(G.condition(rows,before,active)).rows),expected)
end
check(true)
rows.o.home='m'; check(true)
rows.o.home='n'; rows.n=M(); check(false)
local b=assert(N.publish(rows,active,{'i'}))
for _=1,2 do
  T.ok(not G.react(b.rows,before,{},nil,{children={b}}))
  b=assert(N.publish(b.rows,{}, {'i'},{b}))
end
b.version=3
T.rejects(function() G.react(b.rows,before,{},nil,{children={b}}) end)
before.known.n=true; check(false)
rows.j=S('n'); before.old.j=2; rows.f.inputs[2]='j'
check(true)
T.ok(not W.profiles and not W.builder and not W.describe and not W.logic)
T.ok(not pcall(require,'worlds.legacy'))
T.ok(not G.react({m=M(),o=S('m'),f=F('m',{}, {'o'})},{},{f=true}))
local a={m=M(),n=M(),p=P('m'),q=P('n'),x=S('m',{{'s','p'}}),y=S('n',{{'s','q'}})}
local _,at=G.identify(a,{{'x','y'}},{n=true})
T.eq(at.m,'n'); T.eq(at.p,at.q)
T.rejects(function() G.identify(a,{{'x','y'}},{p=true,q=true}) end)
a.y.scope[1][1]='r'
T.rejects(function() G.identify(a,{{'x','y'}}) end)
local passive={m=M(),p=P('m'),s=S('m',{{'r','p'}})}
local st=assert(G.react(passive,{known={m=true,p=true},old={s=2}},{}))
local kept,new=G.boundary(passive,st,{'s'})
T.ok(new.known.p)
kept.s.scope[1][1]='s'
T.rejects(function() G.react(kept,new,{}) end)
T.group('Locality, structural sources, induction and temporal cuts')

local time=require 'tests.window'
local one,zero=R.new({},{{}}),R.new({},{})
local function window(k) return time(3,{{k,k}},true) end
local fixed=window(0)
local receiver,edit=W.receiver({interpretation='meeting',owner='p',version=1},
  {a=fixed,b=window(1),other=zero})
local term=Q.cut({Q.var('a'),Q.var('b')},{})
local base=W.form{term}
local subject=base:at(receiver)
local include=base:at(receiver,{kind='include',target=one})
local exclude=base:at(receiver,{kind='exclude',target=one})
term[2][2]=Q.var('a')
fixed.rows={}
local exact=assert(W.establish(subject))
T.eq(W.continue(subject.ref,exact),zero)
local function reason(expected,x,why) T.eq(x,nil); T.eq(why,expected) end
reason('refuted',W.establish(include))
reason('binding',W.continue(base:at((W.receiver('meeting'))).ref,exact))
reason('binding',W.continue(subject.ref,{}))
edit{other=one}
T.eq(W.continue(subject.ref,exact),zero)
T.rejects(function() edit{b=window(0),other=window(1)} end)
T.eq(W.continue(subject.ref,exact),zero)
edit{b=time(3,{{1,2}},false)}
reason('stale',W.continue(subject.ref,exact))
reason('unresolved',W.establish(exclude))
edit{b=time(3,{{0,2}},false)}
T.eq(W.continue(include.ref,assert(W.establish(include))),one)
reason('refuted',W.establish(exclude))
T.rejects(function() time(3,{{0,4}},true) end)
T.rejects(function() edit{b={domain=window(0),evidence={x={yes=window(2)}}}} end)
T.rejects(function() W.form{{test=function() return true end}} end)
local forged=window(0); forged.rows.madeup={time=0}
T.rejects(function() edit{a=forged} end)
edit{a={domain=window(0),evidence={x={yes=window(0)},y={no=window(0)}}}}
reason('conflict',W.establish(subject))
T.ok(W.establish(W.form{Q.var('other')}:at(receiver)))
edit{a={domain=window(0)}}
reason('unresolved',W.establish(subject))
local function bounds(t)
  local req=W.form{t}:at(receiver,{kind='bounds'})
  return W.continue(req.ref,assert(W.establish(req)))
end
local v=Q.var('a')
local u=window(0)
local uncertain={lower=R.new(u.types,{}),upper=u}
T.eq(bounds(Q.let('a',v,Q.minus(u,v))),uncertain)
T.eq(bounds(Q.mu('x',u,Q.union(v,Q.var('x')))),uncertain)
T.eq(bounds(Q.nu('x',u,Q.cut({v,Q.var('x')},{'time'}))),uncertain)
T.rejects(function() bounds(Q.mu('x',v,Q.var('x'))) end)
T.rejects(function() bounds(Q.mu('x',u,Q.minus(u,Q.var('x')))) end)
T.eq(bounds(Q.mu('x',one,Q.var('x'))),{lower=zero,upper=zero})
-- An outstanding proof token must not hold its issuing context alive.
local weak=setmetatable({},{__mode='v'})
local function detached()
  local owner=W.receiver('transient',{answer=one})
  weak[1]=owner
  return assert(W.establish(W.form{Q.var('answer')}:at(owner)))
end
local issued=detached()
collectgarbage(); collectgarbage()
T.ok(issued and not weak[1])
T.group('Signed premises, scope, atomic revision and rendezvous')

local H=W.host()
local function issue(t) return t.issue('service',{},true,{}) end
local key=assert(H.step(issue))
local alias=H.forward(key)
local function try(observe)
  local h=assert(H.select(key))
  return H.step(function(t) t.face(h.rights,{}); return true,observe end)
end
reason('uncertain',try(function() return nil,'uncertain' end))
reason('uncertain',H.select(alias))
reason('uncertain',H.step(issue))
T.eq(H.reconcile(false),false)
T.ok(H.select(alias))
reason('uncertain',try(function() error('lost reply') end))
T.ok(H.reconcile(true))
reason('spent',H.select(alias))
reason('spent',H.withdraw(key))
T.rejects(function() H.reconcile(true) end)
T.group('Uncertain completion, both resolutions and alias exclusion')
