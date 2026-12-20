-- Finite typed factors. Nil is never a reading. The empty heading
-- has two relations: no rows (false) and one empty row (true).
local D=require 'worlds.data'
local R={}
local function merge(a,b)
  local out=D.copy(a)
  for k,v in pairs(b) do
    assert(a[k]==nil or a[k]==v,'incompatible port '..k)
    out[k]=v
  end
  return out
end
local function put(r,row) r.rows[D.key(row)]=row end
function R.new(types,rows)
  for k,t in pairs(types) do
    assert(type(k)=='string' and (t=='string' or t=='boolean' or t=='integer'),'bad heading')
  end
  local r={types=D.copy(types),rows={}}
  for _,row in ipairs(D.array(rows)) do
    for k,t in pairs(types) do
      assert((math.type(row[k])=='integer' and 'integer' or type(row[k]))==t,'bad reading '..k)
    end
    for k in pairs(row) do assert(types[k],'undeclared reading') end
    put(r,D.copy(row))
  end
  return r
end

-- Check the actual row keys as well as the types at an import boundary.
function R.check(value)
  local rows={}
  for _,row in pairs(value.rows) do rows[#rows+1]=row end
  local r=R.new(value.types,rows)
  assert(D.key(value)==D.key(r),'invalid relation encoding')
  return r
end

-- Number of distinct extensions of a key, saturated at two.
function R.multiplicity(r,key)
  assert(r.types[key],'unknown key')
  local counts={}
  for _,row in pairs(r.rows) do
    local k=row[key]
    counts[k]=math.min(2,(counts[k] or 0)+1)
  end
  return counts
end

-- Both operands have the same heading. Even {} is a witness.
function R.missing(a,b)
  assert(D.key(a.types)==D.key(b.types),'incompatible headings')
  for k,row in pairs(a.rows) do if not b.rows[k] then return row end end
end

local function join(a,b,keep,stats)
  local all=merge(a.types,b.types)
  local types={}
  for k in pairs(keep) do if all[k] then types[k]=all[k] end end
  local out=R.new(types,{})
  -- Index the right relation on the complete overlap. Keys are exact
  -- typed readings, including false. No product is built before matching.
  local shared,index={},{}
  for k in pairs(a.types) do if b.types[k] then shared[#shared+1]=k end end
  local function key(row)
    if #shared==0 then return true end
    if #shared==1 then return row[shared[1]] end
    local tuple={}
    for i,k in ipairs(shared) do tuple[i]=row[k] end
    return D.key(tuple)
  end
  for _,y in pairs(b.rows) do
    local k=key(y)
    local list=index[k] or {}
    list[#list+1]=y; index[k]=list
  end
  for _,x in pairs(a.rows) do
    for _,y in ipairs(index[key(x)] or {}) do
      if stats then
        if stats.work==stats.limit then error(stats,0) end
        stats.work=stats.work+1
      end
      local z={}
      for k in pairs(types) do
        if x[k]~=nil then z[k]=x[k] else z[k]=y[k] end
      end
      put(out,z)
    end
  end
  return out
end

-- Last use is computed from the whole plan, including its observer.
local function cut(factors,observe,memo,stats)
  local keep={}
  local schedule={}
  for _,k in ipairs(D.array(observe)) do keep[k]=true end
  local heading={}
  for i=#D.array(factors),1,-1 do
    schedule[i]=D.copy(keep)
    heading=merge(heading,factors[i].types)
    for k in pairs(factors[i].types) do keep[k]=true end
  end
  for _,k in ipairs(observe) do assert(heading[k],'unknown observation') end
  local out=R.new({},{{}})
  for i,f in ipairs(factors) do
    local function build() return join(out,f,schedule[i],stats) end
    out=memo and memo({'cut',out,f,schedule[i]},build) or build()
  end
  return out
end

function R.cut(factors,observe,memo)
  return cut(factors,observe,memo)
end

local function heading(plan)
  local types={}
  for _,f in ipairs(D.array(plan)) do types=merge(types,f.types) end
  return types
end

-- Eliminate the coordinate with fewest remaining neighbours. The order
-- is a cost heuristic only. Every factor mentioning the name meets here.
local function eliminate(plan,public,project)
  while true do
    local links={}
    for _,f in ipairs(plan) do
      for x in pairs(f.types) do if not public[x] then
        local adjacent=links[x] or {}
        for y in pairs(f.types) do if y~=x then adjacent[y]=true end end
        links[x]=adjacent
      end end
    end
    local k,width
    for x,adjacent in pairs(links) do
      local n=0
      for _ in pairs(adjacent) do n=n+1 end
      if not k or n<width or n==width and x<k then k,width=x,n end
    end
    if not k then return plan end
    local group,rest={},{}
    for _,f in ipairs(plan) do
      local list=f.types[k] and group or rest
      list[#list+1]=f
    end
    local result=project(group,k,links[k])
    if not result then return nil end
    rest[#rest+1]=result
    plan=rest
  end
end

function R.project(plan,observe,memo)
  local types,public=heading(plan),{}
  for _,k in ipairs(D.array(observe)) do public[k]=assert(types[k],'unknown observation') end
  return D.copy(eliminate(plan,public,function(group,_,keep)
    return R.cut(group,D.names(keep),memo)
  end))
end

local function restrict(row,types)
  local sub={}
  for x in pairs(types) do sub[x]=row[x] end
  return sub
end

-- Costs are nonnegative. Overflow sorts after every representable cost
-- and is reported only if no finite optimum can be returned.
local function add(a,b)
  if a>math.maxinteger-b then return math.huge end
  return a+b
end

-- Keep one cheapest extension at each exact separator assignment.
-- No private choice is fixed independently of the shared coordinates.
local function solve(plan,fixed,cost,stats)
  local factors,trace,prices={},{},{}
  for i,f in ipairs(plan) do
    if not next(f.rows) then return nil end
    factors[i]=f
  end
  local types=heading(plan)
  for _,k in ipairs(D.names(fixed)) do
    factors[#factors+1]=R.new({[k]=types[k]},{{[k]=fixed[k]}})
  end
  local function project(group,k,keep)
    stats.width=math.max(stats.width,#D.names(keep))
    local all=cut(group,D.names(heading(group)),nil,stats)
    if not next(all.rows) then return nil end
    local out=R.new(restrict(all.types,keep),{})
    local best,pick={},{}
    for _,row in pairs(all.rows) do
      local v=row[k]
      local score=cost[k] and cost[k][v] or 0
      for _,f in ipairs(group) do if prices[f] then
        score=add(score,prices[f][D.key(restrict(row,f.types))])
      end end
      local sub=restrict(row,keep)
      local key=D.key(sub)
      if not best[key] or score<best[key] or
         score==best[key] and D.key(v)<D.key(pick[key]) then
        best[key],pick[key],out.rows[key]=score,v,sub
      end
    end
    prices[out]=best
    trace[#trace+1]={name=k,keep=keep,pick=pick}
    return out
  end
  local roots=eliminate(factors,{},project)
  if not roots then return nil end
  local row,total={},0
  for _,f in ipairs(roots) do
    if prices[f] then total=add(total,prices[f][D.key{}]) end
  end
  for i=#trace,1,-1 do
    local step=trace[i]
    row[step.name]=step.pick[D.key(restrict(row,step.keep))]
  end
  return row,total
end

-- A closed, finite extension question. Only completed searches exclude.
function R.extend(plan,partial,options)
  if partial==nil then partial={} end
  if options==nil then options={} end
  D.key(partial); D.key(options)
  for k in pairs(options) do
    assert(k=='cost' or k=='limit' or k=='explain','unknown extension option')
  end
  assert(options.explain==nil or type(options.explain)=='boolean','explain flag')
  assert(options.cost==nil or type(options.cost)=='table','cost map')
  local cost,limit=options.cost or {},options.limit
  assert(limit==nil or math.type(limit)=='integer' and limit>=0,'invalid limit')
  local checked={}
  for i,f in ipairs(D.array(plan)) do D.key(f); checked[i]=R.check(f) end
  local types=heading(checked)
  local function reading(k,v)
    R.new({[k]=assert(types[k],'unknown binding')},{{[k]=v}})
  end
  for k,v in pairs(partial) do reading(k,v) end
  for k,charges in pairs(cost) do
    assert(types[k],'unknown cost coordinate')
    for v,n in pairs(charges) do
      reading(k,v)
      assert(math.type(n)=='integer' and n>=0,'invalid charge')
    end
  end
  local stats={limit=limit,work=0,width=0}
  local function search()
    local row,total=solve(checked,partial,cost,stats)
    if row then
      if total==math.huge then return nil,'overflow' end
      return row,total
    end
    if options.explain then
      local core=D.copy(partial)
      for _,k in ipairs(D.names(partial)) do
        core[k]=nil
        if solve(checked,core,{},stats) then core[k]=partial[k] end
      end
      stats.core=core
    end
    return nil,'excluded'
  end
  local ok,row,why=pcall(search)
  if not ok then
    if row==stats then return nil,'incomplete',stats end
    error(row,0)
  end
  return row,why,stats
end

-- A implies a conjunction exactly when it implies each factor. Return
-- the failed factor and an extendible projection, not an invented full row.
function R.subset(a,b,memo)
  if D.key(heading(a))~=D.key(heading(b)) then return nil,'heading' end
  for i,f in ipairs(b) do
    local names=D.names(f.types)
    local projection=R.cut(R.project(a,names,memo),names,memo)
    local row=R.missing(projection,f)
    if row then return false,i,row end
  end
  return true
end

-- Recheck the actual operands and build a parent using the replacement.
-- The segment must expose its complete heading. Cut private names first.
function R.replace(plan,first,last,candidate,memo)
  assert(math.type(first)=='integer' and math.type(last)=='integer' and
    first>=1 and last<=#D.array(plan) and first<=last,'bad interval')
  heading(plan)
  local old={}
  for i=first,last do old[#old+1]=plan[i] end
  local ok,i,row=R.subset(old,candidate,memo)
  if not ok then return nil,ok==nil and 'heading' or 'loss',i,row end
  ok,i,row=R.subset(candidate,old,memo)
  if not ok then return nil,'gain',i,row end
  local out={}
  for j=1,first-1 do out[#out+1]=plan[j] end
  for _,f in ipairs(candidate) do out[#out+1]=f end
  for j=last+1,#plan do out[#out+1]=plan[j] end
  return out
end

function R.rows(r)
  local key
  return function()
    local row
    key,row=next(r.rows,key)
    if row then return D.copy(row) end
  end
end
function R.empty(r) return not next(r.rows) end

-- Typed finite relational equations. A term and its free relations are data.
local Q={}
function Q.var(name) return {'var',name} end
function Q.cut(factors,keep) return {'cut',factors,keep} end
function Q.rename(term,names) return {'rename',term,names} end
function Q.minus(a,b) return {'minus',a,b} end
function Q.union(a,b) return {'union',a,b} end
-- Project keys with two distinct extensions. Equivalent to joining
-- two copies on the key and excluding the diagonal, without the square.
function Q.repeated(term,key) return {'repeated',term,key} end
function Q.let(x,definition,body) return {"let",x,definition,body} end
function Q.mu(x,domain,body) return {'mu',x,domain,body} end
function Q.nu(x,domain,body) return {'nu',x,domain,body} end

local function rename(a,names)
  local types,rows={},{}
  for k,v in pairs(names) do assert(a.types[k] and type(v)=='string','invalid coordinate') end
  for k,t in pairs(a.types) do
    local v=names[k] or k
    assert(type(v)=='string' and not types[v],'non-injective renaming')
    types[v]=t
  end
  for _,row in pairs(a.rows) do
    local z={}
    for k,v in pairs(row) do z[names[k] or k]=v end
    rows[#rows+1]=z
  end
  return R.new(types,rows)
end

-- Domain expressions must be independent of all enclosing recursive
-- variables. Polarity is relative to the binder, including nested duals.
-- Complement reverses the reading of free variables and local definitions.
-- Each recursive approximation remains a single relation.
function Q.solve(term,inputs,upper)
  local signed,tag=upper~=nil,{}
  local env,sign,level={},{},0
  -- Consult the free environment only at unbound occurrences.
  inputs=inputs or {}
  local function eval(t,positive,domain,check)
    if t.types then
      if signed then return R.check(t) end
      assert(type(t.rows)=="table","invalid relation")
      return t
    end
    local op,a,b,c=table.unpack(D.array(t))
    local arity=({var=2,cut=3,repeated=3,rename=3,union=3,minus=3,let=4,mu=4,nu=4})[op]
    assert(arity and #t==arity,'malformed equation')
    if op=='var' then
      assert(type(a)=='string','invalid variable')
      local binder=sign[a]
      assert(not binder or binder.level>domain and binder.positive==positive,'negative or domain recursion')
      local v=env[a]
      if v then
        if signed and v[tag] then return v[positive] end
        return v
      end
      local input=assert(inputs[a],'unbound equation')
      if signed then return positive==upper and input.upper or input.lower end
      return input
    elseif op=='cut' then
      local fs={}
      for i,f in ipairs(D.array(a)) do fs[i]=eval(f,positive,domain,check) end
      return R.cut(fs,b)
    elseif op=='repeated' then
      local r,rows=eval(a,positive,domain,check),{}
      for k,n in pairs(R.multiplicity(r,b)) do if n==2 then rows[#rows+1]={[b]=k} end end
      return R.new({[b]=r.types[b]},rows)
    elseif op=='rename' then
      return rename(eval(a,positive,domain,check),b)
    elseif op=='minus' or op=='union' then
      local x=eval(a,positive,domain,check)
      local y=eval(b,positive~=(op=='minus'),domain,check)
      assert(D.key(x.types)==D.key(y.types),'incompatible headings')
      local z=R.new(x.types,{})
      for k,v in pairs(x.rows) do if not y.rows[k] then z.rows[k]=v end end
      if op=='union' then for k,v in pairs(y.rows) do z.rows[k]=v end end
      return z
    end
    assert(type(a)=='string','invalid binder')
    local outer,polarity=env[a],sign[a]
    local top=eval(b,positive,level,check)
    if op=='let' then
      if signed then
        top={[tag]=true,[positive]=top,[not positive]=eval(b,not positive,level,check)}
      end
      env[a],sign[a]=top,nil
      local result=eval(c,positive,domain,check)
      env[a],sign[a]=outer,polarity
      return result
    end
    if signed then
      assert(D.key(top)==D.key(eval(b,not positive,level,check)),'unsettled recursive domain')
    end
    local bottom=R.new(top.types,{})
    level=level+1
    sign[a]={level=level,positive=positive,top=top,bottom=bottom}
    -- Check the maximum body, including parameters missed by iteration.
    -- Opposite polarity makes the least parameter the worst case.
    if check then
      local saved=env
      env={}
      for x,v in pairs(saved) do env[x]=v end
      for x,s in pairs(sign) do env[x]=s.positive==positive and s.top or s.bottom end
      local maximum=eval(c,positive,domain,true)
      assert(not R.missing(maximum,top),'outside domain')
      env=saved
    end
    local result=D.fixed(op=='mu' and bottom or top,function(x)
      env[a]=x
      return eval(c,positive,domain,false)
    end,function(x,y) return not R.missing(x,y) and not R.missing(y,x) end)
    level=level-1
    env[a],sign[a]=outer,polarity
    return result
  end
  return eval(term,true,0,true)
end

-- Derived equations only. Keep the entire obligation key until all
-- candidate reasons and their shared parameters have met.
local C={}
function C.gap(need,offer,key)
  return Q.minus(need,Q.cut({offer},key or D.names(need.types)))
end
function C.all(scope,need,offer,keep,key)
  return Q.minus(scope,Q.cut({C.gap(need,offer,key)},keep or D.names(scope.types)))
end

-- A block has nodes (...,v), obligations (...,v,a), enabled reasons
-- (...,v,a,r), required premises (...,v,a,r,p). Extra columns index
-- independent circumstances and survive every projection.
local function check(b)
  local h=D.copy(b.nodes.types)
  assert(h.v and not (h.a or h.r or h.p),'reserved coordinate')
  h.a=assert(b.need.types.a,'missing obligation')
  assert(D.key(b.need.types)==D.key(h),'obligation heading')
  h.r=assert(b.offer.types.r,'missing reason')
  assert(D.key(b.offer.types)==D.key(h),'reason heading')
  h.p=h.v
  assert(D.key(b.use.types)==D.key(h),'premise heading')
end

-- A reason is available iff every one of its premises holds.
-- A node holds iff every obligation has an available reason.
function C.reasons(b,z)
  check(b)
  local typed=Q.union(z,R.new(b.nodes.types,{}))
  local supplied=Q.cut({b.use,Q.rename(typed,{v='p'})},D.names(b.use.types))
  return C.all(b.offer,b.use,supplied)
end
function C.step(b,z)
  return C.all(b.nodes,b.need,C.reasons(b,z))
end
local function fixed(kind,scope,body)
  assert(kind=='mu' or kind=='nu','unknown fixed point')
  return Q[kind]('Z',scope,body)
end
function C.block(kind,b)
  return fixed(kind,b.nodes,C.step(b,Q.var('Z')))
end

-- Restrict sources, never their targets. A premise outside a fragment
-- is still an obligation, and may be supplied by its proved boundary.
local function restrict(b,scope)
  local function localRows(r) return R.cut({scope,r},D.names(r.types)) end
  return {nodes=scope,need=localRows(b.need),offer=localRows(b.offer),use=localRows(b.use)}
end

-- Even a wrong or stale hint is safe. Re-establish its positive part by
-- the declared extremum, and its negative part by the dual extremum.
function C.repair(kind,b,hint)
  check(b)
  local u,z=b.nodes,Q.var('Z')
  local outside=Q.solve(Q.minus(u,hint))
  local inside=Q.solve(Q.minus(u,outside))
  local yes=Q.solve(fixed(kind,inside,C.step(restrict(b,inside),z)))
  local dual=Q.minus(outside,C.step(restrict(b,outside),Q.minus(u,z)))
  local no=Q.solve(fixed(kind=='mu' and 'nu' or 'mu',outside,dual))
  local open=Q.solve(Q.minus(Q.minus(u,yes),no))
  local rest=C.step(restrict(b,open),Q.union(yes,z))
  local result=Q.solve(Q.union(yes,fixed(kind,open,rest)))
  return result,{inside=yes,outside=no,open=open}
end

R.equation,R.cover=Q,C
return R
