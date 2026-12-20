-- Two phases x and y. A completed reply restarts in x. A pending
-- transition must decrease rank. Both phases are possible at formation.
local W=require 'worlds'
local R=W.relation
local option={cost={observe={[true]=4}}}
local function solve(x,y,fixed)
  local plan={}
  -- The service can distinguish the two phases only if it retains the bit.
  local policy={}
  for a in pairs(x) do for b in pairs(y) do
    policy[#policy+1]={observe=true,x=a,y=b}
    if a==b then policy[#policy+1]={observe=false,x=a,y=b} end
  end end
  plan[1]=R.new({observe='boolean',x='string',y='string'},policy)
  for phase,menu in pairs{x=x,y=y} do
    local rows={}
    for a,edges in pairs(menu) do for i=0,1 do for j=0,1 do
      local rank={x=i,y=j}
      local good=#edges>0
      for _,edge in ipairs(edges) do
        if edge~='reply' and rank[edge]>=rank[phase] then good=false end
      end
      if good then rows[#rows+1]={[phase]=a,rx=i,ry=j} end
    end end end
    plan[#plan+1]=R.new({[phase]='string',rx='integer',ry='integer'},rows)
  end
  return W.relation.extend(plan,fixed,option)
end
local x={advance={'y'},wait={'reply','x'}}
local y={send={'reply'},wait={'reply','x'}}
local live,cost=solve(x,y,{})
assert(cost==4 and live.x=='advance' and live.y=='send' and live.rx>live.ry)
local _,why=solve(x,y,{observe=false})
assert(why=='excluded') -- waiting can postpone a response forever
-- Replacing advance breaks the chosen code, preserving the retained bit.
x.advance=nil
x.step={'y'}
assert(not solve(x,y,live))
assert(solve(x,y,{observe=true}).x=='step')
-- Adding a uniform strategy makes the earlier price excessive.
local installed=solve(x,y,{observe=true})
x.send={'reply'}
assert(solve(x,y,installed))
local cheap,price=solve(x,y,{})
assert(price==0 and cheap.x=='send' and cheap.y=='send')
-- Removing it rules out the whole cheap representation.
x.send=nil
assert(not solve(x,y,{observe=false}) and solve(x,y,installed))
-- A dead end cannot win by having no silent obligations.
y.send={}
assert(not solve(x,y,{}))
print('Progress passed. Strategy, representation and cost revised separately')
