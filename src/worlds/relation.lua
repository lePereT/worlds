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

local function join(a,b,keep)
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
function R.cut(factors,observe,memo)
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
    local function build() return join(out,f,schedule[i]) end
    out=memo and memo({'cut',out,f,schedule[i]},build) or build()
  end
  return out
end

local function heading(plan)
  local types={}
  for _,f in ipairs(D.array(plan)) do types=merge(types,f.types) end
  return types
end

-- Eliminate each private coordinate among just the factors which use
-- it. The returned factors can themselves be published or consumed.
function R.publish(plan,observe,memo)
  local types,public,order=heading(plan),{},{}
  for _,k in ipairs(D.array(observe)) do public[k]=assert(types[k],'unknown observation') end
  for k in pairs(types) do if not public[k] then order[#order+1]=k end end
  table.sort(order)
  for _,k in ipairs(order) do
    local localPlan,rest,keep={},{},{}
    for _,f in ipairs(plan) do
      if f.types[k] then
        localPlan[#localPlan+1]=f
        for x in pairs(f.types) do if x~=k then keep[x]=true end end
      else rest[#rest+1]=f end
    end
    rest[#rest+1]=R.cut(localPlan,D.names(keep),memo)
    plan=rest
  end
  return D.copy(plan)
end

-- Existentially project a finite relation to an edge predicate for logic.pre.
function R.edges(r,source,target)
  assert(r.types[source]=='string' and r.types[target]=='string','edge signature')
  local edges={}
  for _,row in pairs(r.rows) do
    local x,y=row[source],row[target]
    edges[x]=edges[x] or {}
    edges[x][y]=true
  end
  return edges
end

-- A implies a conjunction exactly when it implies each factor. Return
-- the failed factor and an extendible projection, not an invented full row.
function R.subset(a,b,memo)
  if D.key(heading(a))~=D.key(heading(b)) then return nil,'heading' end
  for i,f in ipairs(b) do
    local names=D.names(f.types)
    local projection=R.cut(R.publish(a,names,memo),names,memo)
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

function R.install(plan,i,candidate)
  return R.replace(plan,i,i,{candidate})
end
return R
