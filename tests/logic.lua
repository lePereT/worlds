local T,W=require 'tests.check',require 'worlds'
local L,R=require 'tests.finite',W.relation
local V,B,A,N,O,E=L.var,L.both,L.atom,L.neg,L.either,L.pre
local U={x=true,y=true}
local X,Y={x=true},{y=true}
local xy={x=Y,y=X}
local function answers(t,p,n,u)
  local a,b,c=L.evidence(U,t,'refuted')
  T.eq(a,p); T.eq(b,n); T.eq(c,u)
end
local reach=L.mu('reach',O(A(X),E(xy,V('reach'))))
answers(reach,U,{},{})
answers(L.mu('reach',E(xy,V('reach'))),{},U,{})
answers(L.nu('reach',E(xy,V('reach'))),U,{},{})
answers(V('refuted'),{},{},U)
answers(E(xy,V('refuted')),{},{},U)
answers(O(A(X),E(xy,V('refuted'))),X,Y,{})
T.rejects(function() L.solve(U,L.mu('p',N(V('p')))) end)
T.rejects(function() L.solve(U,V('missing')) end)
T.rejects(function() L.solve(U,L.mu('p',L.nu('p',V('p')))) end)
T.rejects(function() L.solve(U,E({x={z=true}},A(X))) end)
T.rejects(function() L.evidence(U,N(V('no')),'no') end)
local function continuing(visible,silent)
  return L.solve(U,L.nu('outer',L.mu('inner',
    O(E(visible,V('outer')),E(silent,V('inner'))))))
end
T.eq(continuing({},xy),{})
T.eq(continuing({x=Y},{y=X}),U)
T.eq(continuing({x=Y},{}),{})
T.eq(continuing({x=X},{x=X}),X)
local p,n=L.exists({x='a',y='a'},{a=true,b=true},{},X)
T.eq(p,{}); T.eq(n,{b=true})
T.group('Fixed points, partial refusal and visible progress')

local q={x='one',y='one'}
local op=E({x=X,y=X},V('p'))
T.ok(L.surface(U,q,A(X),'p','possible'))
T.ok(not L.surface(U,q,A(X),'p','selected'))
local public=assert(L.surface(U,q,op,'p','selected'))
T.eq(public({one=true}),{one=true}); T.eq(public({}),{})
T.ok(not L.surface(U,q,op,'p','possible'))
local small=L.partition(U,{}, {op},'p')
T.eq(small.x,small.y)
local _,reason=L.partition(U,{X},{op},'p',{left=0})
T.eq(reason,'incomplete')
-- Compare all 36 monotone unary operations on a two-state powerset
-- with independent direct truth tables. Empty, meet, x, y, join, full.
local v=V('p')
local x,y=E({x=X,y=X},v),E({x=Y,y=Y},v)
local ops={A({}),B(x,y),x,y,O(x,y),A(U)}
local bits={'0000','0001','0101','0011','0111','1111'}
for i,f in ipairs(ops) do for j,g in ipairs(ops) do
  local t=O(B(A(X),f),B(A(Y),g))
  local a,b=bits[i],bits[j]
  local selected=a:sub(1,1)==b:sub(1,1) and a:sub(4)==b:sub(4)
  local function hit(k) return a:sub(k,k)=='1' or b:sub(k,k)=='1' end
  local possible=hit(2)==hit(4) and hit(3)==hit(4)
  T.eq(not not L.surface(U,q,t,'p','selected'),selected)
  T.eq(not not L.surface(U,q,t,'p','possible'),possible)
  local classes=L.partition(U,{}, {t},'p')
  T.eq(classes.x==classes.y,selected)
end end
local domain,edges={},{}
for i=0,7 do
  domain[tostring(i)]=true
  if i>0 then edges[tostring(i)]={[tostring(i-1)]=true} end
end
local partition=L.partition(domain,{}, {E(edges,V('x'))},'x')
T.eq(T.count(L.image(partition,domain)),8)
T.group('Substitution and least partitions')

