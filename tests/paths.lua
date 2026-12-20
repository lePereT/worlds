-- A region exports only directed port reachability. Class equivalence
-- flows back down. Vertex names are exact, globally bound occurrences.
local graph=require('worlds.support').graph
local edge,components=graph.edge,graph.components
local function paths(G,ports)
  local out={}
  for start in pairs(ports) do
    local seen,work={[start]=true},{start}
    out[start]={}
    while #work>0 do
      local u=table.remove(work)
      for v in pairs(G[u]) do if not seen[v] then
        seen[v]=true
        if ports[v] then out[start][v]=true else work[#work+1]=v end
      end end
    end
  end
  return out
end



return function(rows,active,flat,memo)
  local root,regions,total={}, {}, {}
  local stats={ports=0,arcs=0}
  local function region(k)
    if not regions[k] then regions[k]={graph={},uses={},ports={},children={}} end
    return regions[k]
  end
  if not flat then
    for k,r in pairs(rows) do if r.kind=='M' then
      region(r.home or root).children[k]=region(k)
    end end
  end
  for f in pairs(active) do
    local r=rows[f]
    local m=region(flat and root or r.home)
    m.graph[f]={}
    local function incidence(s,u,v)
      total[s]=(total[s] or 0)+1
      m.uses[s]=(m.uses[s] or 0)+1
      edge(m.graph,u,v)
    end
    for _,s in ipairs(r.inputs) do incidence(s,s,f) end
    for _,s in ipairs(r.outputs) do incidence(s,f,s) end
  end
  local function up(m)
    for _,child in pairs(m.children) do
      up(child)
      local function build() return paths(child.graph,child.ports) end
      local links=memo and memo({'paths',child.graph,child.ports},build) or build()
      for x,arcs in pairs(links) do
        m.uses[x]=(m.uses[x] or 0)+child.uses[x]
        m.graph[x]=m.graph[x] or {}
        for y in pairs(arcs) do
          edge(m.graph,x,y); stats.arcs=stats.arcs+1
        end
      end
    end
    for x,n in pairs(m.uses) do
      if n<total[x] then m.ports[x]=true; stats.ports=stats.ports+1 end
    end
  end
  local classes={}
  local function down(m,parent)
    local feedback={}
    for x in pairs(m.ports) do feedback[x]=assert(parent[x]) end
    local first,names={},{}
    for v,c in pairs(feedback) do
      first[c]=first[c] or v
      edge(m.graph,v,first[c]); edge(m.graph,first[c],v)
    end
    local ids=components(m.graph)
    for v,c in pairs(feedback) do
      assert(not names[ids[v]] or names[ids[v]]==c)
      names[ids[v]]=c
    end
    for v,c in pairs(ids) do names[c]=names[c] or {}; ids[v]=names[c] end
    for k,id in pairs(ids) do classes[k]=id end
    for _,child in pairs(m.children) do down(child,ids) end
  end
  up(region(root)); down(region(root),{})
  return classes,stats
end
