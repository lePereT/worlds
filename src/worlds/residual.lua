-- A judgement at a fixed context, with any remaining live premises
-- checked on each use. Derivations and host entry points are receiver-owned.
local D=require 'worlds.data'
local E={}
function E.retain(context,conclusion,rights)
  rights=D.copy(D.array(rights))
  local key,value=D.key(context),D.copy(conclusion)
  return function(at,old)
    if D.key(at)~=key then return nil,'context' end
    for _,s in ipairs(rights) do if old[s]~=2 then return nil,'spent' end end
    return D.copy(value)
  end
end

-- A wire is a claim only. Recompute with the receiver's interpretation.
function E.establish(context,claim,derive)
  local answer,reason=derive(D.copy(context))
  if answer==nil then return nil,reason or 'unproved' end
  if D.key(answer)~=D.key(claim) then return nil,'evidence' end
  return E.retain(context,answer,{})
end
return E
