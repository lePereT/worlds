local W,T,call=require 'worlds',require 'tests.check',require 'tests.client'
local P,L=require 'clients.process',require 'tests.finite'
local dir=assert(arg[1])
local function read(name,sort)
  local f=assert(io.open(dir..'/'..name))
  local text=f:read('*a'); f:close()
  return P.receive(text,sort or 'integer')
end
local finite,renew=read('one'),read('two')
local memo,stats=require('worlds.data').memo()
-- Universal proofs. Neither width nor a concrete counter enters this call.
local function verify(p,law)
  local warm=assert(P.prove(p,law,memo))
  T.eq(warm,(P.prove(p,law)))
  return warm
end
verify(finite,'rank'); verify(renew,'productive')
T.ok(not P.prove(finite,'productive'))
T.ok(not P.prove(renew,'rank'))
local unsolved=P.receive('entry X\nX positive a pred X\nX positive a keep X','integer')
T.ok(not P.prove(unsolved,'rank'))
T.ok(not P.prove(unsolved,'productive'))
T.rejects(function() P.receive('entry X\nX any a pred X','integer') end)
T.rejects(function() P.receive('entry X\nreturn os.execute()','integer') end)
T.rejects(function() P.prove({},'rank') end)
T.group('Symbolic induction and coinduction on received rules')

-- Only established refusal grants the rival permission. Commitment is
-- separate, and uses the very same token and capture.
local function prefer(s,k,q)
  local answer,why=s.available(k,q)
  if answer==nil then return nil,why end
  local U={service=true,rival=true}
  local base=L.atom(answer and {service=true} or {})
  local rival=L.pre({rival={service=true}},L.var('refusal'))
  local p,n=L.evidence(U,L.either(base,rival),'refusal')
  if p.rival then return s.retire(k) end
  assert(n.rival)
  return false
end
for _,q in ipairs{'immediate','sustained'} do
  for _,n in ipairs{'0','1','12','10000000000000000000000000000000000000000'} do
    for _,provider in ipairs{finite,renew} do
      local s=P.session()
      local k=s.form(provider,3,n)
      local yes=provider==finite and (q=='sustained' or n=='0')
      T.eq(prefer(s,k,q),yes)
      if yes then
        local reply,why=call(s,k)
        T.eq(reply,nil); T.eq(why,'spent')
      else T.ok(call(s,k)) end
    end
  end
end
local a,b,u=L.evidence({service=true,rival=true},
  L.pre({service={rival=true},rival={service=true}},L.var('refusal')),'refusal')
T.eq(a,{}); T.eq(b,{}); T.eq(u,{service=true,rival=true})
local s=P.session()
local uncertain=s.form(unsolved,1,'1')
local ans,why=prefer(s,uncertain,'sustained')
T.eq(ans,nil); T.eq(why,'unproved'); T.ok(call(s,uncertain))
local left=s.form(finite,2,'1')
local right=s.form(finite,2,'1')
T.rejects(function() s.apply(left,{1}) end)
T.rejects(function() s.apply(left,{1,'2'}) end)
T.rejects(function() s.apply(left,{[1]=1,[3]=3}) end)
T.rejects(function() s.apply(right,{1,2},2) end)
T.rejects(function() P.session().shape(left) end)
T.ok(call(s,left)); T.ok(not call(s,left)); T.ok(call(s,right))
T.group('Rival, mutual veto, dependent tuples and spent captures')

local function trace(p,m,n,limit)
  local host=P.session()
  local k=host.form(p,m,tostring(n))
  local results={}
  for _=1,limit do
    local width,sort=host.shape(k)
    T.eq(width,m)
    local r,reason=call(host,k)
    if not r then T.eq(reason,'refuted'); return results,true end
    T.ok(r.successor~=k)
    T.ok(not call(host,k))
    T.eq(#r.tuple,m); T.eq(r.label,'answer')
    results[#results+1]={r.label,r.tuple,sort}
    k=r.successor
  end
  return results,false
end
for _,m in ipairs{1,3,37,257} do
  for _,n in ipairs{0,1,2,9,10,11,24} do
    local replies,ended=trace(finite,m,n,n+1)
    T.ok(ended); T.eq(#replies,n)
  end
  local replies,ended=trace(renew,m,0,24)
  T.ok(not ended); T.eq(#replies,24)
end
T.group('Concrete execution across decimal and width boundaries')

local candidate,wrong=read('alternative'),read('false')
local installed=assert(P.install(finite,candidate))
T.ok(installed==candidate and installed~=finite)
T.eq(verify(installed,'rank').entry,'Left')
T.ok(not P.install(finite,wrong))
T.ok(not P.install(finite,renew))
T.ok(not P.install(renew,finite))
T.eq((trace(installed,3,5,7)),(trace(read('one'),3,5,7)))
-- Re-establish changed private rules. The zero case now renews.
local revised=read('revision')
T.ok(not P.install(installed,revised))
T.ok(not P.prove(revised,'rank',memo))
verify(revised,'productive')
local results,ended=trace(revised,3,5,7)
T.ok(not ended); T.eq(#results,7)
T.eq(results,(trace(read('revision'),3,5,7)))
-- Revise the public element type, keeping the same private text.
local shared=read('revision','string')
T.ok(not P.install(revised,shared))
T.eq(verify(shared,'productive').sort,'string')
local new=trace(shared,3,5,7)
T.eq(new,(trace(read('revision','string'),3,5,7)))
T.eq(new[1][2],{'1','2','3'})
local h=P.session()
local old=h.form(installed,1,'0')
local fresh=h.form(shared,1,'0')
T.rejects(function() h.apply(fresh,{1}) end)
T.ok(not call(h,old)); T.ok(call(h,fresh))
verify(shared,'productive')
T.ok(stats.hits>=1 and stats.builds>=5)
T.group('Open replacement and private and shared revisions')
local first=P.receive('entry Z\nZ any aa keep Z\nZ any bb keep Z','integer')
local second=P.receive('entry Z\nZ any bb keep Z\nZ any aa keep Z','integer')
T.ok(not P.install(first,second))
local received=assert(P.install(first,P.receive(P.publish(first),'integer')))
local k=h.form(received,1,'9')
T.eq(h.apply(k,{9},2).label,'bb')
T.group('Observable choice order and round trip')
local unavailable,spent=h.available(k,'sustained')
T.eq(unavailable,nil); T.eq(spent,'spent')
T.group('A spent binding cannot authorise fallback')
