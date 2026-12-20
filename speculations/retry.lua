-- The environment chooses the branch. A service must actually answer,
-- however many times the caller returns. No fairness assumption.
local W=require 'worlds'
local Q,R=W.equation,W.relation
local U=R.new({v='integer'},{{v=0},{v=1},{v=2}})
local sig={v='integer',to='integer'}
local empty=R.new(sig,{})
local say,wait=Q.var('say'),Q.var('wait')
local live=Q.cut({Q.union(say,wait)},{'v'})
local function bad(arcs,x)
  local good=Q.cut({arcs,Q.rename(Q.var(x),{v='to'})},{'v','to'})
  return Q.cut({Q.minus(arcs,good)},{'v'})
end
local step=Q.minus(live,Q.union(bad(say,'forever'),bad(wait,'soon')))
local service=Q.nu('forever',U,Q.mu('soon',U,step))
local model=W.track({say=empty,wait=empty},{{'service',service}})

-- Independent finite graph test. A failure is a reachable dead end or
-- three consecutive silent edges from some reachable vertex. Three
-- edges visit four vertices, so the latter witnesses a repeatable cycle.
local function check(start,graph)
  local function silent(v,n)
    if n==0 then return true end
    for _,e in ipairs(graph[v]) do
      if not e.reply and silent(e.to,n-1) then return true end
    end
  end
  local seen={}
  local function visit(v)
    if seen[v] then return true end
    seen[v]=true
    if #graph[v]==0 or silent(v,3) then return false end
    for _,e in ipairs(graph[v]) do if not visit(e.to) then return false end end
    return true
  end
  return visit(start)
end

local wins,stalls=0,0
for i=0,511 do
  local mask=i~(i>>1) -- successive revisions change exactly one branch
  local graph,spoken,silent={},{},{}
  for v=0,2 do
    graph[v]={}
    for k=0,2 do if mask&(1<<(3*v+k))~=0 then
      local to=(v+1-k)%3
      graph[v][#graph[v]+1]={to=to,reply=k==0}
      local relation=k==0 and spoken or silent
      relation[#relation+1]={v=v,to=to}
    end end
  end
  local edit={say=R.new(sig,spoken),wait=R.new(sig,silent)}
  model.revise(edit)
  local r,fresh=model.read('service'),Q.solve(service,edit)
  assert(not R.missing(r,fresh) and not R.missing(fresh,r),mask)
  local pass={}
  for _,row in pairs(r.rows) do pass[row.v]=true end
  for v=0,2 do
    assert((pass[v] or false)==check(v,graph),mask..' at '..v)
    if pass[v] then wins=wins+1
    elseif #graph[v]>0 and #graph[(v+1)%3]>0 and #graph[(v+2)%3]>0 then
      stalls=stalls+1
    end
  end
end
assert(stalls>0 and wins>0)
print('Retry passed',1536,'starting cases',wins,'productive',stalls,'failures despite no dead ends')
