-- Typed finite relational equations. A term and its free relations are data.
local D,R=require 'worlds.data',require 'worlds.relation'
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

-- Establish equality on the supplied complete open coordinates. Refusal
-- and existence are queries on relations, including the empty heading.
function Q.establish(context,claim)
  local answer=Q.solve(context.term,context.inputs)
  for i,pair in ipairs{{answer,claim},{claim,answer}} do
    local row=R.missing(pair[1],pair[2])
    if row then return nil,i==1 and 'loss' or 'gain',D.copy(row) end
  end
  return require('worlds.residual').establish(context,claim,function() return answer end)
end
return Q
