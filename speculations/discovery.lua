-- Every vertex must emit the same bit to both neighbours. Choices for
-- each of the two formation circumstances are ordinary Boolean readings.
local W=require 'worlds'
local R=W.relation
local function factor(keys,test)
  local types,rows={},{}
  for _,x in ipairs(keys) do types[x]='boolean' end
  for mask=0,(1<<#keys)-1 do
    local values={}
    for i,x in ipairs(keys) do values[x]=mask&(1<<(i-1))~=0 end
    if test(values) then rows[#rows+1]=values end
  end
  return R.new(types,rows)
end
local path,cost={},{}
local function edge(a,b)
  for t=0,1 do
    local x,y=a..t,b..t
    path[#path+1]=factor({x,y},function(r) return (r[x]~=r[y])==(t==1) end)
  end
end
for i,x in ipairs{'A','B','C','D'} do
  cost[x]={[true]=(i==1 or i==4) and 4 or 1}
  path[#path+1]=factor({x,x..0,x..1},function(r)
    return r[x] or r[x..0]==r[x..1]
  end)
end
edge('A','B'); edge('B','C'); edge('C','D')
local implementation,price=W.relation.extend(path,{},{cost=cost})
assert(price==5 and implementation.A==implementation.C and implementation.B==implementation.D)
for mask=0,15 do
  local request={}
  for i,x in ipairs{'A','B','C','D'} do request[x]=mask&(1<<(i-1))~=0 end
  local row=W.relation.extend(path,request)
  assert((row~=nil)==(mask&5==5 or mask&10==10))
end
local row,why,stats=W.relation.extend(path,{A=false,B=true,C=true,D=false},{explain=true})
assert(not row and why=='excluded' and stats.core.A==false and stats.core.D==false)
assert(stats.core.B==nil and stats.core.C==nil)
assert(W.relation.extend(path,{A=false}) and W.relation.extend(path,{D=false}))
edge('A','C') -- odd cycle, even the full information problem fails
local _,reason,bad=W.relation.extend(path,{A=true},{explain=true})
assert(reason=='excluded' and not next(bad.core))
print('Four sites passed. Minimum cost',price,'obstruction A and D both omitted')

-- A field may be readable only if its successor can be updated.
-- After (z,a,b) -> (z,b,b), retaining a forces retention of b.
local plan={}
for x=0,3 do for y=x+1,3 do
  plan[#plan+1]=factor({'a','b'},function(keep)
    local function label(a,b) return (keep.a and a or 0)+2*(keep.b and b or 0) end
    local i,j=x&1,y&1
    return label(x>>1,i)~=label(y>>1,j) or label(i,i)==label(j,j)
  end)
end end
assert(W.relation.extend(plan,{a=false,b=false}) and W.relation.extend(plan,{a=true,b=true}))
local _,_,failure=W.relation.extend(plan,{a=true,b=false},{explain=true})
assert(failure.core.a and failure.core.b==false)

-- Every seven-port reading extends. The last bit is then determined.
local ports={'a','b','c','d','e','f','g','h'}
local odd=factor(ports,function(r)
  local bit=false
  for _,x in ipairs(ports) do bit=bit~=r[x] end
  return bit
end)
local zero={}
for _,x in ipairs(ports) do zero[x]=false end
local _,verdict,dense=W.relation.extend({odd},zero,{explain=true})
assert(verdict=='excluded' and dense.width==7)
for _,x in ipairs(ports) do
  assert(dense.core[x]==false)
  zero[x]=nil
  assert(W.relation.extend({odd},zero)[x])
  zero[x]=false
end
print('Dependent edit and eight-port parity passed. Necessary literals',8)

-- Shared alternatives. Encode a disjunction using a chain of prefix
-- readings. Never materialise the 2^64 distinct minimal failures.
local any,all,charges={},{},{}
for i=1,64 do
  local a,b,l,r='a'..i,'b'..i,'p'..(i-1),'p'..i
  charges[a],charges[b]={[true]=1},{[true]=2}
  any[i]=factor({a,b,l,r},function(v) return v[r]==(v[l] or v[a] and v[b]) end)
  all[i]=factor({a,b},function(v) return v[a] or v[b] end)
end
local one,p,s=W.relation.extend(any,{p0=false,p64=true},{cost=charges,limit=50000})
local every,q=W.relation.extend(all,{},{cost=charges,limit=50000})
assert(one and every and p==3 and q==64 and s.width<=3)
print('64 pairs passed. Alternative and simultaneous costs',p,q,'maximum boundary',s.width)
