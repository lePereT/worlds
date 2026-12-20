-- Tiny deterministic finite graph support shared by Package identity and Judge.
local M={}

local function copy(xs)
  local out={}
  for i,x in ipairs(xs or {}) do out[i]=x end
  return out
end

function M.components(nodes,neighbours)
  local index,low,stack,on_stack={},{},{},{}
  local next_index,groups,which=0,{},{}
  local function visit(value)
    next_index=next_index+1
    index[value]=next_index low[value]=next_index
    stack[#stack+1]=value on_stack[value]=true
    local ns=copy(neighbours(value) or {})
    table.sort(ns)
    for _,other in ipairs(ns) do
      if not index[other] then
        visit(other)
        if low[other]<low[value] then low[value]=low[other] end
      elseif on_stack[other] and index[other]<low[value] then
        low[value]=index[other]
      end
    end
    if low[value]==index[value] then
      local group={}
      while true do
        local item=table.remove(stack)
        on_stack[item]=nil group[#group+1]=item
        if item==value then break end
      end
      table.sort(group)
      groups[#groups+1]=group
      for _,item in ipairs(group) do which[item]=#groups end
    end
  end
  local ordered=copy(nodes)
  table.sort(ordered)
  for _,node in ipairs(ordered) do if not index[node] then visit(node) end end
  return groups,which
end

function M.factorial_limit(n,limit)
  local result=1
  for i=2,n do
    result=result*i
    if result>limit then return result end
  end
  return result
end

function M.permutations(values,visit)
  local row,used={},{}
  local function build()
    if #row==#values then visit(copy(row)) return end
    for i,value in ipairs(values) do
      if not used[i] then
        used[i]=true row[#row+1]=value
        build()
        row[#row]=nil used[i]=nil
      end
    end
  end
  build()
end

function M.reachable(start,neighbours)
  local seen,out={},{}
  local function visit(x)
    if seen[x] then return end
    seen[x]=true out[#out+1]=x
    local ns=copy(neighbours(x) or {})
    table.sort(ns)
    for _,y in ipairs(ns) do visit(y) end
  end
  visit(start)
  table.sort(out)
  return out
end

return M
