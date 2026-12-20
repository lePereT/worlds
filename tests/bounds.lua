-- An independent oracle using all subsets of the four legal assignments.
local W=require 'worlds'
local R,Q=W.relation,W.equation
local function project(x)
  return (x&3~=0 and 1 or 0) | (x&12~=0 and 2 or 0)
end
local function mask(r)
  local n=0
  for _,row in pairs(r.rows) do n=n | (1<<row.b) end
  return n
end
local sets,states={},{}
for s=0,15 do
  local rows={}
  for k=0,3 do if s&(1<<k)~=0 then rows[#rows+1]={b=k//2,h=k%2} end end
  sets[s]=R.new({b='integer',h='integer'},rows)
end
for l=0,15 do for u=0,15 do if l&u==l then
  local completions={}
  for k=0,15 do
    if l&k==l and k&u==k then completions[#completions+1]=k end
  end
  states[#states+1]={l=l,u=u,all=completions,signs={yes=sets[l],no=sets[15-u]}}
end end end

local function premise(a,b) return {domain=sets[15],evidence={first=a,second=b}} end
local owner,write=W.receiver('two fibres',{a=premise(),b=premise(),same=premise()})
local a,b=Q.var('a'),Q.var('b')
local subjects={}
for i,t in ipairs{Q.cut({a,b},{'b'}),Q.cut({Q.minus(a,b)},{'b'}),
                  Q.cut({Q.union(a,b)},{'b'}),Q.var('same')} do
  subjects[i]=W.form{t}:at(owner,{kind='bounds'})
end
local function check(i,lo,hi)
  local r=W.continue(subjects[i].ref,assert(W.establish(subjects[i])))
  assert(mask(r.lower)==lo and mask(r.upper)==hi)
end
local total,spurious,conflicts=0,0,0
for _,x in ipairs(states) do for _,y in ipairs(states) do
  write{a=premise(x.signs),b=premise(y.signs),same=premise(x.signs,y.signs)}
  local lo,hi={3,3,3},{0,0,0}
  for _,p in ipairs(x.all) do for _,q in ipairs(y.all) do
    total=total+1
    for i,v in ipairs{p&q,p&~q,p|q} do
      lo[i],hi[i]=lo[i]&project(v),hi[i]|project(v)
    end
  end end
  for i=1,3 do check(i,lo[i],hi[i]) end
  if project(x.u)&project(y.u)~=hi[1] then spurious=spurious+1 end
  local l,u=x.l|y.l,x.u&y.u
  local proof,why=W.establish(subjects[4])
  if l&u==l then
    local pair=W.continue(subjects[4].ref,assert(proof))
    for _,v in ipairs{{pair.lower,l},{pair.upper,u}} do
      assert(not R.missing(v[1],sets[v[2]]) and not R.missing(sets[v[2]],v[1]))
    end
  else
    assert(not proof and why=='conflict')
    conflicts=conflicts+1
  end
end end
assert(total==65536 and spurious==1232 and #states==81)
print('PASS signed bounds',#states*#states,'pairs',total,'completions',spurious,'false possibilities avoided',conflicts,'conflicts')
