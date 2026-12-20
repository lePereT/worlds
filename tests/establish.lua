local W,T=require 'worlds',require 'tests.check'
local R=W.relation
local yes,no=R.new({},{{}}),R.new({},{})
local opts={}
for mask=0,15 do
  local rows={}
  for i=0,3 do
    if mask&(1<<i)~=0 then rows[#rows+1]={x=i&1~=0,y=i&2~=0} end
  end
  opts[mask]=R.new({x='boolean',y='boolean'},rows)
end
for a=0,15 do for b=0,15 do
  local covered,i,row=R.subset({opts[a],yes},{yes,opts[b]})
  T.eq(covered,a&b==a)
  if not covered then
    local j=(row.x and 1 or 0)+(row.y and 2 or 0)
    assert(i==2 and a&(1<<j)~=0 and b&(1<<j)==0)
  end
end end
T.eq(R.subset({no},{}),true)
T.eq(R.subset({},{no}),false)
T.eq(R.subset({opts[0]},{no}),nil)
T.eq(R.subset({opts[15],no},{opts[0]}),true)
T.group('Exact inclusion, counterexamples, empty and false headings')

-- 2^64 legal complete valuations. Only small projections are needed.
local a,b={},{}
for i=1,64 do
  local x='x'..i
  a[i]=R.new({[x]='boolean'},{{[x]=false},{[x]=true}})
  b[65-i]=R.new({[x]='boolean'},{{[x]=true},{[x]=false}})
end
b[65]=yes
local last=R.new({x1='boolean'},{{x1=false}})
a[65]=last
local memo,stats=require('worlds.data').memo()
local new=assert(R.replace(a,1,64,b,memo))
T.ok(new[1]==b[1] and new[66]==last)
T.eq(R.cut(a,{'x1','x64'}),R.cut(new,{'x1','x64'},memo))
T.eq(R.cut(new,{'x1','x64'},memo),R.cut(new,{'x1','x64'}))
T.ok(stats.hits>0)
-- Parent happens to mask the changed choice. Open replacement must fail.
b[64]=last
local lost,why=R.replace(a,1,64,b,memo)
T.eq(lost,nil); T.eq(why,'loss')
a[1]=last
b[64]=new[64]
local gained,reason=R.replace(a,1,64,b,memo)
T.eq(gained,nil); T.eq(reason,'gain')
T.group('Changed factorisation, installation, loss and gain')
