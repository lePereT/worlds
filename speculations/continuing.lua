-- A level is observable at formation only. Reply before the next command.
local W=require 'worlds'
local controller=dofile('speculations/controller.lua')
local function level(n,blind)
  local task={start={},moves={}}
  for i=0,n do
    local x=tostring(i)
    local outcomes={{blind and '?' or '+',tostring(math.min(n,i+1))},
                    {blind and '?' or '-',tostring(math.max(0,i-1))}}
    task.start[x]={x}
    task.moves[x]={call={L=i<n and outcomes or nil,R=i>0 and outcomes or nil}}
  end
  return task
end
local function excluded(t,k)
  local impl,why=controller(t,k,1000000)
  assert(not impl and why=='excluded',why)
end
-- Re-explore all reachable pairs from the executable table alone.
-- The only permitted lookup at the decision is the current slot and request.
local function check(t,k)
  local impl,cells,stats=controller(t,k,1000000)
  assert(impl,cells)
  local visited,count={},0
  local function visit(x,s)
    visited[s]=visited[s] or {}
    if visited[s][x] then return end
    visited[s][x]=true
    count=count+1
    assert(cells[s][x])
    for u,menu in pairs(t.moves[x]) do
      local a=impl.reply[s][u]
      for _,edge in ipairs(assert(menu[a])) do
        visit(edge[2],impl.update[s][u][edge[1]])
      end
    end
  end
  for f,states in pairs(t.start) do
    for _,x in ipairs(states) do visit(x,impl.initial[f]) end
  end
  return count,stats.work
end
for _,n in ipairs{2,4,8} do
  local t=level(n,false)
  excluded(t,1)
  local count,work=check(t,2)
  assert(count==2*n)
  -- Independent lower bound for a label determined by level alone.
  -- Propagate each proposed merger under both edits and transitivity.
  for i=0,n-1 do for j=i+1,n do
    local id={}
    for x=0,n do id[x]=x end
    local function merge(x,y)
      if id[x]==id[y] then return end
      local old=id[y]
      for z=0,n do if id[z]==old then id[z]=id[x] end end
      merge(math.min(x+1,n),math.min(y+1,n))
      merge(math.max(x-1,0),math.max(y-1,0))
    end
    merge(i,j)
    assert(id[0]==id[n])
  end end
  print('Level',n,'minimum slots',2,'partition',n+1,'matched rows',work)
end
for k=1,2 do excluded(level(3,true),k) end

local t={start={},moves={}}
for x,allowed in pairs{a='MO',b='MP',c='MN',d='NOP'} do
  t.start[x]={x}
  local left=x=='a' or x=='b'
  local menu={}
  for action in allowed:gmatch('.') do
    menu[action]={{'p',left and 'a' or 'd'},{'q',left and 'b' or 'd'}}
  end
  t.moves[x]={call=menu}
end
excluded(t,1)
local count=check(t,2)
assert(count==4)
print('Maximal-cell example passed. Two controller slots suffice')

local viable=dofile('speculations/viability.lua')
assert(viable(level(3,false)))
assert(not viable(level(3,true)))
print('Hidden direction excluded for every state budget by greatest fixed point')

local ok,maximal=viable(t)
assert(ok and table.concat(maximal,',')=='7,9,10,12') -- M,O,P,N
-- A family of maximal cells must cover every initial state. If it
-- contains M then its post sets a,d and b,d demand both O and P.
local cheapest=4
for subset=1,15 do
  local union,size,chosen=0,0,{}
  for i,mask in ipairs(maximal) do if subset&(1<<(i-1))~=0 then
    union=union|mask; size=size+1; chosen[mask]=true
  end end
  if union==15 and (not chosen[7] or chosen[9] and chosen[10]) then
    cheapest=math.min(cheapest,size)
  end
end
assert(cheapest==3)
print('Restriction to maximal cells requires',cheapest,'slots, unrestricted minimum',2)
