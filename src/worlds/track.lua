-- A finite list of named relational equations, in dependency order.
-- No new proof rules. Bound variables (including recursion) stay in Q.
local D,Q,R=require 'worlds.data',require 'worlds.equation',require 'worlds.relation'

local snapshot=R.check

return function(inputs,plan)
  local value,source,uses,terms={},{},{},{}
  for k,r in pairs(inputs) do
    assert(type(k)=='string','input name')
    value[k],source[k],uses[k]=snapshot(r),true,{}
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
      update(k,snapshot(r))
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
    local wanted=snapshot(claim)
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
