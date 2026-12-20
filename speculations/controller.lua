-- Bounded completed-round services as finite relational factors.
local W=require 'worlds'
local R,Q=W.relation,W.equation
local function names(map)
  local result={}
  for k in pairs(map) do result[#result+1]=k end
  table.sort(result)
  return result
end
local function array(a)
  local n=0
  for i in pairs(a) do assert(math.type(i)=='integer' and i>0 and i<=#a); n=n+1 end
  assert(n==#a)
  return a
end

return function(task,k,limit)
  assert(limit==nil or math.type(limit)=='integer' and limit>=0,'invalid limit')
  assert(math.type(k)=='integer' and k>0,'state bound')
  for f in pairs(task) do assert(f=='start' or f=='moves','unknown controller field') end
  local start,moves=task.start,task.moves
  local actions,seen,slots={},{},{}
  for s=1,k do slots[s]=s end
  assert(next(start) and next(moves),'empty service')
  for x,requests in pairs(moves) do
    assert(type(x)=='string','state name')
    for u,choices in pairs(requests) do
      assert(type(u)=='string','request name')
      actions[u],seen[u]=actions[u] or {},seen[u] or {}
      for a,outcomes in pairs(choices) do
        assert(type(a)=='string' and #array(outcomes)>0,'action needs completion')
        actions[u][a]=true
        for _,pair in ipairs(outcomes) do
          assert(#array(pair)==2 and type(pair[1])=='string' and moves[pair[2]],'outcome')
          seen[u][pair[1]]=true
        end
      end
    end
  end
  assert(next(actions),'missing request alphabet')
  local plan,domains={},{}
  local function variable(t,domain)
    local key=tostring(#plan+1)
    local rows={}
    for _,v in ipairs(domain) do rows[#rows+1]={[key]=v} end
    domains[key]=R.new({[key]=t},rows)
    plan[#plan+1]=domains[key]
    return key
  end
  -- Exclude a single partial assignment, using the declared domains.
  local function forbid(bad)
    local fs={}
    for name in pairs(bad) do fs[#fs+1]=domains[name] end
    local all=R.cut(fs,names(bad))
    plan[#plan+1]=Q.solve(Q.minus(all,R.new(all.types,{bad})))
  end
  local initial,reply,update,cell={},{},{},{}
  for s=1,k do
    reply[s],update[s],cell[s]={},{},{}
    for _,x in ipairs(names(moves)) do cell[s][x]=variable('boolean',{false,true}) end
    for _,u in ipairs(names(actions)) do
      local menu=actions[u]
      reply[s][u]=variable('string',names(menu))
      update[s][u]={}
      for _,o in ipairs(names(seen[u])) do update[s][u][o]=variable('integer',slots) end
    end
  end
  for _,f in ipairs(names(start)) do
    local states=start[f]
    assert(type(f)=='string' and #array(states)>0,'formation view')
    initial[f]=variable('integer',slots)
    for _,x in ipairs(states) do for s=1,k do
      forbid{[initial[f]]=s,[assert(cell[s][x],'unknown initial state')]=false}
    end end
  end
  for s=1,k do for _,x in ipairs(names(moves)) do
    local requests=moves[x]
    local here=cell[s][x]
    for _,u in ipairs(names(actions)) do
      local choices=assert(requests[u],'missing request')
      local decision=reply[s][u]
      for _,a in ipairs(names(actions[u])) do
        if not choices[a] then forbid{[here]=true,[decision]=a}
        else for _,outcome in ipairs(choices[a]) do
          local nextSlot=update[s][u][outcome[1]]
          for t=1,k do
            local there=cell[t][outcome[2]]
            if there~=here then
              forbid{[here]=true,[decision]=a,[nextSlot]=t,[there]=false}
            end
          end
        end end
      end
    end
  end end
  local row,why,stats=R.extend(plan,{},{limit=limit})
  if not row then return nil,why,stats end
  -- No part of the search trace is retained by the resulting tables.
  local function resolve(t)
    for key,id in pairs(t) do
      if type(id)=='table' then resolve(id) else t[key]=row[id] end
    end
    return t
  end
  return resolve{initial=initial,reply=reply,update=update},resolve(cell),stats
end
