-- Independent oracle for tiny systems. Build the greatest viable family
-- with cover equations rather than assuming a finite controller bound.
local W=require 'worlds'
local R,C,Q=W.relation,W.cover,W.equation
return function(task)
  local names,index={},{}
  for x in pairs(task.moves) do names[#names+1]=x end
  table.sort(names)
  assert(#names<=8,'small oracle only')
  for i,x in ipairs(names) do index[x]=1<<(i-1) end
  local nodes,need,offer,use={},{},{},{}
  for mask=1,(1<<#names)-1 do
    nodes[#nodes+1]={v=mask}
    local first
    for _,x in ipairs(names) do if index[x]&mask~=0 then first=x; break end end
    for request,menu in pairs(task.moves[first]) do
      need[#need+1]={v=mask,a=request}
      for act in pairs(menu) do
        local post,common={},true
        for _,x in ipairs(names) do if index[x]&mask~=0 then
          local outcomes=task.moves[x][request][act]
          if not outcomes then common=false; break end
          for _,edge in ipairs(outcomes) do
            post[edge[1]]=(post[edge[1]] or 0)|index[edge[2]]
          end
        end end
        if common then
          offer[#offer+1]={v=mask,a=request,r=act}
          -- Downward closure makes the exact post set sufficient.
          for _,target in pairs(post) do
            use[#use+1]={v=mask,a=request,r=act,p=target}
          end
        end
      end
    end
  end
  local integer,string='integer','string'
  local bank={nodes=R.new({v=integer},nodes),need=R.new({v=integer,a=string},need),
    offer=R.new({v=integer,a=string,r=string},offer),
    use=R.new({v=integer,a=string,r=string,p=integer},use)}
  local possible=Q.solve(C.block('nu',bank))
  local viable,maximal={},{}
  for _,r in pairs(possible.rows) do viable[r.v]=true end
  for _,group in pairs(task.start) do
    local mask=0
    for _,x in ipairs(group) do mask=mask|index[x] end
    if not viable[mask] then return false end
  end
  for x in pairs(viable) do
    local largest=true
    for y in pairs(viable) do if x~=y and x&y==x then largest=false end end
    if largest then maximal[#maximal+1]=x end
  end
  table.sort(maximal)
  return true,maximal
end
