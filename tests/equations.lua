-- One term includes guarded factors, two independently published wide
-- reactions, recursive continuation and an exact replacement claim.
local T,W,D=require 'tests.check',require 'worlds',require 'worlds.data'
local Q,R,N,G=W.equation,W.relation,require('worlds.geometry').surface,W.geometry
local yes,no=R.new({},{{}}),R.new({},{})
local function guarded(n,ground,reference,spent)
  local input,output={},{}
  local rows={home=G.M()}
  local keep={}
  for i=1,n do
    local x,y='x'..i,'y'..i
    rows[x]=G.S('home'); rows[y]=G.S('home')
    input[i]=x; output[i]=y
    keep[#keep+1]=x; keep[#keep+1]=y
  end
  rows.first=G.F('home',input,output)
  local a=assert(N.publish(rows,{first=true},keep))
  rows.first=nil
  local before={known={home=true},old={}}
  if ground then
    rows.feed=G.S('home')
    before.old.feed=spent and 3 or 2
    keep[#keep+1]='feed'; output[#output+1]='feed'
  end
  rows.second=G.F('home',output,input)
  local b=assert(N.publish(rows,{second=true},keep))
  rows.second=nil
  local opts={children={a,b},reference=reference}
  local term=G.condition(rows,before,{},nil,opts)
  local allowed=ground and not spent
  T.eq(Q.solve(term),allowed and yes or no)
  T.eq(not not G.react(rows,before,{},nil,opts),allowed)
  return term
end

local sig={mode='boolean',x='string'}
local all={{mode=false,x='a'},{mode=false,x='b'},{mode=true,x='a'},{mode=true,x='b'}}
local top=R.new(sig,all)
local expected=R.new(sig,{all[3],all[4]})
local function programme(n,ground,reference,spent)
  local step={x='string',y='string'}
  local select=R.new({mode='boolean',request='integer'},
      {{mode=false,request=0},{mode=true,request=1}})
  local back=R.new(step,{{x='b',y='a'}})
  local forward=R.new({mode='boolean',x='string',y='string'},
      {{mode=false,x='a',y='b'},{mode=true,x='a',y='b'}})
  local eligible=Q.cut({select,R.new({request='integer'},{{request=1}}),
    guarded(n,ground,reference,spent),back},{'mode','x','y'})
  local edges=Q.union(forward,eligible)
  local pre=Q.cut({Q.var('step'),Q.rename(Q.var('again'),{x='y'})},{'mode','x'})
  return {term=Q.let('step',edges,Q.nu('again',top,pre)),inputs={},observer='sustained'}
end
for _,n in ipairs{4,64,256} do
  local good=programme(n,true,false,false)
  local use=assert(require("tests.equality")(good,expected))
  T.eq(use(good),expected)
  local altered=D.copy(good); altered.observer='immediate'
  T.ok(not use(altered))
  for _,revision in ipairs{programme(n,false,false,false),programme(n,true,false,true)} do
    T.ok(not use(revision))
    T.eq(Q.solve(revision.term),R.new(sig,{}))
    local result,why,bad=require("tests.equality")(revision,expected)
    T.eq(result,nil); T.eq(why,'gain'); T.ok(bad.mode)
  end
  local result,why,bad=require("tests.equality")(good,R.new(sig,{}))
  T.eq(result,nil); T.eq(why,'loss'); T.ok(bad.mode)
  local q=W.form{good.term}:at(W.receiver{}, {observe={'mode','x'}})
  T.eq(W.continue(q.ref,assert(W.establish(q))),expected)
end
for _,g in ipairs{true,false} do
  local small=programme(4,g,true,false)
  T.eq(Q.solve(small.term),g and expected or R.new(sig,{}))
end
T.group('Grounded cooperation, joint witness, recursion, proof and revision')

-- Strictly typed domains and exact scope under duals.
local v=Q.var('v')
T.eq(Q.solve(Q.mu('v',yes,v)),no)
T.eq(Q.solve(Q.nu('v',yes,v)),yes)
T.eq(Q.solve(Q.minus(yes,Q.mu('v',yes,v))),yes)
T.eq(Q.solve(Q.mu('v',yes,Q.minus(yes,Q.minus(yes,v)))),no)
T.rejects(function() Q.solve(Q.mu('v',yes,Q.minus(yes,v))) end)
T.rejects(function() Q.solve(Q.mu('v',yes,Q.nu('w',v,yes))) end)
T.rejects(function() Q.solve(Q.nu('v',yes,Q.let('x',v,Q.var('x')))) end)
T.rejects(function() Q.solve(Q.mu('v',no,yes)) end)
T.eq(Q.solve(Q.mu('v',yes,Q.nu('v',yes,v))),yes)
T.eq(Q.solve(Q.let('class',no,Q.union(guarded(4,true,false,false),Q.var('class')))),yes)
T.eq(Q.solve(Q.let('v',yes,Q.cut({Q.mu('v',yes,v),v},{}))),no)
T.rejects(function() Q.solve(Q.mu('v',yes,Q.minus(Q.nu('v',yes,v),v))) end)
T.rejects(function() Q.solve(Q.rename(top,{x='mode'})) end)
T.rejects(function() Q.solve(Q.union(top,no)) end)
T.rejects(function() Q.solve(v) end)
T.group('Empty headings, exact domain and polarity checks')
