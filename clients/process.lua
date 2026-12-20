local E=require 'worlds.residual'
-- A portable family of guarded equations, parameterised by an arbitrary
-- nonempty tuple and a natural. No code evaluation, host calls or body list.
local L,D=require 'worlds.logic',require 'worlds.data'
local C,Q,R=require 'worlds.cover',require 'worlds.equation',require 'worlds.relation'
local P={}
local regions={'zero','positive'}
local definitions=setmetatable({},{__mode='k'})
local function definition(p) return assert(definitions[p],'missing definition') end

-- The same two disjoint cases drive execution, induction and replacement.
function P.receive(text,sort)
  assert(sort=='integer' or sort=='string','unknown tuple element type')
  local p={controls={},step={},sort=sort}
  local function declare(x)
    assert(x and x:match('^%a%w*$'),'invalid control')
    p.controls[x]=true
    p.step[x]=p.step[x] or {zero={},positive={}}
  end
  for line in text:gmatch('[^\r\n]+') do
    local t={}
    for word in line:gmatch('%S+') do t[#t+1]=word end
    if not p.entry then
      assert(#t==2 and t[1]=='entry','expected entry')
      declare(t[2]); p.entry=t[2]
    else
      local x,case,label,op,y=table.unpack(t)
      assert(#t==5 and (op=='keep' or op=='pred') and
        (case=='any' or case=='zero' or case=='positive'),'invalid equation')
      assert(op=='keep' or case=='positive','undefined predecessor')
      declare(x); declare(y)
      for _,b in ipairs(regions) do if b==case or case=='any' then
        local out=p.step[x][b]
        out[#out+1]={label=label,op=op,target=y}
      end end
    end
  end
  assert(p.entry,'missing entry')
  local key={}
  definitions[key]=p
  return key
end

function P.publish(package)
  local p=definition(package)
  local lines={}
  for x,cases in pairs(p.step) do
    for case,rules in pairs(cases) do
      for i,r in ipairs(rules) do
        lines[#lines+1]={x,case,i,table.concat({x,case,r.label,r.op,r.target},' ')}
      end
    end
  end
  table.sort(lines,function(a,b)
    for k=1,3 do if a[k]~=b[k] then return a[k]<b[k] end end
    return false
  end)
  local out={'entry '..p.entry}
  for _,line in ipairs(lines) do out[#out+1]=line[4] end
  return table.concat(out,'\n')..'\n'
end

-- Each case needs coverage. Every branch is obligatory, even when
-- several choices happen to lead to the same target.
local function positions(set)
  local rows={}
  for x,b in pairs(set) do assert(b==true,'bad control set'); rows[#rows+1]={v=x} end
  return R.new({v='string'},rows)
end
local function obligations(p,law)
  assert(law=='rank' or law=='productive','unknown proof rule')
  local need,offer,use={},{},{}
  for x,cases in pairs(p.step) do
    for _,case in ipairs(regions) do
      local rules=cases[case]
      need[#need+1]={v=x,a=case}
      local ok=(#rules==0)==(law=='rank' and case=='zero')
      for _,r in ipairs(rules) do
        if law=='rank' and r.op~='pred' then ok=false end
        use[#use+1]={v=x,a=case,r=true,p=r.target}
      end
      if ok then offer[#offer+1]={v=x,a=case,r=true} end
    end
  end
  return {nodes=positions(p.controls),need=R.new({v='string',a='string'},need),
    offer=R.new({v='string',a='string',r='boolean'},offer),
    use=R.new({v='string',a='string',r='boolean',p='string'},use)}
end
local function invariant(p,law,hint)
  local b=obligations(p,law)
  local answer,report
  if hint then answer,report=C.repair('nu',b,positions(hint.invariant))
  else answer=Q.solve(C.block('nu',b)) end
  local set={}
  for _,row in pairs(answer.rows) do set[row.v]=true end
  return set,report
end
function P.prove(package,law,memo,hint)
  local p=definition(package)
  local function build() return invariant(p,law,hint) end
  local I,report
  if memo and not hint then I=memo({'invariant',p,law},build) else I,report=build() end
  if not I[p.entry] then return nil,'unproved',report end
  return {law=law,invariant=I,entry=p.entry,sort=p.sort,body=P.publish(package)},nil,report
end

-- Choice numbers are observable. Related phases must have the same
-- ordered branches, labels and updates, with related successors.
function P.install(package,candidate)
  local a,b=definition(package),definition(candidate)
  if a.sort~=b.sort then return nil,'signature' end
  local U,good,E={},{},{}
  local function pair(x,y) return x..'/'..y end
  for x in pairs(a.controls) do for y in pairs(b.controls) do
    local k=pair(x,y)
    U[k],good[k],E[k]=true,true,{}
    for _,case in ipairs(regions) do
      local left,right=a.step[x][case],b.step[y][case]
      if #left~=#right then good[k]=nil; break end
      for i,r in ipairs(left) do
        local s=right[i]
        if r.op~=s.op or r.label~=s.label then good[k]=nil end
        E[k][pair(r.target,s.target)]=true
      end
    end
  end end
  if L.invariant(U,good,E)[pair(a.entry,b.entry)] then return candidate end
  return nil,'unproved replacement'
end

-- Natural parameters use decimal strings. The only arithmetic operation
-- is structural predecessor, with no machine integer bound on the rank.
local function pred(n)
  local i=#n
  while n:sub(i,i)=='0' do i=i-1 end
  local s=n:sub(1,i-1)..string.char(n:byte(i)-1)..string.rep('9',#n-i)
  return #s>1 and s:sub(1,1)=='0' and s:sub(2) or s
end
local function branches(h)
  return h.p.step[h.x][h.n=='0' and 'zero' or 'positive']
end

-- A control state is ordinary data. The two clients use these same
-- transitions and the same selected-occurrence host.
function P.start(package,m,n)
  local p=definition(package)
  assert(math.type(m)=='integer' and m>0,'invalid width')
  assert(type(n)=='string' and (n=='0' or n:match('^[1-9]%d*$')),'invalid rank')
  return {p=p,x=p.entry,m=m,n=n}
end
function P.question(h,question)
  assert(question=='immediate' or question=='sustained','question')
  if #branches(h)==0 then return false end
  if question=='immediate' then return true end
  if invariant(h.p,'productive')[h.x] then return true end
  if invariant(h.p,'rank')[h.x] then return false end
  return nil,'unproved'
end
function P.advance(h,args,choice)
  assert(#D.array(args)==h.m,'tuple width')
  for _,v in ipairs(args) do
    assert(h.p.sort=='string' and type(v)=='string' or
           h.p.sort=='integer' and math.type(v)=='integer','tuple type')
  end
  local rules=branches(h)
  if #rules==0 then return nil,'refuted' end
  if choice==nil then choice=1 end
  assert(math.type(choice)=='integer','invalid choice')
  local r=assert(rules[choice],'invalid choice')
  local n=r.op=='pred' and pred(h.n) or h.n
  return {p=h.p,x=r.target,m=h.m,n=n},r.label
end

-- Check a proposed invariant by local obligations, without trusting the
-- producer's fixed-point search or enumerating counts or tuple widths.
function P.context(package,law)
  return {rules=P.publish(package),sort=definition(package).sort,law=law,version=1}
end
function P.check(package,law,certificate)
  local p=definition(package)
  local context=P.context(package,law)
  if law~='rank' and law~='productive' then return nil,'law' end
  if type(certificate)~='table' or type(certificate.invariant)~='table' then return nil,'evidence' end
  local set=certificate.invariant
  return E.establish(context,certificate,function(c)
    if not set[p.entry] then return nil,'entry' end
    for x,member in pairs(set) do
      if member~=true or not p.controls[x] then return nil,'control' end
    end
    -- The receiver constructs the complete domain from the local rules.
    -- A proposed set must be post-fixed, including every listed branch.
    local b,z=obligations(p,law),positions(set)
    local needed=R.cut({z,b.need},{'v','a'})
    if next(Q.solve(C.gap(needed,b.offer)).rows) then return nil,'coverage' end
    if next(Q.solve(C.gap(needed,C.reasons(b,z))).rows) then return nil,'successor' end
    return {body=c.rules,sort=c.sort,entry=p.entry,law=c.law,invariant=set}
  end)
end

function P.session()
  local H=require('worlds.host')()
  local S={forward=H.forward}
  local function issue(t,h,ins)
    return t.issue(h.p,{width=h.m,sort=h.p.sort},h,{'s'},ins)
  end
  function S.form(package,m,n)
    local h=P.start(package,m,n)
    return H.step(function(t) return issue(t,h) end)
  end
  function S.shape(k)
    local v=H.shape(k)
    return v.width,v.sort
  end
  function S.available(k,question)
    local h,why=H.select(k)
    if not h then return nil,why end
    return P.question(h.value,question)
  end
  function S.retire(k)
    local h,why=H.select(k)
    if not h then return nil,why end
    return H.withdraw(k)
  end
  function S.apply(k,args,choice)
    local h,why=H.select(k)
    if not h then return nil,why end
    local nextState,label=P.advance(h.value,args,choice)
    if not nextState then return nil,label end
    return H.step(function(t)
      return {label=label,tuple=D.copy(args),successor=issue(t,nextState,h.rights)}
    end)
  end
  return S
end
return P
