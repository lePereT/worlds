-- Derived equations only. Keep the entire obligation key until all
-- candidate reasons and their shared parameters have met.
local D,Q,R=require 'worlds.data',require 'worlds.equation',require 'worlds.relation'
local C={}
function C.gap(need,offer,key)
  return Q.minus(need,Q.cut({offer},key or D.names(need.types)))
end
function C.all(scope,need,offer,keep,key)
  return Q.minus(scope,Q.cut({C.gap(need,offer,key)},keep or D.names(scope.types)))
end

-- A block has nodes (...,v), obligations (...,v,a), enabled reasons
-- (...,v,a,r), required premises (...,v,a,r,p). Extra columns index
-- independent circumstances and survive every projection.
local function check(b)
  local h=D.copy(b.nodes.types)
  assert(h.v and not (h.a or h.r or h.p),'reserved coordinate')
  h.a=assert(b.need.types.a,'missing obligation')
  assert(D.key(b.need.types)==D.key(h),'obligation heading')
  h.r=assert(b.offer.types.r,'missing reason')
  assert(D.key(b.offer.types)==D.key(h),'reason heading')
  h.p=h.v
  assert(D.key(b.use.types)==D.key(h),'premise heading')
end

-- A reason is available iff every one of its premises holds.
-- A node holds iff every obligation has an available reason.
function C.reasons(b,z)
  check(b)
  local typed=Q.union(z,R.new(b.nodes.types,{}))
  local supplied=Q.cut({b.use,Q.rename(typed,{v='p'})},D.names(b.use.types))
  return C.all(b.offer,b.use,supplied)
end
function C.step(b,z)
  return C.all(b.nodes,b.need,C.reasons(b,z))
end
local function fixed(kind,scope,body)
  assert(kind=='mu' or kind=='nu','unknown fixed point')
  return Q[kind]('Z',scope,body)
end
function C.block(kind,b)
  return fixed(kind,b.nodes,C.step(b,Q.var('Z')))
end

-- Restrict sources, never their targets. A premise outside a fragment
-- is still an obligation, and may be supplied by its proved boundary.
local function restrict(b,scope)
  local function localRows(r) return R.cut({scope,r},D.names(r.types)) end
  return {nodes=scope,need=localRows(b.need),offer=localRows(b.offer),use=localRows(b.use)}
end

-- Even a wrong or stale hint is safe. Re-establish its positive part by
-- the declared extremum, and its negative part by the dual extremum.
function C.repair(kind,b,hint)
  check(b)
  local u,z=b.nodes,Q.var('Z')
  local outside=Q.solve(Q.minus(u,hint))
  local inside=Q.solve(Q.minus(u,outside))
  local yes=Q.solve(fixed(kind,inside,C.step(restrict(b,inside),z)))
  local dual=Q.minus(outside,C.step(restrict(b,outside),Q.minus(u,z)))
  local no=Q.solve(fixed(kind=='mu' and 'nu' or 'mu',outside,dual))
  local open=Q.solve(Q.minus(Q.minus(u,yes),no))
  local rest=C.step(restrict(b,open),Q.union(yes,z))
  local result=Q.solve(Q.union(yes,fixed(kind,open,rest)))
  return result,{inside=yes,outside=no,open=open}
end
return C
