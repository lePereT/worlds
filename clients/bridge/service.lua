-- A received family, the affine Relay factory and a separately compiled
-- rendezvous. Each lane uses its own capture and grant. A further permit
-- authorises the factory to issue exactly one fresh bundle on completion.
local W,D,P=require 'worlds',require 'worlds.data',require 'clients.process'
local X,C,B=require 'bridge.x86',require 'bridge.contracts',require 'bridge.package'

local function gate(lane,m,claim)
  local plan,ports={},{}
  for i=1,m do
    local x,y='x'..i,'y'..i
    plan[i]={surface=lane,at={home='home',p='shared',x=x,y=y},rigid={home=true}}
    ports[#ports+1]=x; ports[#ports+1]=y
  end
  if not claim then
    local pieces={}
    for i,p in ipairs(plan) do pieces[i]=W.bind(p.surface,p.at,p.rigid) end
    return W.publish(W.form(pieces),ports)
  end
  local at={version=4,plan=plan,expose=ports}
  local use,why=require('clients.check').surface(at,claim)
  if not use then return nil,why end
  return use(at)
end

local function int(x)
  return math.type(x)=='integer' and x>=-2147483648 and x<=2147483647
end
return function(run,memo,factory,wire,catalogue,partner,unit,specialisations)
  if not partner or not unit then return nil,'missing partner' end
  local turn,err=C.admit('receiver',partner)
  if not turn then return nil,err end
  local lane,why=C.admit('lane',unit)
  if not lane then return nil,why end
  local rules=P.receive(wire.rules,'integer')
  local use,problem=P.check(rules,wire.law,wire.proof)
  if not use then return nil,problem end
  local context=P.context(rules,wire.law)
  local proof=assert(use(context))
  local body=D.copy(factory)
  assert(body.arity==1 and #body.capture==1 and body.capture[1].input==1 and
         body.authority==1 and body.remaining==1,'affine factory required')
  local choices={}
  for _,spill in ipairs{false,true} do
    local hex=X.emit(body,spill)
    local b,e=C.machine(body,{root=body.root,hex=hex},catalogue,memo)
    if not b then return nil,e end
    choices[spill]={hex=hex,child=b}
  end
  local H,byWidth=require('worlds').host(),{}
  for width,proposal in pairs(specialisations or {}) do
    assert(math.type(width)=='integer' and width>0)
    local verified,reason=gate(lane,width,proposal)
    if not verified then return nil,reason end
    byWidth[width]=verified
  end
  local S={forward=H.forward,shape=H.shape}
  local definition={body=body,control=context,policy='one-successor-v1'}
  local function issue(t,h,values,inputs)
    local roles={'bare'} -- one separate authority for successor formation
    for i=1,h.m do roles[2*i]='s'; roles[2*i+1]='bare' end
    return t.issue(definition,{width=h.m,sort='i32'},{control=h,values=values},roles,inputs)
  end
  function S.form(captures,n)
    local m=#D.array(captures)
    local h=P.start(rules,m,n)
    local values={}
    for i,v in ipairs(captures) do
      assert(int(v),'capture domain')
      values[i]=B.eval(body.capture[1],{v})
    end
    byWidth[m]=byWidth[m] or assert(gate(lane,m))
    return H.step(function(t) return issue(t,h,values) end)
  end
  function S.withdraw(k,i)
    if i=='permit' then return H.withdraw(k,2) end
    assert(math.type(i)=='integer' and i>=1 and i<=H.shape(k).width)
    return H.withdraw(k,2*i+2)
  end
  function S.available(k,q)
    local h,reason=H.select(k)
    if not h then return nil,reason end
    local control=h.value.control
    assert(proof.invariant[control.x])
    if q=='sustained' then return proof.law=='productive' end
    return P.question(control,q)
  end
  function S.apply(k,args,spill,via,split)
    local h,reason=H.select(k,{width=#D.array(args),sort='i32'},via)
    if not h then return nil,reason end
    local m=h.shape.width
    for _,x in ipairs(args) do if not int(x) then return nil,'domain' end end
    local successor,label=P.advance(h.value.control,args)
    if not successor then return nil,label end
    assert(proof.invariant[successor.x])
    local chosen=assert(choices[spill],'physical choice')
    local values,input=h.value.values,D.copy(args)
    return H.step(function(t)
      local initial,at,finish={}, {home='home'}, {h.rights[2]}
      for i=1,m do
        initial[i]=t.wire()
        at['x'..i]=t.wire(); at['y'..i]=t.wire()
      end
      t.face({h.rights[1]},initial)
      t.child(W.bind(byWidth[m],at,{home=true}))
      for i=1,m do
        local pc=t.wire()
        t.face({initial[i],h.rights[2*i+1],h.rights[2*i+2]},{pc})
        local receipt=C.link(t,chosen.child,turn,pc)
        local done=t.wire()
        local j=split and i or i%m+1
        t.face({receipt,at['y'..i]},{at['x'..j],done})
        finish[#finish+1]=done
      end
      local result={label=label,tuple={},code=chosen.hex,successor=issue(t,successor,values,finish)}
      return result,function()
        local want,got={},{}
        for i=1,m do
          want[i]={slot=i,code=chosen.hex,preserved=true,
                   value=B.eval(body.expression,{values[i],input[i]})}
        end
        for i=1,m do
          local actual=run(chosen.hex,input[i],{values[i]})
          local receipt,e=C.observe(actual,want[i])
          if not receipt then return nil,e end
          got[i]=receipt
          result.tuple[i]=receipt.value
        end
        return C.receipts(want,got)
      end
    end)
  end
  return S
end
