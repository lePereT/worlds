-- Derive field obligations from pairs of formations a call can separate.
local W=require 'worlds'
local R=W.relation
local states={}
for j=0,1 do for k=0,1 do
  states[#states+1]={j=j,k=k,p=j~k}
end end
local fields={'j','k','p'}
local function policy(mask)
  return {j=mask&1~=0,k=mask&2~=0,p=mask&4~=0}
end
local function parity(i,x) return i==0 and 0 or x.p end
local function after(x,edit)
  local j=edit=='toggle' and 1-x.j or 0
  return {j=j,k=x.k,p=j~x.k}
end
local function view(x,keep,i)
  local s=''
  for _,f in ipairs(fields) do if keep[f] then s=s..(f=="p" and parity(i,x) or x[f]) end end
  return s
end
local menus={}
for mask=0,7 do menus[mask+1]=policy(mask) end
local headings={j='boolean',k='boolean',p='boolean'}
local function discover(i,mode)
  local plan={R.new(headings,menus)}
  for _,x in ipairs(states) do for _,y in ipairs(states) do
    local allowed={}
    for _,keep in ipairs(menus) do
      local separated=view(x,keep,i)~=view(y,keep,i)
      local canUpdate=mode=='call' or view(after(x,mode),keep,i)==view(after(y,mode),keep,i)
      if separated or parity(i,x)==parity(i,y) and canUpdate then
        allowed[#allowed+1]=keep
      end
    end
    plan[#plan+1]=R.new(headings,allowed)
  end end
  for mask=0,7 do
    local row=W.relation.extend(plan,policy(mask))
    local expected
    local p=policy(mask)
    if i==0 then expected=true
    elseif mode=='reset' then expected=mask==3 or mask==5 or mask==6 or mask==7
    else expected=p.p or (p.j and p.k) end
    assert((row~=nil)==expected,mask)
  end
  local unit={[true]=1}
  return W.relation.extend(plan,{},{cost={j=unit,k=unit,p=unit}})
end
-- Bind the chosen representation to real live handles. The receiver's
-- tables can be constructed once, independently of the selected instance.
for _,mode in ipairs{'call','toggle','reset'} do
  local reset=mode=='reset'
  local count=0
  for i=0,1 do
    local keep,price=discover(i,mode)
    assert(price==(i==0 and 0 or reset and 2 or 1))
    local lane,update={},{}
    for _,x in ipairs(states) do
      local label=view(x,keep,i)
      lane[label]=parity(i,x)
      if mode~='call' then update[label]=view(after(x,mode),keep,i) end
    end
    for _ in pairs(lane) do count=count+1 end
    for _,x in ipairs(states) do for t=0,1 do for edit=0,(mode=='call' and 0 or 1) do
      local H=W.host()
      local function issue(name,value,shape)
        return assert(H.step(function(b) return b.issue(name,shape or {},value,{}) end))
      end
      local targets={[0]=issue('add',7),[1]=issue('add',7)}
      local chosen,sibling=targets[i],targets[1-i]
      local wrapper=issue('apply',{target=H.forward(chosen),bits=view(x,keep,i)},{target=chosen})
      assert(not H.select(wrapper,{target=sibling}))
      local outer=assert(H.select(wrapper,{target=H.forward(chosen)}))
      local body=outer.value
      if edit==1 then body.bits=update[body.bits] end
      local inner=assert(H.select(body.target))
      local result=H.step(function(b)
        b.face({outer.rights[1],inner.rights[1]},{})
        return lane[body.bits]~t
      end)
      local j=edit==0 and x.j or (reset and 0 or 1-x.j)
      local want=t~(i==0 and 0 or j~x.k)
      assert(result==want and not H.select(chosen) and not H.select(wrapper))
      assert(H.select(sibling))
    end end end
  end
  assert(count==(reset and 5 or 3))
  print('Wrapper passed',mode,'retained distinctions',count)
end
