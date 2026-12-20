-- Data boundaries and conservative, content-addressed reuse.
local D={}
function D.array(t)
  assert(type(t)=='table' and nil==getmetatable(t),'plain array required')
  local n=0
  for k in pairs(t) do
    assert(math.type(k)=='integer' and k>0 and k<=#t,'dense array required')
    n=n+1
  end
  assert(n==#t,'sparse array')
  return t
end
function D.names(t,compare)
  local xs={}
  for x in pairs(t) do xs[#xs+1]=x end
  table.sort(xs,compare)
  return xs
end
-- With a host-supplied correspondence, references are atoms. Only
-- the issuing host can supply their targets. No marker is read from data.
function D.copy(x,anchors)
  if type(x)~='table' then return x end
  if anchors and anchors[x] then return x end
  assert(getmetatable(x)==nil,'unbound or foreign reference')
  local out={}
  for k,v in pairs(x) do out[k]=D.copy(v,anchors) end
  return out
end
function D.key(x,anchors,path)
  if anchors and anchors[x] then return "@"..D.key(anchors[x]) end
  if type(x)=='string' then return #x..':'..x end
  if type(x)=='boolean' then return x and 'T' or 'F' end
  if math.type(x)=='integer' then return 'i'..x..';' end
  assert(type(x)=='table' and nil==getmetatable(x),'plain data required')
  path=path or {}
  assert(not path[x],'cyclic data')
  path[x]=true
  local fields={}
  for k,v in pairs(x) do
    assert(type(k)~='table','scalar key required')
    fields[#fields+1]=D.key(k)..D.key(v,anchors,path)
  end
  path[x]=nil
  table.sort(fields)
  return '{'..table.concat(fields)..'}'
end
-- Callers supply a monotone finite step and the appropriate extremum.
function D.fixed(x,step,equal)
  while true do
    local y=step(x)
    if equal(x,y) then return y end
    x=y
  end
end
function D.memo()
  local store={}
  local stats={hits=0,builds=0}
  local function use(input,build)
    local key=D.key(input)
    if store[key]~=nil then
      stats.hits=stats.hits+1
      return D.copy(store[key])
    end
    local v=build()
    stats.builds=stats.builds+1
    store[key]=D.copy(v)
    return v
  end
  return use,stats
end
return D
