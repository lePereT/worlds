-- Two separately published arms each demand a Point. A return path
-- can put both demands in a single mutual reaction.
local W=require 'worlds'
local G=W.geometry
local function encounter(supply,known,shared)
  local rows,on,parts,ports={root=G.M()},{},{},{}
  local before={old={},known={root=true}}
  for i=1,2 do
    local function id(x) return x..i end
    local p=shared and 'joint' or id('p')
    local scope=supply&(1<<(i-1))~=0 and {{'s',p}} or {}
    local r={root=G.M(),[p]=G.P('root'),[id('feed')]=G.S('root',scope),
      [id('in')]=G.S('root'),[id('out')]=G.S('root'),
      [id('private')]=G.S('root',{{'s',p}}),
      [id('arm')]=G.F('root',{id('feed'),id('in')},{id('private'),id('out')})}
    for k,v in pairs(r) do rows[k]=v end
    on[id('arm')]=true
    local expose={id('feed'),id('in'),id('out')}
    for _,k in ipairs(expose) do ports[#ports+1]=k end
    if shared then expose[4]=p end
    local part=assert(W.publish(W.form{{rows=r,active={[id('arm')]=true}}},expose))
    local at={}
    for k in pairs(part.rows) do at[k]=k end
    parts[i]=W.bind(part,at)
    before.old[id('feed')]=2
    if known then before.known[p]=true end
  end
  -- Keep independently addressable older support through the second cut.
  if known and shared then ports[#ports+1]='joint' end
  local cut=assert(W.publish(W.form(parts),ports))
  local function trial(mask,open)
    local r,act,old={},{},{}
    for k,v in pairs(open and cut.rows or rows) do r[k]=v end
    if not open then for k in pairs(on) do act[k]=true end end
    for k,v in pairs(before.old) do old[k]=v end
    for i=1,2 do
      local input='in'..i
      if mask&(1<<(i-1))==0 then old[input]=2
      else
        r['back'..i]=G.F('root',{'out'..(3-i)},{input})
        act['back'..i]=true
      end
    end
    local after=G.react(r,{old=old,known=before.known},act,nil,
      {children=open and {cut} or {}})
    return after~=nil
  end
  return trial
end
local apart=encounter(0,false,false)
local count,excess=0,0
for s=-1,3 do
  local shared=encounter(math.max(0,s),s>=0,true)
  for links=0,3 do
    -- s=-1 means fresh. Otherwise each bit identifies a supplying arm.
    -- One class needs one supply for a known Point. Two classes need both.
    local want=(links==3 and s~=0) or s==3
    assert(shared(links,false)==want and shared(links,true)==want,s..'/'..links)
    count=count+1
    if s==-1 then
      assert(apart(links,false) and apart(links,true))
      if not want then excess=excess+1 end
    end
  end
end
assert(excess==3)
print('Feedback passed',count,'shared cases',excess,'false admissions if the Point is split')
