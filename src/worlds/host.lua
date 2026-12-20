local D,G=require 'worlds.data',require 'worlds.geometry'
local function retain(context,conclusion,rights,anchors)
  rights=D.copy(D.array(rights))
  local key,value=D.key(context,anchors),D.copy(conclusion,anchors)
  return function(at,old)
    if D.key(at,anchors)~=key then return nil,'context' end
    for _,s in ipairs(rights) do if old[s]~=2 then return nil,'spent' end end
    return D.copy(value,anchors)
  end
end

-- Sequential interpretation of selected subjects. A definition has one
-- rigid reference. Each issue has a distinct owner and a tuple of rights.
return function()
  local H,entries,roots={},setmetatable({},{__mode='k'}),{}
  local anchors=setmetatable({},{__mode='k'})
  local tag={__metatable='Worlds occurrence',__newindex=function() error('opaque binding') end}
  local function handle() return setmetatable({},tag) end
  local rows,state={home=G.M()},{old={},known={home=true}}
  local serial,busy,held=0,false,nil
  local function get(k) return assert(entries[k],'foreign binding') end
  function H.shape(k) return D.copy(get(k).context.shape,anchors) end
  function H.forward(k)
    local alias=handle()
    entries[alias],anchors[alias]=get(k),anchors[k]
    return alias
  end
  function H.select(k,shape,via)
    if held then return nil,"uncertain" end
    local h=get(k)
    if via~=nil and get(via)~=h then return nil,'binding' end
    local at=D.copy(h.context,anchors)
    if shape~=nil then at.shape=shape end
    return h.use(at,state.old)
  end

  local function propose(build)
    local nextRows,before,nextRoots=D.copy(rows),D.copy(state),D.copy(roots)
    local t,active,children,pending={},{},{},{}
    -- Earlier issues may be captured in this encounter. Discarded keys
    -- never enter the host correspondence, even after a failed observation.
    local scope=setmetatable({},{__mode='k',__index=anchors})
    local building=true
    local function fresh()
      assert(building,"closed encounter")
      assert(serial<math.maxinteger,'identity space exhausted')
      serial=serial+1; return 'v'..serial
    end
    function t.wire(scope)
      local x=fresh(); nextRows[x]=G.S('home',D.copy(scope))
      return x
    end
    function t.face(ins,outs)
      local f=fresh()
      nextRows[f]=G.F('home',D.copy(ins),D.copy(outs)); active[f]=true
    end
    function t.child(b) assert(building,"closed encounter"); children[#children+1]=b end
    function t.issue(definition,shape,value,roles,inputs)
      assert(building,"closed encounter")
      local name=D.key(definition)
      if not nextRoots[name] then
        nextRoots[name]=fresh(); nextRows[nextRoots[name]]=G.P('home')
      end
      local root,owner=nextRoots[name],fresh()
      nextRows[owner]=G.P('home')
      local rights={t.wire({{'r',root},{'s',owner}})}
      for _,role in ipairs(D.array(roles)) do
        assert(role=='s' or role=='r' or role=='bare','role')
        rights[#rights+1]=t.wire(role=='bare' and {} or {{role,owner}})
      end
      if inputs==nil then
        local ingress=t.wire()
        before.old[ingress]=2
        if before.declared then before.declared[ingress]=true end
        inputs={ingress}
      end
      t.face(inputs,rights)
      local key=handle()
      if value~=nil then D.key(value,scope) end
      local at={definition=D.copy(definition),owner=owner,shape=D.copy(shape,scope),roles=D.copy(roles)}
      local result={value=value,rights=rights,owner=owner,roles=roles,shape=shape}
      pending[key]={context=at,rights=rights,use=retain(at,result,rights,scope)}
      scope[key]=owner
      return key
    end
    local ok,result,observe=pcall(build,t)
    building=false
    if not ok then error(result,0) end
    if result==nil then return nil,observe end
    local after,reason=G.react(nextRows,before,active,nil,{children=children})
    if not after then return nil,reason end
    for _,h in pairs(pending) do
      for _,x in ipairs(h.rights) do if after.old[x]~=2 then return nil,'successor' end end
    end
    -- The allocator never reuses an issued name. Definition Points and
    -- all still live rights remain addressable, even through an alias.
    local keep={'home'}
    for _,root in pairs(nextRoots) do keep[#keep+1]=root end
    for id,o in pairs(after.old) do if o==2 then keep[#keep+1]=id end end
    local reduced,boundary=G.boundary(nextRows,after,keep)
    local function commit()
      rows,state,roots=reduced,boundary,nextRoots
      for k,h in pairs(pending) do entries[k],anchors[k]=h,h.context.owner end
      return result
    end
    if observe then
      local ran,ok,err=pcall(observe)
      if not ran or (ok==nil and err==nil) or err=='uncertain' then
        held=commit
        return nil,'uncertain'
      end
      if ok~=true then return nil,err or 'observation' end
    end
    return commit()
  end
  -- Host authority only. False attests no effect, true attests completion.
  function H.reconcile(completed)
    assert(not busy and held and type(completed)=='boolean','no pending decision')
    local commit=held
    held=nil
    if completed then return commit() end
    return false
  end
  function H.step(build)
    if held then return nil,'uncertain' end
    if busy then return nil,'busy' end
    busy=true
    local ok,answer,why=pcall(propose,build)
    busy=false
    if not ok then error(answer,0) end
    return answer,why
  end
  function H.withdraw(k,i)
    local h=get(k)
    assert(i==nil or math.type(i)=='integer','invalid index')
    local rights=i and {(assert(h.rights[i],'unknown right'))} or h.rights
    for _,id in ipairs(rights) do if state.old[id]~=2 then return nil,'spent' end end
    return H.step(function(t) t.face(rights,{}); return true end)
  end
  return H
end
