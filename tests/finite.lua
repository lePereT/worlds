-- Finite predicates over one tagged position space. All syntax is data.
local D=require 'worlds.data'
local Q,R=require('worlds').equation,require 'worlds.relation'
local L = {}
local function selectSet(U, test)
  local out = {}
  for x in pairs(U) do if test(x) then out[x]=true end end
  return out
end
local function subset(X,Y)
  for x in pairs(X) do if not Y[x] then return false end end
  return true
end
local function same(X,Y) return subset(X,Y) and subset(Y,X) end
local function minus(U,A) return selectSet(U,function(x) return not A[x] end) end
local function check(U,A)
  for x,b in pairs(A) do
    assert(type(x)=='string' and U[x] and b==true,'bad position or set')
  end
  return A
end
function L.atom(S) return {'atom',S} end
function L.var(x) return {'var',x} end
function L.neg(A) return {'not',A} end
function L.both(A,B) return {'and',A,B} end
function L.either(A,B) return L.neg(L.both(L.neg(A),L.neg(B))) end
function L.pre(E,A) return {'pre',E,A} end
function L.mu(x,A) return {'mu',x,A} end
function L.nu(x,A) return {'nu',x,A} end

-- Check all syntax before iteration. Polarity is relative to the binder.
local function compile(U,t,param)
  check(U,U)
  local sign={}
  if param then assert(type(param)=='string'); sign[param]=true end
  local function relation(S)
    local rows={}
    for x in pairs(S) do rows[#rows+1]={x=x} end
    return R.new({x='string'},rows)
  end
  local top=relation(U)
  local function lower(e,p)
    local tag,a,b=table.unpack(D.array(e))
    local arity=({atom=2,var=2,['not']=2,['and']=3,pre=3,mu=3,nu=3})[tag]
    assert(arity and #e==arity,'malformed predicate')
    if tag=='atom' then return relation(check(U,a)) end
    if tag=='var' then
      assert(sign[a]==p,'free or negative recursion')
      return Q.var(a)
    end
    if tag=='not' then return Q.minus(top,lower(a,not p)) end
    if tag=='and' then return Q.cut({lower(a,p),lower(b,p)},{'x'}) end
    if tag=='pre' then
      local rows={}
      for x,ys in pairs(a) do
        assert(U[x],'edge source')
        for y in pairs(check(U,ys)) do rows[#rows+1]={x=x,y=y} end
      end
      local arcs=R.new({x='string',y='string'},rows)
      return Q.cut({arcs,Q.rename(lower(b,p),{x='y'})},{'x'})
    end
    assert(type(a)=='string' and sign[a]==nil,'shadowed binder')
    sign[a]=p
    local body=lower(b,p)
    sign[a]=nil
    return Q[tag](a,top,body)
  end
  local term=lower(t,true)
  return function(X)
    local env,answer={},{}
    if param then env[param]=relation(check(U,X)) end
    for _,row in pairs(Q.solve(term,env).rows) do answer[row.x]=true end
    return answer
  end
end
function L.solve(U,t) return compile(U,t)() end

function L.invariant(U,good,E)
  local safe=L.neg(L.pre(E,L.neg(L.var('I'))))
  return L.solve(U,L.nu('I',L.both(L.atom(good),safe)))
end

function L.evidence(U,t,refusal)
  local G=compile(U,t,refusal)
  local function A(X) return G(minus(U,X)) end
  local P=D.fixed({},function(X) return A(A(X)) end,same)
  local upper=A(P)
  return P,minus(U,upper),minus(upper,P)
end

local function image(q,R)
  local Z={}
  for x in pairs(R) do Z[assert(q[x])]=true end
  return Z
end
local function lift(q,S) return selectSet(q,function(x) return S[q[x]] end) end
L.image,L.lift=image,lift
function L.exists(q,B,P,N)
  local X=selectSet(q,function() return true end)
  check(B,B); check(X,P); check(X,N)
  for x in pairs(P) do assert(not N[x],'conflicting evidence') end
  check(B,image(q,X))
  return image(q,P),minus(B,image(q,minus(X,N)))
end

-- Return the first counterexample. Exhaustion of fuel never establishes a law.
local function subsets(U,visit)
  local X={}
  local function visitFrom(k)
    local x=next(U,k)
    if not x then return visit(X) end
    local bad=visitFrom(x)
    if bad then return bad end
    X[x]=true; bad=visitFrom(x); X[x]=nil
    return bad
  end
  return visitFrom(nil)
end
local function spend(budget)
  if budget then
    if budget.left<=0 then return false end
    budget.left=budget.left-1
  end
  return true
end
function L.surface(U,q,t,param,promise,budget)
  -- A successful proof belongs to the checked snapshot.
  U,q,t=D.copy(U),D.copy(q),D.copy(t)
  local F=compile(U,t,param)
  local B=image(q,U)
  check(B,B)
  assert(subset(q,U) and (promise=='selected' or promise=='possible'))
  local function T(S) return image(q,F(lift(q,check(B,S)))) end
  local err=subsets(promise=='selected' and B or U,function(S)
    if not spend(budget) then return 'incomplete' end
    if promise=='selected' then
      if not same(F(lift(q,S)),lift(q,T(S))) then return 'distinguished' end
    elseif not same(image(q,F(S)),T(image(q,S))) then return 'distinguished' end
  end)
  if err then return nil,err end
  return T
end

function L.partition(U,observations,operations,param,budget)
  check(U,U)
  local q={}
  for x in pairs(U) do q[x]='' end
  local function split(R)
    local yes,no=image(q,R),image(q,minus(U,R))
    for k in pairs(yes) do if no[k] then
      for x,v in pairs(q) do q[x]=v..(R[x] and '1' or '0') end
      return true
    end end
  end
  for _,R in ipairs(D.array(observations)) do split(check(U,R)) end
  local steps={}
  for i,t in ipairs(D.array(operations)) do steps[i]=compile(U,t,param) end
  if #steps==0 then return q end
  while true do
    local change=subsets(image(q,U),function(S)
      local X=lift(q,S)
      for _,F in ipairs(steps) do
        if not spend(budget) then return 'incomplete' end
        if split(F(X)) then return true end
      end
    end)
    if not change then return q end
    if change=='incomplete' then return nil,change end
  end
end
return L
