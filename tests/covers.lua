local W,T,D=require 'worlds',require 'tests.check',require 'worlds.data'
local C,Q,R=W.cover,W.equation,W.relation
local V=Q.var
local yes,no=R.new({},{{}}),R.new({},{})
local function truth(x) return x and yes or no end

-- All assignments to two rights and a membership guard, on a common
-- public heading. A fixed explanation may expire before the refusal.
local env,demand,all,chosen,expected,selected={},{},{},{},{},{}
for j=0,7 do
  local active,x,y=j&4~=0,j&1~=0,j&2~=0
  local a={context=j}; env[#env+1]=a
  if active then demand[#demand+1]={context=j,index=1} end
  if not x then
    local r={context=j,index=1,reason='x'}
    all[#all+1]=r; chosen[#chosen+1]=r
  end
  if not y then all[#all+1]={context=j,index=1,reason='y'} end
  if not (active and x and y) then expected[#expected+1]=a end
  if not (active and x) then selected[#selected+1]=a end
end
local h={context='integer'}
local o={context='integer',index='integer',reason='string'}
local scope=R.new(h,env)
local need=R.new({context='integer',index='integer'},demand)
local law=C.all(scope,need,V('proof'))
local at={term=law,inputs={proof=R.new(o,all)}}
local use=assert(require("tests.equality")(at,R.new(h,expected)))
T.eq(use(at),R.new(h,expected))
at.inputs.proof=R.new(o,chosen)
T.ok(not use(at))
T.eq(Q.solve(law,at.inputs),R.new(h,selected))
T.eq(Q.solve(C.gap(need,at.inputs.proof)),R.new(need.types,{{context=5,index=1},{context=7,index=1}}))
T.rejects(function() Q.solve(C.all(scope,need,scope)) end)
-- All completions of the private bit must be considered together.
local sig={bit='boolean'}
local zero,one=R.new(sig,{{bit=false}}),R.new(sig,{{bit=true}})
local both=Q.solve(Q.union(zero,one))
T.eq(Q.solve(C.all(yes,both,Q.union(zero,one))),yes)
T.eq(Q.solve(Q.union(C.all(yes,both,zero),C.all(yes,both,one))),no)
T.eq(Q.solve(C.all(yes,R.new(sig,{}),one)),yes)
T.group('Open validity, alternative reasons, fibres and exact claims')

-- A product of n pairs has 2^n maximal exclusions. Retain two possible
-- reasons per local obligation. Compare every revision to a fresh scan.
local function pairsTest(n)
  local inputs,plan,live,layer={},{},{},{}
  for i=1,n do
    local x,y,d,g='x'..i,'y'..i,'d'..i,'g'..i
    inputs[x],inputs[y],inputs[d]=yes,yes,yes
    live[x],live[y],live[d]=true,true,true
    plan[#plan+1]={g,C.gap(V(d),Q.union(V(x),V(y)),{})}
    layer[i]=g
  end
  while #layer>1 do
    local nextLayer={}
    for i=1,#layer,2 do
      local k='cut'..#plan
      plan[#plan+1]={k,Q.union(V(layer[i]),V(layer[i+1]))}
      nextLayer[#nextLayer+1]=k
    end
    layer=nextLayer
  end
  local root=layer[1]
  local t=W.track(inputs,plan)
  local function revise(change)
    local patch={}
    for k,b in pairs(change) do patch[k]=truth(b); live[k]=b end
    local stats=t.revise(patch)
    local gap=false
    for i=1,n do
      if live['d'..i] and not (live['x'..i] or live['y'..i]) then gap=true end
    end
    T.eq(t.read(root),truth(gap))
    return stats.checked
  end
  local depth=math.floor(math.log(n,2)+0.5)
  local first=revise{x1=false}
  local last=revise{y1=false}
  T.eq(first,1); T.eq(last,depth+1)
  T.eq(revise{d1=false},last)
  T.eq(revise{d1=true},last)
  T.eq(revise{d1=true},0)
  T.eq(revise{y1=true},last)
  T.eq(revise{y1=false,x1=true},1)
  T.eq(revise{x1=false,x2=false,y2=false},last+1)
  -- Losing one of two witnesses stops before the parent of their cut.
  T.eq(revise{y1=true},2)
  T.eq(revise{y2=true},last)
  print('pairs, definitions, checks on alternative and last loss',n,#plan,first,last)
end
for _,n in ipairs{64,1024,4096} do pairsTest(n) end
T.group('Factored refusal, last witness, combined edit and new obligations')

local input={x=D.copy(zero),y=zero,unused=yes}
local plan={{'meet',Q.cut({V('x'),V('y')},{})},
  {'shadow',Q.let('x',yes,V('x'))},{'other',Q.minus(yes,V('meet'))}}
local t=W.track(input,plan)
input.x.rows={}; plan[1][2][2]={}
T.eq(t.read('meet'),yes)
T.eq(t.revise{unused=no}.checked,0)
T.eq(t.revise{x=one,y=one}.checked,1)
T.eq(t.read('meet'),yes)
T.eq(t.read('shadow'),yes)
T.eq(t.revise{x=R.new(sig,{{bit=false}})}.checked,2)
T.eq(t.read('meet'),no)
T.rejects(function() t.revise{other=yes} end)
T.rejects(function() t.revise{x=one,y=yes} end)
T.eq(t.read('meet'),no)
T.eq(t.read('y'),one)
local copy=t.read('y'); copy.rows={}
T.eq(t.read('y'),one)
T.rejects(function() W.track({x=yes},{{'x',yes}}) end)
T.rejects(function() W.track({},{{'x',V('x')}}) end)
-- Even a failed re-evaluation must leave no staged change behind.
local bad=W.track({top=yes,body=yes},{{'fixed',Q.mu('local',V('top'),V('body'))}})
T.rejects(function() bad.revise{top=no} end)
T.eq(bad.read('top'),yes); T.eq(bad.read('fixed'),yes)
T.eq(bad.revise{top=no,body=no}.checked,1)
T.eq(bad.read('fixed'),no)
T.group('Shared binding, lexical scope, snapshots and atomic rollback')

-- Random acyclic diamonds. Independent full evaluation checks every
-- intermediate result after mixed batches, including net cancellation.
local start,defs,seed={}, {}, 4711
local function random(n) seed=seed*48271%2147483647; return 1+seed%n end
for i=1,16 do start['s'..i]=truth(i<=8) end
for i=17,128 do
  local a,b=V('s'..random(i-1)),V('s'..random(i-1))
  defs[#defs+1]={'s'..i,random(2)==1 and Q.union(a,b) or Q.minus(a,b)}
end
local dag=W.track(start,defs)
for round=1,80 do
  local edits={}
  for _=1,random(12) do edits['s'..random(16)]=truth(random(2)==1) end
  local stats=dag.revise(edits)
  T.ok(stats.checked<=#defs)
  for k,val in pairs(edits) do start[k]=val end
  for _,def in ipairs(defs) do
    local k,term=table.unpack(def)
    start[k]=Q.solve(term,start)
    assert(D.key(start[k])==D.key(dag.read(k)))
  end
end
T.group('Batched changes, fan-out and reconvergence against fresh equations')
-- One proof requested at two different scopes. Losing a row elsewhere
-- invalidates the full request only. Empty data never grants a witness.
local g=W.track({evidence=R.new(o,all)},{{'valid',C.all(scope,need,V('evidence'))}})
local binding={owner='left',question='refusal',sort='boolean'}
local oneRow=R.new(h,{{context=4}})
local small=assert(g.retain('valid',binding,oneRow))
local whole=assert(g.retain('valid',binding,R.new(h,expected)))
local failed,reason,witness=g.retain('valid',binding,scope)
T.eq(failed,nil); T.eq(reason,'unproved'); T.eq(witness.context,7)
oneRow.rows={}
T.eq(T.count(small(binding).rows),1)
g.revise{evidence=R.new(o,chosen)}
T.ok(small(binding))
local lost,why,bad=whole(binding)
T.eq(lost,nil); T.eq(why,'unproved'); T.eq(bad.context,5)
local other=D.copy(binding); other.owner='right'
T.ok(not small(other))
g.revise{evidence=R.new(o,all)}
T.eq(whole(binding),R.new(h,expected))
T.group('Live one-sided establishment, scoped change, recovery and wrong owner')
-- Different witnesses can support the same public row, even at false.
local function extensions(n)
  local rows={}
  for i=1,n do rows[i]={bit=false,witness=i} end
  return R.new({bit='boolean',witness='integer'},rows)
end
local many=W.track({e=extensions(3)},{
  {'shown',Q.cut({V('e')},{'bit'})},
  {'gap',C.gap(zero,V('shown'))}
})
for n=2,0,-1 do
  T.eq(many.revise{e=extensions(n)}.checked,n==0 and 2 or 1)
  T.eq(many.read('gap'),n==0 and zero or R.new(sig,{}))
end
T.group('Three witnesses down to zero on a shared false coordinate')
-- Free Boolean square. The sole proper enlargement of x=false in
-- the language of partial assignments is the whole square.
local square=Q.solve(Q.cut({both,Q.rename(both,{bit='y'})},{'bit','y'}))
local half=Q.solve(Q.cut({square,zero},{'bit','y'}))
local m=W.track({excluded=half},{
  {'valid',C.all(yes,half,V('excluded'))},
  {'larger',C.all(yes,square,V('excluded'))},
  {'maximal',Q.minus(V('valid'),V('larger'))}
})
local sound=assert(m.retain('valid',binding,yes))
local maximal=assert(m.retain('maximal',binding,yes))
m.revise{excluded=square}
T.ok(sound(binding)); T.ok(not maximal(binding))
m.revise{excluded=half}
T.ok(sound(binding)); T.ok(maximal(binding))

-- A changed common witness preserves existence. A request naming
-- the old occurrence has to retain its identity across the cut.
local selected=W.track({a=zero,b=zero},{
  {'joint',Q.cut({V('a'),V('b')},{'bit'})},
  {'some',Q.cut({V('joint')},{})}
})
local exists=assert(selected.retain('some',binding,yes))
local chosenZero=assert(selected.retain('joint',binding,zero))
selected.revise{a=one,b=one}
T.ok(exists(binding)); T.ok(not chosenZero(binding))
selected.revise{a=zero}
T.ok(not exists(binding)); T.ok(not chosenZero(binding))
T.group('Continuing validity, maximality and an already selected witness')
-- A common premise can genuinely affect every requested result.
local fans={}
for i=1,256 do fans[i]={'use'..i,C.all(yes,yes,V('common'))} end
local shared=W.track({common=yes},fans)
local affected=shared.revise{common=no}
T.eq(affected.checked,256); T.eq(affected.links,256)
for i=1,256 do assert(D.key(shared.read('use'..i))==D.key(no)) end
T.group('An edit reaching all 256 uses of one common premise')