local function factor(rows)
  local sig={}
  for k in pairs(rows[1]) do sig[k]='boolean' end
  return R.new(sig,rows)
end
local left=factor{{h=true,x=true},{h=false,x=false}}
local right=factor{{h=true,y=true},{h=false,y=false}}
local s=R.cut({left,right},{'x','y'})
T.eq(T.count(s.rows),2)
for _,r in pairs(s.rows) do T.eq(r.x,r.y) end
local other=factor{{fresh=true,y=true},{fresh=false,y=false}}
T.eq(T.count(R.cut({left,other},{'x','y'}).rows),4)
T.eq(R.cut({factor{{h=true}},factor{{h=false}}},{}),R.new({},{}))
T.rejects(function() R.cut({left},{'missing'}) end)
T.rejects(function() R.cut({left,R.new({x='integer'},{{x=1}})}, {}) end)
local alt=R.cut({left,factor{{aux=true}}},{'x','h'})
local plan=assert(R.replace({left,right},1,1,{alt}))
T.ok(plan[1]==alt and alt~=left)
T.eq(s,R.cut(plan,{'x','y'}))
T.ok(not R.replace(plan,1,1,{factor{{x=true,h=true}}}))
-- Compare elimination with all witnesses retained then projected.
local f=factor{{x=true,y=false},{x=false,y=true}}
T.eq(R.cut({left,right,f},{}),R.cut({R.cut({left,right,f},{'x','y','h'})},{}))
-- Universal postcondition must be tested against actual returns.
local receipts=factor{{returned=true,value=true,saved=true},
  {returned=true,value=true,saved=false},{returned=false,value=true,saved=false}}
local bad=factor{{returned=true,saved=false}}
T.eq(T.count(R.cut({receipts,bad},{'value'}).rows),1)
local good=factor{{returned=true,value=true,saved=true},{returned=false,value=true,saved=false}}
T.eq(T.count(R.cut({good,bad},{'value'}).rows),0)
-- A receipt for each state does not imply one common control.
local controls=factor{{a=true,u=true},{a=false,u=false}}
T.eq(T.count(R.cut({controls},{'a'}).rows),2)
local needTrue=R.cut({controls,factor{{a=true}}},{'u'})
local needFalse=R.cut({controls,factor{{a=false}}},{'u'})
T.eq(T.count(R.cut({needTrue,needFalse},{'u'}).rows),0)
T.group('Witness sharing, replacement, machine return and control')
-- 128 independent pairs in adversarial factor order. A flat table would
-- contain 2^128 joint answers. Only endpoints and local laws are retained.
local plan,names={},{}
for i=1,128 do
  local x,h,y='x'..i,'h'..i,'y'..i
  plan[i]=factor{{[x]=false,[h]=false},{[x]=true,[h]=true}}
  plan[i+128]=factor{{[y]=false,[h]=false},{[y]=true,[h]=true}}
  names[#names+1]=x; names[#names+1]=y
end
local memo,counts=require('worlds.data').memo()
local surface=R.project(plan,names,memo)
T.eq(#surface,128)
local stored=0
for _,r in ipairs(surface) do stored=stored+T.count(r.rows) end
T.eq(stored,256)
local initial=counts.builds
plan[1]=factor{{x1=false,h1=true},{x1=true,h1=false}}
local updated=R.project(plan,names,memo)
T.eq(updated,R.project(plan,names))
T.eq(counts.builds-initial,2)
T.eq(counts.hits,254)
local brief=R.project(updated,{'x1','y1'})
local detail=R.cut(brief,{'x1','y1'})
T.eq(detail,factor{{x1=true,y1=false},{x1=false,y1=true}})
local impossible=R.project({left,right,f},{})
T.eq(R.cut(impossible,{}),R.new({},{}))
local bound={x='only',y='only'}
local term=A(X)
local before=L.surface(U,bound,term,'p','possible')
bound.x='other'; term[2]={}
T.eq(before({}),{only=true})
T.group('Factored publication, local reuse and stable proof scope')
