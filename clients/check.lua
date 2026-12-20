-- A judgement at a fixed context, with any remaining live premises
-- checked on each use. Derivations and host entry points are receiver-owned.
local D=require 'worlds.data'
local E={}
-- A wire is a claim only. Recompute with the receiver's interpretation.
function E.establish(context,claim,derive)
  local answer,reason=derive(D.copy(context))
  if answer==nil then return nil,reason or 'unproved' end
  if D.key(answer)~=D.key(claim) then return nil,'evidence' end
  local key,value=D.key(context),D.copy(answer)
  return function(at)
    if D.key(at)~=key then return nil,'context' end
    return D.copy(value)
  end
end

local W=require 'worlds'
local R,Q=W.relation,W.equation

-- The greatest subset of good closed under every permitted edge.
function E.invariant(universe,good,edges)
  local states,arcs={},{}
  for x in pairs(universe) do
    if good[x] then states[#states+1]={x=x} end
    for y in pairs(edges[x] or {}) do
      assert(universe[y])
      arcs[#arcs+1]={x=x,y=y}
    end
  end
  local safe=R.new({x='string'},states)
  local edge=R.new({x='string',y='string'},arcs)
  local reaches=Q.cut({edge,Q.rename(Q.var('safe'),{x='y'})},{'x','y'})
  local unsafe=Q.cut({Q.minus(edge,reaches)},{'x'})
  local fixed=Q.solve(Q.nu('safe',safe,Q.minus(safe,unsafe)))
  local values={}
  for r in R.rows(fixed) do values[r.x]=true end
  return values
end
function E.surface(context,claim,limit)
  return E.establish(context,claim,function(c)
    if c.version~=4 then return nil,'version' end
    local parts={}
    for i,p in ipairs(c.plan) do parts[i]=W.bind(p.surface,p.at,p.rigid) end
    return W.publish(W.form(parts),c.expose,{limit=limit})
  end)
end
return E
