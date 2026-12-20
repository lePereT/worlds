local function edge(G,u,v)
  G[u]=G[u] or {}; G[v]=G[v] or {}
  G[u][v]=true
end

-- Iterative Kosaraju, so a long chain does not require a long Lua stack.
local function components(G)
  local back,order,seen={},{},{}
  for v in pairs(G) do back[v]={} end
  for v in pairs(G) do if not seen[v] then
    local stack={{v}}
    seen[v]=true
    while #stack>0 do
      local top=stack[#stack]
      local x=top[1]
      local y=next(G[x],top[2])
      top[2]=y
      if y then
        back[y][x]=true
        if not seen[y] then seen[y]=true; stack[#stack+1]={y} end
      else
        order[#order+1]=x; table.remove(stack)
      end
    end
  end end
  local ids={}
  for i=#order,1,-1 do
    local v=order[i]
    if not ids[v] then
      local work,group,id={v},{},v
      ids[v]=true
      while #work>0 do
        local x=table.remove(work)
        group[#group+1]=x
        if x<id then id=x end
        for y in pairs(back[x]) do
          if not ids[y] then ids[y]=true; work[#work+1]=y end
        end
      end
      for _,x in ipairs(group) do ids[x]=id end
    end
  end
  return ids
end

local A={edge=edge,components=components}

-- Scalar contributions shared by direct reaction and open publication.
local D=require 'worlds.data'
local I={}
local function add(A,B) for k in pairs(B) do A[k]=true end end
local function ancestry(rows,x,set)
  while x and not set[x] do set[x]=true; x=rows[x].home end
end
local function once(A,B)
  for k in pairs(B) do if A[k] then return false end; A[k]=true end
  return true
end

function I.plan(rows,active,decl,children)
  local P={prod={},cons={},part={},support={}}
  for s in pairs(decl) do
    local r=rows[s]
    if r.kind=='S' then
      local S={}
      ancestry(rows,r.home,S)
      for _,p in ipairs(r.scope) do if p[1]=='s' then ancestry(rows,p[2],S) end end
      P.support[s]=S
    end
  end
  for f in pairs(active) do
    local r=assert(rows[f])
    assert(r.kind=='F' and active[f]==true,'invalid active Face')
    P.part[f]=true; ancestry(rows,r.home,P.part)
    for _,s in ipairs(r.inputs) do
      if P.cons[s] then return nil,'double consumption' end
      P.cons[s]=true
    end
    for _,s in ipairs(r.outputs) do
      if P.prod[s] then return nil,'double production' end
      P.prod[s]=true
    end
  end
  for _,b in ipairs(D.array(children)) do
    assert(b.version==4,'native version')
    for k,r in pairs(b.rows) do
      assert(rows[k] and D.key(rows[k])==D.key(r),'port mismatch')
      if not decl[k] then return nil,'missing port' end
    end
    if not once(P.prod,b.prod) then return nil,'double production' end
    if not once(P.cons,b.cons) then return nil,'double consumption' end
    add(P.part,b.part)
  end
  for s,S in pairs(P.support) do
    if P.prod[s] or P.cons[s] then P.part[s]=true; add(P.part,S) end
  end
  return P
end

-- A presentation consists of three finite relations. Strings prefixed
-- ':' are free names, '@' denotes a local binder in its own sort.
local R=require 'worlds.relation'
local Q=R.equation
local J={}
local function free(x) return x:sub(1,1)==':' end
local function link(g,u,v,marks)
  g[u]=g[u] or {}
  g[u][v]=g[u][v] or {}
  add(g[u][v],marks)
end

-- One entrance and one exit. A return must merge every junction.
-- Otherwise replay the introduction counts, saturated at two.
local function reduce(g,need,n,hidden)
  if n<2 then return g,need,n end
  local first,last
  local graph,all,ingress={},{},{}
  for v,d in pairs(need) do graph[v]={}; add(all,d) end
  for u,edges in pairs(g) do for v,s in pairs(edges) do
    if free(u) then
      if first and first~=v then return g,need,n end
      first=v; add(ingress,s)
    elseif free(v) then
      if last and last~=u then return g,need,n end
      last=u
    else A.edge(graph,u,v) end
  end end
  if not first or not last then return g,need,n end
  A.edge(graph,last,first)
  local id=A.components(graph)
  for v in pairs(need) do if id[v]~=id[first] then return g,need,n end end

  local at=J.query(J.facts(g,need))
  local count,size=R.multiplicity(Q.solve(at.term,at.inputs),'m'),1
  -- The first copy already introduces every demand absent at ingress.
  -- Each remaining introduction needs one more copy without that offer.
  local obstruction
  for m in pairs(all) do
    count[m]=(count[m] or 0)-(ingress[m] and 0 or 1)
    assert(count[m]>=0,'unsupported internal offer')
    size=math.max(size,1+count[m])
    -- A hidden mark cannot be offered at an exposed input. At most
    -- one private witness of the need for a return can be observed.
    if hidden(m) then
      all[m]=nil
      if count[m]>0 then obstruction=m end
    end
  end
  if obstruction then all[obstruction]=true end
  local out,needs={},{['@1']=all}
  for u,edges in pairs(g) do if free(u) then link(out,u,'@1',edges[first]) end end
  for v,s in pairs(g[last]) do if free(v) then link(out,'@'..size,v,s) end end
  for i=1,size-1 do
    local offer={}
    for m in pairs(all) do if count[m]<i then offer[m]=true end end
    needs['@'..(i+1)]=all
    link(out,'@'..i,'@'..(i+1),offer)
  end
  return out,needs,size
end

function J.facts(g,need)
  local arc,demand,offer={},{},{}
  for u,edges in pairs(g) do for v,s in pairs(edges) do
    arc[#arc+1]={u=u,v=v}
    for m in pairs(s) do offer[#offer+1]={u=u,v=v,m=m} end
  end end
  for v,s in pairs(need) do for m in pairs(s) do demand[#demand+1]={v=v,m=m} end end
  return {arc=R.new({u='string',v='string'},arc),need=R.new({v='string',m='string'},demand),
    offer=R.new({u='string',v='string',m='string'},offer)}
end

local function import(g,need,facts,node,mark)
  for _,r in pairs(facts.arc.rows) do link(g,node(r.u),node(r.v),{}) end
  for _,r in pairs(facts.offer.rows) do g[node(r.u)][node(r.v)][mark(r.m)]=true end
  for _,r in pairs(facts.need.rows) do
    local v=node(r.v)
    need[v]=need[v] or {}; need[v][mark(r.m)]=true
  end
end
function J.bind(facts,at)
  local g,d={},{}
  local function name(x) return free(x) and ':'..assert(at[x:sub(2)]) or x end
  import(g,d,facts,name,name)
  return J.facts(g,d)
end

function J.build(P,rows,active,children,public)
  local g,need,n,bound={},{},0,0
  for _,f in ipairs(D.names(active)) do
    n=n+1
    local v,r='@'..n,rows[f]
    local d={['']=true}; need[v]=d
    local x=r.home
    while x do d[':'..x]=true; x=rows[x].home end
    for _,s in ipairs(r.outputs) do
      link(g,v,':'..s,{})
      for k in pairs(P.support[s]) do d[':'..k]=true end
    end
    for _,s in ipairs(r.inputs) do
      local marks={['']=true}
      for k in pairs(P.support[s]) do marks[':'..k]=true end
      link(g,':'..s,v,marks)
    end
  end
  for _,b in ipairs(children) do
    local function shift(x,i)
      if x=='' or free(x) then return x end
      return '@'..(tonumber(x:sub(2))+i)
    end
    import(g,need,b.facts,function(x) return shift(x,n) end,function(x) return shift(x,bound) end)
    n=n+b.nodes; bound=bound+b.bound
  end
  if public then
    -- A private consumed Strand has a unique producer. Move its offer
    -- to the resulting direct edge. Terminal outputs leave their demand.
    local bypass={}
    for u,edges in pairs(g) do if not free(u) then
      for v in pairs(edges) do
        if free(v) and not public[v:sub(2)] then bypass[v]=u end
      end
    end end
    for s,u in pairs(bypass) do
      g[u][s]=nil
      for v,marks in pairs(g[s] or {}) do link(g,u,v,marks) end
      g[s]=nil
    end
    -- No exposed input can supply a hidden root (reference closure).
    -- A demanded one makes the publication unsatisfiable, including
    -- after further cuts. Express that with an isolated ground demand.
    for _,marks in pairs(need) do
      for mark in pairs(marks) do
        local x=free(mark) and mark:sub(2)
        if x and not public[x] and rows[x].kind=='M' and not rows[x].home then
          return J.facts({},{['@1']={['']=true}}),1,0
        end
      end
    end
    -- Linking can merge intrinsic classes but cannot split them.
    local function hidden(x) return x~='' and (not free(x) or not public[x:sub(2)]) end
    g,need,n=reduce(g,need,n,hidden)
    local shared=J.shared(J.facts(g,need),hidden)
    bound=0
    local function before(x,y)
      if not free(x) and not free(y) then return tonumber(x:sub(2))<tonumber(y:sub(2)) end
      return x<y
    end
    for _,k in ipairs(D.names(shared,before)) do bound=bound+1; shared[k]='@'..bound end
    local function hide(s)
      local out={}
      for x in pairs(s) do
        if not hidden(x) then out[x]=true elseif shared[x] then out[shared[x]]=true end
      end
      return out
    end
    for v,s in pairs(need) do need[v]=hide(s) end
    for _,edges in pairs(g) do for v,s in pairs(edges) do edges[v]=hide(s) end end
  end
  return J.facts(g,need),n,bound
end
-- Class labels are the least strings in mutual reachability classes.
-- The reference term defines the observation entirely by equations.
-- The specialised implementation need never form a square relation.
local function vertices(facts)
  local graph={}
  for _,r in pairs(facts.arc.rows) do A.edge(graph,r.u,r.v) end
  for _,r in pairs(facts.need.rows) do graph[r.v]=graph[r.v] or {} end
  return graph
end
local function classes(graph,reference)
  if not reference then
    local rows={}
    for v,c in pairs(A.components(graph)) do rows[#rows+1]={v=v,c=c} end
    return R.new({v='string',c='string'},rows)
  end
  local diagonal,order,domain={},{},{}
  for u in pairs(graph) do
    diagonal[#diagonal+1]={u=u,v=u}
    for v in pairs(graph) do
      domain[#domain+1]={u=u,v=v}
      if u<v then order[#order+1]={w=u,c=v} end
    end
  end
  local types={u='string',v='string'}
  local arc=Q.var('arc')
  local step=Q.cut({Q.rename(Q.var('path'),{v='w'}),Q.rename(arc,{u='w'})},{'u','v'})
  local reach=Q.mu('path',R.new(types,domain),Q.union(R.new(types,diagonal),step))
  local p=Q.var('reach')
  local mutual=Q.cut({Q.rename(p,{u='c'}),Q.rename(p,{u='v',v='c'})},{'v','c'})
  local same=Q.var('same')
  local smaller=Q.cut({same,Q.rename(same,{c='w'}),R.new({w='string',c='string'},order)},{'v','c'})
  return Q.let('reach',reach,Q.let('same',mutual,Q.minus(same,smaller)))
end

-- A support offer is internal precisely when both endpoints have the
-- same class. Take the difference on the complete tuple before pooling.
local V=Q.var
local internal=Q.cut({V('offer'),V('class'),Q.rename(V('class'),{v='u'})},{'u','v','m'})
local entering=Q.minus(V('offer'),internal)
local function pool(t) return Q.cut({t,V('class')},{'c','m'}) end
local introductions=Q.minus(pool(V('need')),pool(entering))

-- The free inputs are the actual assembled facts. The caller does
-- not supply reachability, equivalence classes or introduction flags.
function J.query(facts,reference,body)
  local term=Q.let('class',classes(vertices(facts),reference),D.copy(body or introductions))
  return {term=term,inputs=facts}
end

-- A hidden mark matters only if distinct intrinsic classes demand it.
function J.shared(facts,hidden)
  local at=J.query(facts,false,Q.repeated(pool(V('need')),'m'))
  local shared={}
  for _,r in pairs(Q.solve(at.term,at.inputs).rows) do
    if hidden(r.m) then shared[r.m]=true end
  end
  return shared
end

-- The antecedent is one additional class. Its reserved label cannot
-- coincide with a junction or public vertex, even for an empty name.
local function conflicts(known)
  local rows={{c='',m=''}}
  for k in pairs(known) do rows[#rows+1]={c='',m=':'..k} end
  local past=R.new({c='string',m='string'},rows)
  return Q.repeated(Q.union(V('introduced'),past),'m')
end
function J.law(facts,known,reference)
  local ok=Q.minus(R.new({},{{}}),Q.cut({conflicts(known)},{}))
  return J.query(facts,reference,Q.let('introduced',introductions,ok))
end
-- Evaluate the same difference and repeated-key test by indexing on
-- class and mark. No joined rows are needed for a closed encounter.
local function pooled(facts,known)
  local id=A.components(vertices(facts))
  local inherited,source,new={},{},{}
  for _,r in pairs(facts.offer.rows) do
    local c=id[r.v]
    if c~=id[r.u] then
      inherited[c]=inherited[c] or {}
      inherited[c][r.m]=true
    end
  end
  local conflict=false
  for _,r in pairs(facts.need.rows) do
    local c,m=id[r.v],r.m
    if not (inherited[c] and inherited[c][m]) then
      if m=='' then return nil,'ungrounded' end
      if source[m] and source[m]~=c then conflict=true end
      source[m]=c
      if free(m) then
        local k=m:sub(2)
        if known[k] then conflict=true end
        new[k]=true
      end
    end
  end
  if conflict then return nil,'introduction' end
  return new
end
function J.close(facts,known,reference)
  if not reference then return pooled(facts,known) end
  local at=J.query(facts,reference)
  local intro=Q.solve(at.term,at.inputs)
  local bad=Q.solve(conflicts(known),{introduced=intro})
  if bad.rows[D.key{m=''}] then return nil,'ungrounded' end
  if next(bad.rows) then return nil,'introduction' end
  local new={}
  for _,r in pairs(intro.rows) do if free(r.m) then new[r.m:sub(2)]=true end end
  return new
end
J.graph,J.incidence=A,I
return J
