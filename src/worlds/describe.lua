-- Embed one structural description at a fresh local naming. A supplied
-- ingress is a hypothesis here. Only the host can attest its availability.
local W,G=require 'worlds.legacy',require 'worlds.geometry'
return function(g)
  assert(W.is_geometry(g),'expected Geometry')
  local rows,names,active,known,old={},{},{},{},{}
  local count=0
  local function name(x)
    if not x then return end
    if names[x] then return names[x] end
    count=count+1
    local k='i'..count
    names[x]=k
    local kind=W.kind(x)
    if kind=='membrane' then rows[k]=G.M(name(W.parent(x)))
    elseif kind=='point' then rows[k]=G.P(name(W.membrane(x)))
    elseif kind=='strand' then
      local scope={}
      for i,p in ipairs(W.points(x)) do
        scope[i]={g:owns_point(p) and 's' or 'r',name(p)}
      end
      rows[k]=G.S(name(W.membrane(x)),scope)
    else
      local function ports(xs)
        local a={}
        for i,v in ipairs(xs) do a[i]=name(v) end
        return a
      end
      rows[k]=G.F(name(W.membrane(x)),ports(W.inputs(x)),ports(W.outputs(x)))
      active[k]=true
    end
    return k
  end
  for _,xs in ipairs{g:membranes(),g:points(),g:strands(),g:faces()} do
    for _,x in ipairs(xs) do name(x) end
  end
  local function mark(k)
    while k and not known[k] do known[k]=true; k=rows[k].home end
  end
  for _,s in ipairs(g:ingress()) do
    local k=name(s)
    old[k]=2
    mark(rows[k].home)
    for _,p in ipairs(rows[k].scope) do if p[1]=='s' then mark(p[2]) end end
  end
  return {rows=rows,before={known=known,old=old},active=active},names
end
