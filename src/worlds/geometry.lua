local D=require 'worlds.data'
local Q,R=require 'worlds.equation',require 'worlds.relation'
local I,J=require 'worlds.incidence',require 'worlds.junction'
local G={}
function G.M(home) return {kind='M',home=home} end
function G.P(home) return {kind='P',home=home} end
function G.S(home,scope) return {kind='S',home=home,scope=scope==nil and {} or scope} end
function G.F(home,inputs,outputs) return {kind='F',home=home,inputs=inputs,outputs=outputs} end
local function add(A,B) for x in pairs(B) do A[x]=true end end
local function closed(A,B) for k in pairs(A) do if not B[k] then return false end end return true end
-- Return the intrinsic dependency graph. Validate even disconnected rows.
local function validate(rows)
  local deps,done={},{}
  for k,r in pairs(rows) do
    local t=r.kind
    assert(type(k)=='string' and (t=='P' or t=='S' or t=='M' or t=='F'),'invalid identity')
    local links={}
    deps[k]=links
    local function ref(x,sort)
      assert(rows[x] and (not sort or rows[x].kind==sort),'invalid reference')
      links[x]=true
    end
    if r.home~=nil or t~='M' then ref(r.home,'M') end
    if r.refs~=nil then for _,x in ipairs(D.array(r.refs)) do ref(x) end end
    for field in pairs(r) do
      assert(field=='kind' or field=='home' or field=='refs' or
        (t=='S' and field=='scope') or
        (t=='F' and (field=='inputs' or field=='outputs')),'invalid intrinsic field')
    end
    if t=='S' then
      for _,p in ipairs(D.array(r.scope)) do
        assert(#D.array(p)==2 and (p[1]=='s' or p[1]=='r'),'scope')
        ref(p[2],p[1]=='s' and 'P' or nil)
      end
    elseif t=='F' then
      for _,s in ipairs(D.array(r.inputs)) do ref(s,'S') end
      for _,s in ipairs(D.array(r.outputs)) do ref(s,'S') end
    end
  end
  for k in pairs(rows) do
    local seen={}
    local x=k
    while x and not done[x] do
      assert(not seen[x],'home cycle')
      seen[x]=true; x=rows[x].home
    end
    add(done,seen)
  end
  return deps
end
function G.interface(rows,expose)
  local deps,out=validate(rows),{}
  local function visit(k)
    if not out[k] then
      out[k]=true
      for x in pairs(assert(deps[k],'unknown observation')) do visit(x) end
    end
  end
  for _,k in ipairs(D.array(expose)) do visit(k) end
  return out
end

-- Caller supplies a total exact correspondence, including private fresh names.
function G.bind(rows,at,rigid)
  validate(rows)
  local out={}
  for k in pairs(rigid or {}) do
    assert(rows[k] and at[k]==k,'rigid identity')
  end
  for k in pairs(at) do assert(rows[k],'extra binding') end
  for k,r in pairs(rows) do
    local name=assert(at[k],'missing binding')
    local v=D.copy(r)
    if r.home then v.home=at[r.home] end
    for _,p in ipairs(v.scope or {}) do p[2]=at[p[2]] end
    for _,a in ipairs{v.refs or {},v.inputs or {},v.outputs or {}} do
      for i,x in ipairs(a) do a[i]=at[x] end
    end
    assert(not out[name] or D.key(v)==D.key(out[name]),'incompatible port')
    out[name]=v
  end
  validate(out)
  return out
end

-- Close explicit equations under ordered incidence. Choosing the rigid
-- representative first makes distinct anchors impossible to conflate.
function G.identify(rows,equations,rigid)
  validate(rows)
  rigid=rigid or {}
  local parent={}
  local function find(x)
    assert(rows[x],'unknown identity')
    while parent[x] do
      parent[x]=parent[parent[x]] or parent[x]
      x=parent[x]
    end
    return x
  end
  local todo=D.copy(D.array(equations))
  local function pair(a,b)
    if a or b then
      assert(a and b,'incompatible shape')
      todo[#todo+1]={a,b}
    end
  end
  while #todo>0 do
    local e=table.remove(todo)
    assert(#D.array(e)==2,'expected equation')
    local x,y=find(e[1]),find(e[2])
    if x~=y then
      if rigid[y] or (not rigid[x] and y<x) then x,y=y,x end
      assert(not rigid[y],'distinct anchors')
      local a,b=rows[x],rows[y]
      assert(a.kind==b.kind,'different carriers')
      parent[y]=x
      pair(a.home,b.home)
      for _,field in ipairs{'refs','inputs','outputs','scope'} do
        local u,v=a[field] or {},b[field] or {}
        assert(#u==#v,'incompatible arity')
        for i,t in ipairs(u) do
          if field=='scope' then pair(t[2],v[i][2]) else pair(t,v[i]) end
        end
      end
    end
  end
  local at={}
  for k in pairs(rows) do at[k]=find(k) end
  return G.bind(rows,at,rigid),at
end

local function antecedent(rows,before,deps)
  local old,K=before.old or {},before.known or {}
  local exists=before.declared or {}
  local function check(S,role)
    for k,b in pairs(S) do
      local t=assert(rows[k],'unknown identity').kind
      assert(b==true and (not role or role:find(t,1,true)),'mistyped reading')
    end
  end
  check(K,'MP'); check(exists)
  for s,o in pairs(old) do
    assert(rows[s] and rows[s].kind=='S' and math.type(o)=='integer' and o>=0 and o<=3,'old')
    assert(not before.declared or exists[s],'old outside antecedent')
  end
  for k,shape in pairs(before.binding or {}) do
    assert(exists[k] and D.key(rows[k])==shape,'changed existing identity')
  end
  if before.declared then
    assert(closed(K,exists),'known outside antecedent')
    for k in pairs(exists) do
      assert(closed(deps[k],exists) and (rows[k].kind~='S' or old[k]~=nil),'incomplete antecedent')
    end
  end
  return old,K,exists,check
end
function G.validate(rows,before)
  antecedent(rows,before,validate(rows))
end

-- old[x] = 0,1,2,3 for an existing Strand. Omission means a new slot.
-- Invalid presentations raise. A well-formed but impossible encounter returns nil.
local function prepare(rows,before,active,decl,children)
  local deps=validate(rows)
  local old,K,exists,check=antecedent(rows,before,deps)
  if not decl then decl={}; add(decl,rows) end
  check(active,'F'); check(decl)
  for k in pairs(decl) do if not closed(deps[k],decl) then return nil,'declaration' end end
  if not (closed(old,decl) and closed(K,decl) and closed(exists,decl) and closed(active,decl)) then
    return nil,'missing declaration'
  end
  for k in pairs(K) do
    if rows[k].home and not K[rows[k].home] then return nil,'known ancestry' end
  end
  local P,why=I.plan(rows,active,decl,children)
  if not P then return nil,why end
  local after,part={},P.part
  for s,S in pairs(P.support) do
    local o=old[s] or 0
    if o>=2 and not closed(S,K) then return nil,'unknown old support' end
    if P.prod[s] and old[s]~=nil and o~=1 then return nil,'production' end
    if P.cons[s] and not P.prod[s] and o~=2 then return nil,'consumption' end
    after[s]=P.cons[s] and 3 or P.prod[s] and 2 or o
    if after[s]==2 then part[s]=true; add(part,S) end
  end
  return P,after,decl,K
end

-- A root is inherited, never introduced. Reserve its mark in the
-- conflict test without making a merely declared root known.
local function reserved(rows,decl,known)
  local marks=D.copy(known)
  for k in pairs(decl) do
    local r=rows[k]
    if r.kind=='M' and not r.home then marks[k]=true end
  end
  return marks
end

-- Lower a fixed encounter to a closed Boolean term. Declaration and
-- occupancy are already determined. Only native obligations remain.
function G.condition(rows,before,active,decl,options)
  options=options or {}
  assert(not options.flat,'expanded comparison moved to tests.scalar')
  local children=options.children or {}
  local P,after,extent,known=prepare(rows,before,active,decl,children)
  if not P then return R.new({},{}) end
  local facts=J.build(P,rows,active,children)
  local at=J.law(facts,reserved(rows,extent,known),options.reference)
  local term=at.term
  for _,k in ipairs{'arc','need','offer'} do term=Q.let(k,at.inputs[k],term) end
  return term
end

function G.react(rows,before,active,decl,options)
  options=options or {}
  assert(not options.flat,'expanded comparison moved to tests.scalar')
  local children=options.children or {}
  local P,after,extent,K=prepare(rows,before,active,decl,children)
  if not P then return nil,after end
  local facts,n=J.build(P,rows,active,children)
  local created,reason=J.close(facts,reserved(rows,extent,K),options.reference)
  if not created then return nil,reason end
  local stats={nodes=n,ports=0,arcs=0}
  for _ in pairs(P.support) do stats.ports=stats.ports+1 end
  for _ in pairs(facts.arc.rows) do stats.arcs=stats.arcs+1 end
  local known=D.copy(K)
  add(known,created)
  local binding={}
  for k in pairs(extent) do binding[k]=D.key(rows[k]) end
  return {old=after,known=known,declared=D.copy(extent),part=P.part,introduced=created,binding=binding},stats
end
-- Closed temporal cut. The caller must exclude future access to every
-- discarded identity, including indirect aliases of retired positions.
function G.boundary(rows,after,keep)
  G.validate(rows,after)
  local b={old={},known={},declared=G.interface(rows,keep),binding={}}
  local result,count={},0
  for k in pairs(b.declared) do
    assert(after.declared[k] and after.binding[k],'outside committed extent')
    result[k],count=D.copy(rows[k]),count+1
    b.old[k],b.known[k],b.binding[k]=after.old[k],after.known[k],after.binding[k]
  end
  return result,b,count
end
return G
