-- A local interpretation of closed integer intervals on a complete
-- receiver-specified horizon. Partial lists only witness positive times.
local R=require 'worlds.relation'
local D=require 'worlds.data'
return function(horizon,spans,complete)
  local domain,yes={},{}
  assert(math.type(horizon)=='integer' and horizon>=0)
  for t=0,horizon do domain[#domain+1]={time=t} end
  for _,pair in ipairs(D.array(spans)) do
    local a,b=table.unpack(D.array(pair))
    assert(#pair==2 and math.type(a)=='integer' and math.type(b)=='integer')
    assert(0<=a and a<=b and b<=horizon)
    for t=a,b do yes[#yes+1]={time=t} end
  end
  local h={time='integer'}
  local offered=R.new(h,yes)
  if complete then return offered end
  return {domain=R.new(h,domain),evidence={calendar={yes=offered}}}
end
