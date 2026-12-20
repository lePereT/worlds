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

-- Exploratory question. Does the public value boundary support a nested
-- handle? Distinguish explicit rejection, an unusable copy and substitution.
local limitations=0
local ok,wrapper=pcall(issue,'apply',{callee=alias},{callee=a})
if ok then
  local selected=assert(H.select(wrapper))
  local accepted,nested=pcall(H.select,selected.value.callee)
  if accepted and nested then
    assert(nested.owner==sa.owner,'callee changed')
  else
    assert(not accepted and tostring(nested):find('foreign binding',1,true),tostring(nested))
    print('LIMIT  A copied callee is foreign to its issuing host')
    limitations=limitations+1
  end
  if H.select(wrapper,{callee=b}) then
    print('LIMIT  Shape comparison cannot distinguish two opaque handles')
    limitations=limitations+1
  end
else
  print('LIMIT  Nested handles refused at issue',wrapper)
  limitations=limitations+1
end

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
if arg[1]=='--strict' then assert(limitations==0,'nested capture pressure remains open') end
