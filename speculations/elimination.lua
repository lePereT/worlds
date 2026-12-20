-- Rename one private variable in a star. The outside asks only for 'out'.
local R=require('worlds').relation
local function largest(plan)
  local size=0
  for _,f in ipairs(plan) do
    local n=0
    for _ in pairs(f.rows) do n=n+1 end
    size=math.max(size,n)
  end
  return size
end
local function run(n,centre)
  local plan={R.new({out='boolean',[centre]='boolean'},{
    {out=false,[centre]=false},{out=true,[centre]=true}})}
  local leaves={'out'}
  for i=1,n do
    local leaf='leaf'..i
    leaves[i+1]=leaf
    -- Each enabled leaf requires the centre. Every leaf is enabled.
    plan[#plan+1]=R.new({[centre]='boolean',[leaf]='boolean'},{
      {[centre]=false,[leaf]=false},{[centre]=true,[leaf]=false},
      {[centre]=true,[leaf]=true}})
    plan[#plan+1]=R.new({[leaf]='boolean'},{{[leaf]=true}})
  end
  -- A transparent observer at the optional memo slot counts the rows
  -- actually built. It always executes the library's own derivation.
  local peak=0
  local function measure(_,build)
    local result=build()
    peak=math.max(peak,largest({result}))
    return result
  end
  local answer=R.publish(plan,{'out'},measure)
  local expected={R.new({out='boolean'},{{out=true}})}
  assert(R.subset(answer,expected) and R.subset(expected,answer))
  -- Reproduce the intermediate cut using only the public interface.
  -- The current implementation eliminates private names alphabetically.
  local first=centre=='a' and leaves or {'out',centre}
  local cut=R.publish(plan,first)
  local again=R.publish(cut,{'out'})
  assert(R.subset(again,expected) and R.subset(expected,again))
  return peak,largest(cut)
end
for _,n in ipairs{4,8,12} do
  local a,first=run(n,'a')
  local z,last=run(n,'z')
  assert(first==2^n+1 and last==2)
  print('Elimination passed',n,'leaves. Peak rows built',a,z,'staged factors',first,last)
  if a~=z then print('COST  Private renaming changed work at width '..n) end
end
