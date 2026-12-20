-- Open assembly. A node is a snapshot or a list of shared subtrees.
-- Assembly makes no judgement, even on its last member.
local D,R=require 'worlds.data',require 'worlds.relation'
local Q=R.equation
local function geometry() return require 'worlds.geometry' end
local function expose(module,names)
  local api={}
  for k in names:gmatch('%a+') do api[k]=assert(module[k]) end
  return api
end
local W={version='0.7.0',equation=Q,cover=R.cover,
  relation=expose(R,'new rows empty cut project extend subset replace missing')}
function W.host() return require('worlds.host')() end
local function registry() return setmetatable({},{__mode='k'}) end
local trees,contexts,requests,refs,proofs=registry(),registry(),registry(),registry(),registry()
local methods={}
local function sealed(fields)
  return setmetatable({},{__metatable=false,__index=fields,
    __newindex=function() error('immutable binding') end})
end
local fields={rows=true,active=true,guard=true,read=true,children=true,
              factors=true,offers=true}
local function snapshot(part)
  if trees[part] then return trees[part] end
  D.key(part)
  assert(type(part)=='table','expected contribution')
  if part.version==4 then part={children={{surface=part}}}
  elseif part.types or part[1] then part={factors={part}} end
  for name,value in pairs(part) do
    assert(fields[name] and type(value)=='table','invalid contribution')
  end
  for k,row in pairs(part.rows or {}) do
    assert(type(k)=='string' and ({M=true,P=true,S=true,F=true})[row.kind],'invalid carrier')
    if row.kind=='F' then D.array(row.inputs); D.array(row.outputs) end
  end
  for _,child in ipairs(D.array(part.children or {})) do
    for k in pairs(child) do assert(k=='surface' or k=='guard','invalid child field') end
    assert(child.surface.version==4,'invalid publication')
  end
  for _,term in ipairs(D.array(part.factors or {})) do
    assert(type(term)=='table','invalid factor')
  end
  return {leaf=D.copy(part)}
end
function W.form(parts)
  local list={}
  for i,x in ipairs(D.array(parts)) do list[i]=snapshot(x) end
  local subject=sealed(methods)
  trees[subject]=list
  return subject
end

local function merge(target,src)
  for k,v in pairs(src or {}) do
    assert(type(k)=='string' and (target[k]==nil or D.key(target[k])==D.key(v)),
      'incompatible contribution '..tostring(k))
    target[k]=v
  end
end

