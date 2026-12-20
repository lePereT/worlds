local W,T=require 'worlds',require 'tests.check'
local R=W.relation
local extend=W.relation.extend
local function bit(mask,n) return mask&(1<<n)~=0 end
local function pair(mask,x,y)
  local rows={}
  for n=0,3 do if bit(mask,n) then
    rows[#rows+1]={[x]=bit(n,1),[y]=bit(n,0)}
  end end
  return R.new({[x]='boolean',[y]='boolean'},rows)
end
-- All 4,096 triples of binary factors. Compare the complete joined answer,
-- a partial binding, optimal cost and the recovered witness.
local function flag(v) return v and 1 or 0 end
local function accepts(mask,x,y) return bit(mask,2*flag(x)+flag(y)) end
local options={cost={x={[true]=5},y={[false]=2},z={[true]=1}}}
for a=0,15 do for b=0,15 do for c=0,15 do
  local plan={pair(a,'x','y'),pair(b,'y','z'),pair(c,'z','x')}
  local partial={}
  if a%3~=0 then partial.z=a%3==1 end
  local function price(x,y,z)
    if (partial.z==nil or partial.z==z) and accepts(a,x,y) and
       accepts(b,y,z) and accepts(c,z,x) then
      return 5*flag(x)+2*flag(not y)+flag(z)
    end
  end
  local best=math.huge
  for n=0,7 do best=math.min(best,price(bit(n,2),bit(n,1),bit(n,0)) or math.huge) end
  local row,cost=extend(plan,partial,options)
  if best==math.huge then T.ok(row==nil and cost=='excluded')
  else T.ok(row and price(row.x,row.y,row.z)==best and cost==best) end
end end end
T.group('Optimal extension against every Boolean triangle')

local mixed=R.new({['']='integer',x='string',b='boolean'},{
  {['']=0,x='y',b=false},{['']=1,x='z',b=true}})
local r,p,s=extend({mixed},{b=false},{cost={x={y=4}}})
T.eq(r,{['']=0,x='y',b=false}); T.eq(p,4)
local function status(expected,row,why,stats)
  T.ok(row==nil and why==expected and not stats.core)
end
status('incomplete',extend({mixed},{b=false},{limit=s.work-1}))
T.eq(extend({mixed},{b=false},{limit=s.work}),r)
local fixed={['']=1,x='z',b=false}
local _,why,bad=extend({mixed},fixed,{explain=true})
T.eq(why,'excluded'); T.eq(T.count(bad.core),2)
status('incomplete',extend({mixed},fixed,{explain=true,limit=bad.work-1}))
local big={cost={b={[true]=math.maxinteger},x={z=1}}}
status('overflow',extend({mixed},{b=true},big))
T.eq(extend({mixed},{},big),r)
T.eq(extend({}),{})
local _,_,root=extend({R.new({},{})},{},{explain=true})
T.eq(root.core,{})
T.rejects(function() extend({mixed},{x=0}) end)
T.rejects(function() extend({mixed},{extra=true}) end)
T.rejects(function() extend({mixed},{},{cost={b={[true]=-1}}}) end)
T.rejects(function() extend({mixed},{},{limit=0.2}) end)
T.rejects(function() extend({mixed},{},{score=function() return 1 end}) end)
T.group('Partial bindings, exact budget, overflow and malformed costs')

-- Compare closed covers with enumeration of every deterministic controller
-- for two states, two replies and one possible outcome observation.
local function brute(edges,k,blind)
  for code=0,2^k*k^k-1 do
    local reply,nextSlot={},{}
    local n=code
    for s=1,k do
      reply[s]=n%2; n=n//2
      nextSlot[s]=1+n%k; n=n//k
    end
    local function legal(x,s)
      for _=1,2*k do
        x=edges[x][reply[s]]
        if not x then return false end
        s=nextSlot[s]
      end
      return true -- finite pair graph, some pair has now repeated
    end
    for i=1,k do for j=1,k do
      if (not blind or i==j) and legal(1,i) and legal(2,j) then return true end
    end end
  end
  return false
end
local controller=dofile('speculations/controller.lua')
for code=0,80 do
  local edges,moves={{},{}},{}
  local n=code
  for x=1,2 do
    local menu={}
    for a=0,1 do
      local y=n%3; n=n//3
      if y>0 then
        edges[x][a]=y
        menu[tostring(a)]={{'step',tostring(y)}}
      end
    end
    moves[tostring(x)]={run=menu}
  end
  for _,blind in ipairs{false,true} do for k=1,2 do
    local start=blind and {both={'1','2'}} or {a={'1'},b={'2'}}
    local result,reason=controller({start=start,moves=moves},k)
    local want=brute(edges,k,blind)
    T.ok((result~=nil)==want and (want or reason=='excluded'),code)
  end end
end
T.group('Controller existence against enumerated strategy tables')

local h,other=W.host(),W.host()
local function issue(host,value,shape)
  return host.step(function(t) return t.issue('same',shape or {},value,{}) end)
end
local a,b=issue(h,1),issue(h,1)
local alias=h.forward(a)
local outside=issue(other,1)
T.rejects(function() issue(h,{nested=outside}) end)
T.rejects(function() issue(h,1,{nested=outside}) end)
local captured={nested=alias}
local wrapper=issue(h,captured,{nested=a})
captured.nested=b
local result=h.select(wrapper,{nested=alias})
T.ok(result and h.select(result.value.nested,nil,a))
T.ok(not h.select(wrapper,{nested=b}))
T.ok(not h.select(wrapper,{nested={}}))
T.ok(h.withdraw(a))
local lost,reason=h.select(h.select(wrapper).value.nested)
T.ok(not lost and reason=='spent' and h.select(b))
local both=h.step(function(t)
  local target=t.issue('same',{},11,{})
  return t.issue('nested',{target=target},{target=target},{})
end)
collectgarbage();collectgarbage()
local nested=h.select(both)
T.eq(h.select(nested.value.target).value,11)
T.ok(h.select(both,{target=h.forward(nested.value.target)}))
local abandoned
h.step(function(t)
  abandoned=t.issue('cancelled',{},11,{})
  return nil,'abandoned'
end)
T.rejects(function() issue(h,{target=abandoned}) end)
T.rejects(function() h.select(both,{target=outside}) end)
T.group('Exact forwarding across a value boundary and revocation')
