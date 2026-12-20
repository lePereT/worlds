-- Direct §2 oracle on valid, fully declared, expanded fixtures.
-- No call to the incidence planner, junction equations or state update.
local D,A=require 'worlds.data',require('worlds.support').graph
local function add(to,from) for x in pairs(from) do to[x]=true end end
return function(rows,before,active)
  local old,K=before.old or {},before.known or {}
  local z={known=D.copy(K),part={},introduced={},declared={},old={},binding={}}
  local prod,cons,support,graph={},{},{},{}
  local function include(t,x)
    while x do t[x]=true; x=rows[x].home end
  end
  for k in pairs(K) do if rows[k].home and not K[rows[k].home] then return nil end end
  for f in pairs(active) do
    include(z.part,f); graph[f]={}
    for _,x in ipairs(rows[f].inputs) do
      if cons[x] then return nil end
      cons[x]=f; A.edge(graph,x,f)
    end
    for _,x in ipairs(rows[f].outputs) do
      if prod[x] then return nil end
      prod[x]=f; A.edge(graph,f,x)
    end
  end
  for k,r in pairs(rows) do
    z.declared[k]=true; z.binding[k]=D.key(r)
    if r.kind=='S' then
      local S={}
      include(S,r.home)
      for _,p in ipairs(r.scope) do if p[1]=='s' then include(S,p[2]) end end
      local o=old[k] or 0
      if o>=2 then for x in pairs(S) do if not K[x] then return nil end end end
      if prod[k] then
        if old[k]~=nil and o~=1 then return nil end
        o=2
      end
      if cons[k] then
        if o~=2 then return nil end
        o=3
      end
      z.old[k]=o
      if cons[k] or o==2 then z.part[k]=true; add(z.part,S) end
      S[0]=true; support[k]=S
    end
  end
  local groups,id={},A.components(graph)
  for f in pairs(active) do
    local c=id[f]
    local v=groups[c] or {need={[0]=true},inherit={}}
    groups[c]=v
    include(v.need,rows[f].home)
    for _,s in ipairs(rows[f].outputs) do add(v.need,support[s]) end
    for _,s in ipairs(rows[f].inputs) do
      if id[s]~=c then add(v.inherit,support[s]) end
    end
  end
  for _,v in pairs(groups) do
    for k in pairs(v.need) do if not v.inherit[k] then
      if k==0 then return nil,'ungrounded' end
      if z.known[k] or (rows[k].kind=='M' and not rows[k].home) then return nil,'introduction' end
      z.known[k]=true; z.introduced[k]=true
    end end
  end
  return z
end