-- Iterative traversal also handles a long left fold. A common name
-- denotes one occurrence. Published interiors are fresh on each use.
local function collect(tree)
  local w={rows={},active={},guard={},read={},factors={},children={},offers={}}
  local todo={tree}
  while #todo>0 do
    local node=table.remove(todo)
    local p=node.leaf
    if p then
      for _,k in ipairs{'rows','active','guard','read'} do merge(w[k],p[k]) end
      for _,t in ipairs(p.factors or {}) do w.factors[#w.factors+1]=t end
      for _,entry in ipairs(p.children or {}) do
        merge(w.rows,entry.surface.rows)
        w.children[#w.children+1]=entry
      end
      for name,t in pairs(p.offers or {}) do
        local list=w.offers[name] or {}
        list[#list+1]=t
        w.offers[name]=list
      end
    else
      for i=#node,1,-1 do todo[#todo+1]=node[i] end
    end
  end
  return w
end

-- Place carrier names, including forward references. Rigid names cannot
-- be captured. Published surfaces require an injective port map.
function W.bind(part,map,rigid)
  local N=geometry().surface
  D.key(map)
  D.key(rigid or {})
  rigid=rigid or {}
  local used={}
  local function name(k)
    if k==nil then return end
    used[k]=true
    local y=map[k] or k
    assert(type(y)=='string' and (y==k or not (rigid[k] or rigid[y])),'rigid binding')
    return y
  end
  local function place(b)
    local at={}
    for x in pairs(b.rows) do at[x]=name(x) end
    return N.bind(b,at)
  end
  local result
  if part.version==4 then result=place(part)
  else
    local w=D.copy(collect(snapshot(part)))
    for _,row in pairs(w.rows) do
      row.home=name(row.home)
      for _,k in ipairs{'inputs','outputs','refs'} do
        for i,x in ipairs(row[k] or {}) do row[k][i]=name(x) end
      end
      for _,s in ipairs(row.scope or {}) do s[2]=name(s[2]) end
    end
    for _,k in ipairs{'rows','active','guard'} do
      local renamed={}
      for x,v in pairs(w[k]) do merge(renamed,{[name(x)]=v}) end
      w[k]=renamed
    end
    for _,r in pairs(w.read) do r[2]=name(r[2]) end
    for _,entry in ipairs(w.children) do entry.surface=place(entry.surface) end
    for k,list in pairs(w.offers) do
      local t=list[1]
      for i=2,#list do t=Q.union(t,list[i]) end
      w.offers[k]=t
    end
    result=W.form{w}
  end
  for k,v in pairs(map) do assert(used[k] and type(v)=='string','unknown binding') end
  for k in pairs(rigid) do assert(used[k],'unknown rigid name') end
  return result
end

-- Only erase geometry whose activation is fixed. Independent closed
-- factors may cross the same boundary on an explicitly retained heading.
function W.publish(subject,ports,options)
  local G=geometry()
  options=options or {}
  for k in pairs(options) do assert(k=='limit' or k=='observe','unknown publication option') end
  local w=collect(snapshot(subject))
  local missing=G.open(w)
  if missing then return nil,'open',missing end
  if next(w.guard) or next(w.read) or next(w.offers) then return nil,'unsupported' end
  local children,active={},{}
  for k,v in pairs(w.active) do
    if type(v)~='boolean' then return nil,'unsupported' end
    if v then active[k]=true end
  end
  for i,entry in ipairs(w.children) do
    if entry.guard~=nil then return nil,'unsupported' end
    children[i]=entry.surface
  end
  if options.observe~=nil then D.array(options.observe) end
  if #w.factors>0 and not options.observe then return nil,'unsupported' end
  local b,why=G.surface.publish(w.rows,active,D.array(ports),children,options.limit)
  if not b or not options.observe then return b,why end
  local fs={}
  for i,f in ipairs(w.factors) do
    if not f.types then return nil,'unsupported' end
    fs[i]=R.check(f)
  end
  return W.form{b,{factors=R.project(fs,options.observe)}}
end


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
function W.receiver(context,initial)
  local owner,bindings,ledger=sealed(),{},{}
  D.key(context)
  local before={}
  if type(context)=='table' and context.before~=nil then before=context.before end
  assert(type(before)=='table','invalid antecedent')
  contexts[owner]={before=D.copy(before),bindings=bindings,ledger=ledger}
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
    for name,v in pairs(staged) do bindings[name],ledger[name]=v,v.stamp end
  end
  install(initial or {},true)
  local function revise(batch) install(batch,false) end
  contexts[owner].writer=revise
  return owner,revise
end


-- Incremental evaluation of exact, named equations.
function W.track(inputs,plan)
  local value,source,uses,terms={},{},{},{}
  for k,r in pairs(inputs) do
    assert(type(k)=='string','input name')
    value[k],source[k],uses[k]=R.check(r),true,{}
  end
  for i,binding in ipairs(D.array(plan)) do
    local name,t=table.unpack(D.array(binding))
    assert(#binding==2 and type(name)=='string' and not value[name],'duplicate or invalid binding')
    terms[i]={name,D.copy(t)}
    -- Q visits every operand. Only free lookups cross this boundary.
    local free=setmetatable({},{__index=function(_,k)
      assert(uses[k],'unknown or forward reference')
      uses[k][i]=true
      return value[k]
    end})
    value[name],uses[name]=Q.solve(terms[i][2],free),{}
  end
  local function read(k) return D.copy((assert(value[k],'unknown reading'))) end
  local function revise(patch)
    -- A private overlay gives atomic batches, including invalid revisions.
    local staged=setmetatable({},{__index=value})
    local pending,queue={},{}
    local stats={changed={},checked=0,links=0}
    local function update(k,r)
      if not R.missing(r,value[k]) and not R.missing(value[k],r) then return end
      staged[k]=r
      stats.changed[k]=true
      for i in pairs(uses[k]) do
        stats.links=stats.links+1
        if not pending[i] then
          pending[i]=true
          local j=#queue+1
          while j>1 and queue[j//2]>i do queue[j]=queue[j//2]; j=j//2 end
          queue[j]=i
        end
      end
    end
    for k,r in pairs(patch) do
      assert(source[k],'only inputs may be revised')
      update(k,R.check(r))
    end
    -- Pop the earliest dirty definition. All earlier edits are final.
    while #queue>0 do
      local i,last=queue[1],table.remove(queue)
      if #queue>0 then
        local j=1
        while 2*j<=#queue do
          local c=2*j
          if queue[c+1] and queue[c+1]<queue[c] then c=c+1 end
          if last<=queue[c] then break end
          queue[j]=queue[c]; j=c
        end
        queue[j]=last
      end
      stats.checked=stats.checked+1
      update(terms[i][1],Q.solve(terms[i][2],staged))
    end
    for k,r in pairs(staged) do value[k]=r end
    return stats
  end
  -- One-sided entitlement to the requested rows at the exact binding.
  -- The live validity relation is always receiver-owned.
  local function retain(k,context,claim)
    local wanted=R.check(claim)
    local function gap()
      return R.missing(wanted,(assert(value[k],'unknown reading')))
    end
    local row=gap()
    if row then return nil,'unproved',D.copy(row) end
    local key=D.key(context)
    return function(at)
      if D.key(at)~=key then return nil,'context' end
      local bad=gap()
      if bad then return nil,'unproved',D.copy(bad) end
      return D.copy(wanted)
    end
  end
  return {read=read,revise=revise,retain=retain}
end

-- A reference retains only a private scope and current premise stamps.
-- Neither the proof nor the reference retains the subject or its rows.
local kinds={exists=true,impossible=true,bounds=true,exact=true,
             include=true,exclude=true,equal=true}
function methods:at(receiver,question)
  local ctx=assert(contexts[receiver],'unknown receiver')
  -- A trailing receiver constructor also returns its writer in Lua.
  if question==ctx.writer then question=nil end
  local q,extensions={},{}
  for k,v in pairs(question or {}) do
    if k=='exteriors' then
      for name,p in pairs(v) do
        assert(type(name)=='string','exterior name')
        extensions[name]=snapshot(p)
      end
      assert(next(extensions),'empty exterior domain')
    else
      assert(k=='term' or k=='observe' or k=='kind' or k=='target','unknown question')
      D.key(v)
      q[k]=D.copy(v)
    end
  end
  if q.kind==nil then q.kind='exact' end
  assert(kinds[q.kind],'unknown question kind')
  local target=q.kind=='include' or q.kind=='exclude' or q.kind=='equal'
  assert(target==(q.target~=nil),'target mismatch')
  if target then q.target=R.check(q.target) end
  if q.observe~=nil then D.array(q.observe) end
  if q.term~=nil then assert(type(q.term)=='table','invalid question term') end
  if q.kind=='impossible' then assert(next(extensions),'state the exterior domain') end
  local ref=sealed()
  local request=sealed({ref=ref})
  refs[ref]={scope={},ledger=ctx.ledger}
  requests[request]={tree=assert(trees[self]),ctx=ctx,q=q,extensions=extensions,ref=ref}
  return request
end

local function evaluate(s,env,upper,open)
  local q=s.q
  local function close(tree)
    local w=collect(tree)
    -- Contributors to an offer set are alternatives. Each term reads
    -- receiver premises. No term is given a private evaluation callback.
    for name in pairs(w.offers) do
      assert(type(name)=='string' and not s.ctx.bindings[name],'ambiguous offer name')
    end
    local localEnv=setmetatable({},{__index=function(t,name)
      local list=w.offers[name]
      if not list then return env[name] end
      local both={}
      for _,sign in ipairs{false,true} do
        local rows
        for _,t in ipairs(list) do
          local v=Q.solve(t,env,sign)
          rows=rows or R.new(v.types,{})
          assert(D.key(v.types)==D.key(rows.types),'offer heading')
          for k,r in pairs(v.rows) do rows.rows[k]=r end
        end
        both[sign and 'upper' or 'lower']=rows
      end
      t[name]=both
      return both
    end})
    if q.term then w.factors[#w.factors+1]=q.term end
    for i,t in ipairs(w.factors) do w.factors[i]=Q.solve(t,localEnv,upper) end
    local observe=q.observe
    if q.kind=='exists' or q.kind=='impossible' then observe={} end
    w.before=s.ctx.before
    if not next(w.rows) and not next(w.before) and not next(w.active)
      and not next(w.guard) and not next(w.read) and not next(w.children) then
      if not observe then
        local names={}
        for _,r in ipairs(w.factors) do merge(names,r.types) end
        observe=D.names(names)
      end
      local fs=#w.factors>1 and R.project(w.factors,observe) or w.factors
      return R.cut(fs,observe)
    end
    local G=geometry()
    local missing=G.open(w)
    if missing then open(missing) end
    return G.observe(w,observe)
  end
  if not next(s.extensions) then return close(s.tree) end
  local types,rows=nil,{}
  for _,name in ipairs(D.names(s.extensions)) do
    local r=close({s.tree,s.extensions[name]})
    types=types or D.copy(r.types)
    assert(not types.exterior and D.key(types)==D.key(r.types),'incompatible exterior reading')
    for row in R.rows(r) do
      row.exterior=name
      rows[#rows+1]=row
    end
  end
  types.exterior='string'
  return R.new(types,rows)
end

local function decide(q,lo,hi)
  local kind=q.kind
  if kind=='bounds' then return {lower=lo,upper=hi} end
  if kind=='exact' then
    if R.missing(hi,lo) then return nil,'unresolved' end
    return lo
  end
  if kind=='exists' or kind=='impossible' then
    local hit=next(lo.rows)~=nil
    if not hit and not R.empty(hi) then return nil,'unresolved' end
    if hit==(kind=='exists') then return true end
    return nil,'refuted',select(2,next(lo.rows))
  end
  local goal=q.target
  local counter,gap
  if kind=='exclude' then
    assert(D.key(goal.types)==D.key(lo.types),'incompatible headings')
    for k,row in pairs(goal.rows) do
      if lo.rows[k] then counter=row end
      if hi.rows[k] then gap=row end
    end
  else
    counter,gap=R.missing(goal,hi),R.missing(goal,lo)
    if kind=='equal' then
      counter=counter or R.missing(lo,goal)
      gap=gap or R.missing(hi,goal)
    end
  end
  if counter then return nil,'refuted',D.copy(counter) end
  if gap then return nil,'unresolved' end
  return goal
end

function W.establish(request)
  local s=assert(requests[request],'unknown request')
  local deps,conflict,missing={}
  local function open(name) missing=name; error('open',0) end
  local env=setmetatable({},{__index=function(_,name)
    local v=s.ctx.bindings[name]
    if not v then open(name) end
    deps[name]=v.stamp
    if v.conflict then conflict=name; error(v,0) end
    return v
  end})
  local function solve()
    local lo,hi=evaluate(s,env,false,open),evaluate(s,env,true,open)
    assert(not R.missing(lo,hi),'inconsistent bounds')
    return decide(s.q,lo,hi)
  end
  local ok,result,reason,bad=pcall(solve)
  if conflict then return nil,'conflict',conflict end
  if missing then return nil,'open',missing end
  if not ok then error(result,0) end
  if result==nil then return nil,reason,bad end
  local token=sealed()
  proofs[token]={scope=refs[s.ref].scope,deps=deps,result=result,kind=s.q.kind}
  return token
end

function W.continue(ref,token)
  local where,p=refs[ref],proofs[token]
  if not where or not p or p.scope~=where.scope then return nil,'binding' end
  for name,stamp in pairs(p.deps) do
    if where.ledger[name]~=stamp then return nil,'stale',name end
  end
  return D.copy(p.result),p.kind
end

return setmetatable(W,{__index=function(_,k)
  if k=='geometry' then
    W.geometry=expose(geometry(),'M P S F interface identify condition react boundary')
    return W.geometry
  end
end})
