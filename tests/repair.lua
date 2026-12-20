-- Every monotone endomorphism of the two-position powerset. Each output
-- bit is one of false, meet, first, second, join or true.
local W,T=require 'worlds',require 'tests.check'
local Q,C,R=W.equation,W.cover,W.relation
local function mask(n)
  local rows={}
  for i=1,2 do if n&(1<<(i-1))~=0 then rows[#rows+1]={v=i} end end
  return R.new({v='integer'},rows)
end
local ops={{},{3},{1},{2},{1,2},{0}}
local function bank(f,g)
  local need,offer,use={},{},{}
  for i,j in ipairs{f,g} do
    need[i]={v=i,a='prove'}
    for r,pre in ipairs(ops[j]) do
      offer[#offer+1]={v=i,a='prove',r=r}
      for k=1,2 do if pre&(1<<(k-1))~=0 then
        use[#use+1]={v=i,a='prove',r=r,p=k}
      end end
    end
  end
  return {nodes=mask(3),need=R.new({v='integer',a='string'},need),
    offer=R.new({v='integer',a='string',r='integer'},offer),
    use=R.new({v='integer',a='string',r='integer',p='integer'},use)}
end
local bits={'0000','0001','0101','0011','0111','1111'}
local function direct(kind,f,g)
  local x=kind=='mu' and 0 or 3
  while true do
    local y=tonumber(bits[f]:sub(x+1,x+1))+2*tonumber(bits[g]:sub(x+1,x+1))
    if y==x then return mask(y) end
    x=y
  end
end
for f=1,6 do for g=1,6 do
  local b=bank(f,g)
  for _,kind in ipairs{'mu','nu'} do
    local expected=direct(kind,f,g)
    T.eq(Q.solve(C.block(kind,b)),expected)
    for old=0,3 do
      local answer,proof=C.repair(kind,b,mask(old))
      T.eq(answer,expected)
      T.ok(not R.missing(proof.inside,answer))
      T.eq(Q.solve(Q.cut({proof.outside,answer},{'v'})),mask(0))
      T.eq(Q.solve(Q.union(proof.inside,Q.union(proof.outside,proof.open))),b.nodes)
    end
  end
end end
T.group('All 36 monotone maps, both extrema and all four proposed answers')
local pair=bank(4,3) -- a=b, b=a
local stale=mask(3)
T.eq(Q.solve(C.step(pair,stale)),stale)
local answer,details=C.repair('mu',pair,stale)
T.eq(answer,mask(0)); T.eq(details.open,mask(3))
local same,co=C.repair('nu',pair,stale)
T.eq(same,stale); T.eq(co.open,mask(0))
local moved=bank(4,6)
T.eq(C.repair('mu',moved,stale),stale)
-- A new base can be absent from an old negative certificate. b is
-- independently established, only the lost proof of a needs reopening.
local part=bank(6,3)
local out,info=C.repair('mu',part,mask(1))
T.eq(out,mask(3)); T.eq(info.inside,mask(1)); T.eq(info.open,mask(2))
local altered=bank(4,1)
altered.nodes=mask(1) -- the reference to removed b cannot be discharged
T.eq(C.repair('nu',altered,mask(3)),mask(0))
T.rejects(function() C.repair('nu',altered,R.new({},{})) end)
T.rejects(function() Q.solve(C.block('mixed',pair)) end)
T.group('Lost inductive base, retained coinduction, moved base and retraction')

-- One bank with a context index. Equal local identifiers never give
-- permission to borrow another circumstance's premise.
local function indexed(k,left,right)
  local rows={}
  local types={rev='boolean'}
  for col,t in pairs(left[k].types) do types[col]=t end
  for i,b in ipairs{left,right} do
    for _,r in pairs(b[k].rows) do
      local x={rev=i==1}
      for j,v in pairs(r) do x[j]=v end
      rows[#rows+1]=x
    end
  end
  return R.new(types,rows)
end
local indexedBank={}
for k in pairs(pair) do indexedBank[k]=indexed(k,part,pair) end
local positive=R.new({v='integer',rev='boolean'},{{rev=true,v=1},{rev=true,v=2}})
T.eq(Q.solve(C.block('mu',indexedBank)),positive)
T.eq(C.repair('mu',indexedBank,indexedBank.nodes),positive)
T.rejects(function() Q.solve(C.step(indexedBank,mask(3))) end)
T.group('Indexed validity, including opposite outcomes under the same local names')

local P=require 'clients.process'
local function pack(rules,sort) return P.receive('entry A\n'..rules,sort or 'integer') end
local base=pack('A positive answer pred B\nB positive answer pred A')
local initial=assert(P.prove(base,'rank'))
local function compare(p,law,hint)
  local repaired,why,report=P.prove(p,law,nil,hint)
  local fresh,msg=P.prove(p,law)
  T.eq(repaired,fresh); T.eq(why,msg)
  if repaired then T.ok(P.check(p,law,repaired)) end
  return report
end
local change='A any answer keep B\nB any answer keep A'
T.eq(T.count(compare(base,'rank',initial).open.rows),0)
T.eq(T.count(compare(pack(change),'rank',initial).open.rows),2)
compare(pack(change),'productive',initial)
compare(pack(change,'string'),'productive',initial)
-- Even a fabricated hint cannot install an unsupported invariant.
compare(base,'productive',{invariant={A=true,B=true,ghost=true}})
local bad=pack('A positive answer pred B\nB positive answer pred A\nB positive answer keep B')
compare(bad,'rank',initial)
T.ok(not P.check(bad,'rank',initial))
T.group('Control proofs with altered laws, scope, extra branches and fabricated hints')
