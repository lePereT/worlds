local D=require 'worlds.data'
local R,J=require 'worlds.relation',require 'worlds.support'
local Q,I=R.equation,J.incidence
local G={}
function G.M(home) return {kind='M',home=home} end
function G.P(home) return {kind='P',home=home} end
function G.S(home,scope) return {kind='S',home=home,scope=scope==nil and {} or scope} end
function G.F(home,inputs,outputs) return {kind='F',home=home,inputs=inputs,outputs=outputs} end
local function add(A,B) for x in pairs(B) do A[x]=true end end
local function closed(A,B) for k in pairs(A) do if not B[k] then return false end end return true end
-- Return the intrinsic dependency graph. Validate even disconnected rows.
local function validate(rows,missing)
  local deps,done={},{}
  for k,r in pairs(rows) do
    local t=r.kind
    assert(type(k)=='string' and (t=='P' or t=='S' or t=='M' or t=='F'),'invalid identity')
    local links={}
    deps[k]=links
    local function ref(x,sort)
      assert(type(x)=='string','invalid reference name')
      if missing and not rows[x] then
        missing[x]=true
      else
        assert(rows[x] and (not sort or rows[x].kind==sort),'invalid reference')
      end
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
    while x and rows[x] and not done[x] do
      assert(not seen[x],'home cycle')
      seen[x]=true; x=rows[x].home
    end
    add(done,seen)
  end
  return deps
end
-- Missing declarations are outstanding only while formation is open.
function G.open(w)
  local missing={}
  validate(w.rows,missing)
  local function need(k) if not w.rows[k] then missing[k]=true end end
  for k in pairs(w.active) do need(k) end
  for k in pairs(w.guard) do need(k) end
  for _,r in pairs(w.read) do need(r[2]) end
  return D.names(missing)[1]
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
  assert(not options.flat,'unknown reaction option')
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
  assert(not options.flat,'unknown reaction option')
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

-- Publication binds junction and support variables without guessing
-- exterior feedback. No private carrier declarations are transmitted.
local N={}
function N.publish(rows,active,expose,children,limit)
  children=children or {}
  local public=G.interface(rows,expose)
  local P,why=I.plan(rows,active,rows,children)
  if not P then return nil,why end
  local b={version=4,rows={},ports={},cons={},prod={},part={}}
  for k in pairs(public) do
    assert(rows[k].kind~='F','Face identities must remain private')
    b.rows[k]=D.copy(rows[k])
    if rows[k].kind=='S' then b.ports[#b.ports+1]=k end
    b.cons[k],b.prod[k],b.part[k]=P.cons[k],P.prod[k],P.part[k]
  end
  table.sort(b.ports)
  for k in pairs(P.cons) do
    if not P.prod[k] and not public[k] then return nil,'private input needs a port' end
  end
  b.facts,b.nodes,b.bound=J.build(P,rows,active,children,public)
  if limit then
    assert(math.type(limit)=='integer' and limit>=0,'fact limit')
    for _,r in pairs(b.facts) do for _ in pairs(r.rows) do
      if limit==0 then return nil,'incomplete' end
      limit=limit-1
    end end
  end
  return b
end

function N.bind(b,at,rigid)
  assert(b.version==4,'native version')
  local used={}
  for x in pairs(b.rows) do
    local name=assert(at[x],'unbound port')
    assert(not used[name],'alias requires a new publication')
    used[name]=true
  end
  local function rename(set)
    local out={}
    for k in pairs(set) do out[assert(at[k])]=true end
    return out
  end
  local ports={}
  for i,x in ipairs(b.ports) do ports[i]=at[x] end
  table.sort(ports)
  return {version=4,rows=G.bind(b.rows,at,rigid),ports=ports,prod=rename(b.prod),
    cons=rename(b.cons),part=rename(b.part),nodes=b.nodes,bound=b.bound,facts=J.bind(b.facts,at)}
end

-- One joint choice drives activity, guards, children and readings.
function G.observe(w,observe,options)
  options=options or {}
  local rows=w.rows
  local expose,required,inputs,types={},{},{},{}
  local factors=D.array(w.factors or {})
  for _,f in ipairs(factors) do
    for k,t in pairs(f.types) do inputs[k]=t end
  end
  local function retain(k)
    if inputs[k] then required[k]=true end
  end
  if not observe then
    local all=D.copy(inputs)
    for name in pairs(w.read or {}) do all[name]=true end
    observe=D.names(all)
  end
  for _,k in ipairs(observe) do retain(k) end
  local function driver(v)
    if type(v)~='boolean' then
      assert(inputs[v]=='boolean','undeclared driver')
      retain(v)
    end
  end
  local function drivers(map,face)
    for x,v in pairs(map or {}) do
      assert(rows[x] and (not face or rows[x].kind=='F'),'invalid driver')
      driver(v)
    end
  end
  drivers(w.guard); drivers(w.active,true)
  for _,entry in ipairs(D.array(w.children or {})) do
    for k in pairs(entry) do assert(k=='surface' or k=='guard','unknown child field') end
    if entry.guard~=nil then driver(entry.guard) end
    assert(entry.surface.version==4,'native version')
    for k,r in pairs(entry.surface.rows) do
      assert(rows[k] and D.key(rows[k])==D.key(r),'port mismatch')
    end
  end
  for name,p in pairs(w.read or {}) do
    assert(#D.array(p)==2,'invalid observation')
    local field,x=p[1],p[2]
    local t=assert(rows[x],'unknown reading').kind
    assert(field=='declared' or field=='part' or (field=='old' and t=='S') or
      ((field=='known' or field=='introduced') and (t=='M' or t=='P')),'invalid reading')
    types[name]=field=='old' and 'integer' or 'boolean'
    expose[#expose+1]=x
    retain(name)
  end
  local interface=G.interface(rows,expose)
  local keys={}
  for k in pairs(required) do
    keys[#keys+1]=k
    assert(not types[k] or types[k]==inputs[k],'incompatible reading')
    types[k]=inputs[k]
  end
  if not next(rows) then
    G.validate(rows,w.before)
    return R.cut(R.project(factors,observe,options.memo),observe,options.memo),interface
  end
  local choices=R.cut(R.project(factors,keys,options.memo),keys,options.memo)
  if not next(choices.rows) then G.validate(rows,w.before) end
  local answers={}
  for _,row in pairs(choices.rows) do
    local function enabled(v)
      if type(v)=='boolean' then return v end
      return row[v]
    end
    local decl,act={},{}
    for x in pairs(rows) do
      if not w.guard or w.guard[x]==nil or enabled(w.guard[x]) then decl[x]=true end
      if w.active and enabled(w.active[x]) then act[x]=true end
    end
    local children={}
    for _,entry in ipairs(w.children or {}) do
      if entry.guard==nil or enabled(entry.guard) then children[#children+1]=entry.surface end
    end
    local function build()
      local result=G.react(rows,w.before,act,decl,{children=children,reference=options.reference})
      return result or false
    end
    local result
    if options.memo then
      result=options.memo({'reaction',rows,w.before,act,decl,children,not not options.reference},build)
    else result=build() end
    if result then
      local a,ok=D.copy(row),true
      for name,p in pairs(w.read or {}) do
        local v=result[p[1]][p[2]]
        if v==nil then v=p[1]=='old' and 0 or false end
        if a[name]~=nil and a[name]~=v then ok=false end
        a[name]=v
      end
      if ok then answers[#answers+1]=a end
    end
  end
  return R.cut({R.new(types,answers)},observe,options.memo),interface
end

G.surface=N
return G
