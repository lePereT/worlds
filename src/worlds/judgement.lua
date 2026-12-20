-- The receiver admits premises. A term can combine them but cannot extend
-- its own trust basis. Tokens have process-local identity, no public fields.
local D,Q,R=require 'worlds.data',require 'worlds.equation',require 'worlds.relation'
local J={}
local function private() return setmetatable({},{__mode='k'}) end
local contexts,subjects,proofs=private(),private(),private()

local function admit(spec)
  if spec.types then
    local r=R.check(spec)
    return {lower=r,upper=r}
  end
  for k in pairs(spec) do assert(k=='domain' or k=='evidence','unknown premise field') end
  local domain=R.check(spec.domain)
  local yes,no=R.new(domain.types,{}),R.new(domain.types,{})
  for source,signs in pairs(spec.evidence or {}) do
    assert(type(source)=='string','unnamed contribution')
    for sign,r in pairs(signs) do
      local out=assert(({yes=yes,no=no})[sign],'unknown sign')
      local checked=R.check(r)
      assert(not R.missing(checked,domain),'outside legal context')
      for k,row in pairs(checked.rows) do out.rows[k]=row end
    end
  end
  local upper=Q.solve(Q.minus(domain,no))
  return {lower=yes,upper=upper,conflict=R.missing(yes,upper)}
end

-- Only the recipient keeps the writer. Validate a whole revision before
-- changing a single premise. A new interpretation needs a new receiver.
function J.receiver(context,initial)
  local owner,bindings={},{}
  contexts[owner]={context=D.key(context),bindings=bindings,scope={}}
  local function install(batch,first)
    D.key(batch)
    local staged={}
    for name,value in pairs(batch) do
      local old=bindings[name]
      assert(type(name)=='string' and (first or old),'unknown premise')
      local v=admit(value)
      assert(not old or D.key(old.lower.types)==D.key(v.lower.types),'changed heading')
      v.stamp={}
      staged[name]=v
    end
    for name,v in pairs(staged) do bindings[name]=v end
  end
  install(initial,true)
  return owner,function(batch) install(batch,false) end
end

function J.owns(owner) return contexts[owner]~=nil end
function J.form(owner,term)
  assert(J.owns(owner),'foreign receiver')
  D.key(term)
  local s={}
  subjects[s]={owner=owner,term=D.copy(term)}
  return s
end

-- A successful judgement retains only its promised answer and premise
-- stamps. A weaker question never conveys the entire calculated extension.
function J.establish(subject,kind,want)
  local s=assert(subjects[subject],'foreign subject')
  local bindings=contexts[s.owner].bindings
  local deps,conflict={}
  local env=setmetatable({},{__index=function(_,name)
    local v=assert(bindings[name],'undeclared premise')
    deps[name]=v.stamp
    if v.conflict then conflict=name; error(v,0) end
    return v
  end})
  local ok,lo=pcall(Q.solve,s.term,env,false)
  if conflict then return nil,'conflict',conflict end
  if not ok then error(lo,0) end
  local hi=Q.solve(s.term,env,true)
  assert(not R.missing(lo,hi),'inconsistent bounds')
  kind=kind or 'exact'
  local result
  if kind=='bounds' or kind=='exact' then
    assert(want==nil,'unexpected target')
    if kind=='bounds' then result={lower=lo,upper=hi}
    elseif R.missing(hi,lo) then return nil,'unresolved'
    else result=lo end
  else
    assert(kind=='include' or kind=='exclude' or kind=='equal','unknown question')
    D.key(want)
    result=R.check(want)
    local counter,gap
    if kind=='exclude' then
      for k,row in pairs(result.rows) do
        if lo.rows[k] then counter=row end
        if hi.rows[k] then gap=row end
      end
      assert(D.key(result.types)==D.key(lo.types),'incompatible headings')
    else
      counter,gap=R.missing(result,hi),R.missing(result,lo)
      if kind=='equal' then
        counter=counter or R.missing(lo,result)
        gap=gap or R.missing(hi,result)
      end
    end
    if counter then return nil,'refuted',D.copy(counter) end
    if gap then return nil,'unresolved' end
  end
  local proof={}
  proofs[proof]={scope=contexts[s.owner].scope,deps=deps,result=result,kind=kind}
  return proof
end

function J.continue(proof,owner)
  local p=proofs[proof]
  if not p or not contexts[owner] or p.scope~=contexts[owner].scope then return nil,'binding' end
  local bindings=contexts[owner].bindings
  for name,stamp in pairs(p.deps) do
    if bindings[name].stamp~=stamp then return nil,'stale',name end
  end
  return D.copy(p.result),p.kind
end
return J
