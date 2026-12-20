-- Relay supplies interpretation and the host supplies actual execution.
local W,B,C,D=require 'worlds',require 'bridge.package',require 'bridge.contracts',require 'worlds.data'
local function i32(x)
  assert(math.type(x)=='integer' and x>=-2147483648 and x<=2147483647,'Int outside target domain')
end
return function(run,memo,catalogue,partner)
  local H=require('worlds').host()
  local S={forward=H.forward}
  function S.form(package,args,role)
    assert(not package.order and #D.array(args)==package.arity,'factory arity')
    for _,x in ipairs(args) do i32(x) end
    role=role or 's'
    assert(role=='s' or role=='r')
    local values,roles={},{}
    for i,e in ipairs(package.capture) do
      values[i]=B.eval(e,args); i32(values[i]); roles[i]=role
    end
    if package.authority==1 then roles[#roles+1]='bare' end
    local shape={width=#values,authority=package.authority}
    return H.step(function(t)
      return t.issue(package.root,shape,{body=package,values=values},roles)
    end)
  end
  function S.withdraw(h,i)
    local s=H.shape(h)
    if i=='grant' then assert(s.authority==1); i=s.width+1
    else assert(math.type(i)=='integer' and i>=1 and i<=s.width) end
    return H.withdraw(h,i+1)
  end
  function S.apply(caller,arguments,receiver,proof,via)
    if not caller or not receiver then return nil,'missing receiver' end
    assert(#D.array(arguments)==2 and caller.order,'caller')
    local a,b=arguments[caller.order[1]],arguments[caller.order[2]]
    local left,why=H.select(a)
    if not left then return nil,why end
    local shape=H.shape(b)
    if shape.width~=receiver.width then return nil,'binding' end
    local right,problem=H.select(b,shape,via)
    if not right then return nil,problem end
    for i=1,left.shape.width do if left.roles[i]~='s' then return nil,'scope' end end
    for i=1,shape.width do if right.roles[i]~=receiver.role then return nil,'scope' end end
    local source,body=left.value.body,right.value.body
    if source.remaining~=0 or body.remaining~=1 then return nil,'arity' end
    local child,err=C.machine(body,proof,catalogue,memo)
    if not child then return nil,err end
    if not partner then return nil,'missing partner' end
    local turn,reason=C.admit('receiver',partner)
    if not turn then return nil,reason end
    local x=B.eval(source.expression,left.value.values); i32(x)
    local args=D.copy(right.value.values); args[#args+1]=x
    local expected=B.eval(body.expression,args)
    local hex=proof.hex
    return H.step(function(t)
      local arg,pc=t.wire(),t.wire()
      t.face(left.rights,{arg})
      right.rights[#right.rights+1]=arg
      t.face(right.rights,{pc})
      local receipt=C.link(t,child,turn,pc)
      local result={owner=right.owner,root=body.root,code=hex,receiver=caller.root,receipt=receipt}
      return result,function()
        local actual=run(hex,x,right.value.values)
        local ok,e=C.observe(actual,{slot=1,code=hex,value=expected,preserved=true})
        if ok then result.value=actual.value end
        return ok and true or nil,e
      end
    end)
  end
  return S
end
