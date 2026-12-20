-- Two sends and two receives must meet in one clock tick.
local W=require 'worlds'
local G,R=W.geometry,W.relation
local rows={home=G.M()}
local before={known={home=true},old={}}
for _,k in ipairs{'a','b','x','y'} do
  rows[k]=G.S('home')
  before.old[k]=2
end
local edges={'ax','ay','bx','by'}
local active,types={},{mask='integer'}
for _,e in ipairs(edges) do
  rows[e]=G.F('home',{e:sub(1,1),e:sub(2,2)},{})
  active[e],types[e]=e,'boolean'
end
-- Ask only for two contacts. Native scarcity must rule out sharing an endpoint.
local choices={}
for i=1,4 do for j=i+1,4 do
  local row={mask=(1<<(i-1))|(1<<(j-1))}
  for k,e in ipairs(edges) do row[e]=k==i or k==j end
  choices[#choices+1]=row
end end
local pairsOfEdges=R.new(types,choices)

local function form(windows,early)
  local factors={pairsOfEdges}
  for i,e in ipairs(edges) do
    local offers={}
    for t=0,1 do
      offers[#offers+1]={tick=t,[e]=false}
      if windows[i]&(1<<t)~=0 then offers[#offers+1]={tick=t,[e]=true} end
    end
    local f=R.new({tick='integer',[e]='boolean'},offers)
    factors[#factors+1]=early and R.cut({f},{e}) or f
  end
  local subject=W.form{{rows=rows,active=active},W.form(factors)}
  local req=subject:at(W.receiver{before=before},{observe=early and {'mask'} or {'mask','tick'}})
  return W.continue(req.ref,assert(W.establish(req)))
end

local unsafe=0
for code=0,255 do
  local w={}
  for i=1,4 do w[i]=(code>>(2*i-2))&3 end
  -- The only bijections are ax/by and ay/bx. Their time sets must intersect.
  local want={[9]=w[1]&w[4],[6]=w[2]&w[3]}
  local got={[9]=0,[6]=0}
  for _,r in pairs(form(w,false).rows) do
    assert(got[r.mask],code)
    got[r.mask]=got[r.mask]|(1<<r.tick)
  end
  assert(got[9]==want[9] and got[6]==want[6],code)
  for _,r in pairs(form(w,true).rows) do
    if want[r.mask]==0 then unsafe=unsafe+1 end
  end
end
assert(unsafe==64)
print('Rendezvous passed',256,'schedules',unsafe,'spurious matchings after early erasure')
