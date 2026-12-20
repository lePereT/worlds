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

return {edge=edge,components=components}
