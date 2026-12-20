-- Two identical closures are issued. A wrapper must retain exactly the
-- first one, even when it is used through a second forwarding handle.
local H=require('worlds').host()
local function issue(name,value,shape)
  return assert(H.step(function(t) return t.issue(name,shape or {},value,{'r'}) end))
end
local a,b=issue('add',7),issue('add',7)
local alias=H.forward(a)
local sa,sb=H.select(a),H.select(b)
assert(sa.owner~=sb.owner and sa.value==sb.value)
assert(H.select(a,nil,alias) and not H.select(a,nil,b))

local wrapper=issue('apply',{callee=alias},{callee=a})
local selected=assert(H.select(wrapper,{callee=alias}))
assert(H.select(selected.value.callee).owner==sa.owner)
assert(not H.select(wrapper,{callee=b}))

-- Control. Keep the exact alias in the trusted adapter, and ordinary
-- data in the wrapper. Only the actual occurrence can authorise the call.
local outer=issue('apply',{slot=1})
local bindings={alias}
local function apply(via)
  local chosen=bindings[H.select(outer).value.slot]
  local selected,why=H.select(chosen,nil,via)
  if not selected then return nil,why end
  return H.step(function(t)
    t.face(selected.rights,{})
    return selected.value+5
  end)
end
local wrong,why=apply(b)
assert(not wrong and why=='binding')
assert(apply(a)==12)
local replay,reason=apply(alias)
assert(not replay and reason=='spent' and H.select(b))
print('Capture control passed. Exact alias spent once, sibling untouched')
