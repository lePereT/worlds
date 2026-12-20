-- Representation-neutral content-addressed Package equation graph.
-- Templates and contracts are opaque canonical tables owned by relay.package.
local Canonical=require('relay.canonical')
local Digest=require('relay.digest')
local Graph=require('relay.graph')
local S=require('relay.support')
local M={}
local seal,state,is=S.kind()

local ROOT_PREFIX='relay:root:cubehash512:'
local SCC_DOMAIN='relay-package-scc-v2:'
local ENTRY_DOMAIN='relay-package-entry-v2:'
local BUNDLE_DOMAIN='relay-package-bundle-v2:'
local ALT_DOMAIN='relay-package-alternative-v2:'
-- v8 permits a selected Form to receive an earlier hole's entire tentative
-- result *after* that Form's own exact capture prefix. The prefix length is
-- known only at selection. Existing semantic root hash domains are unchanged.
local PAYLOAD_KIND='relay-pure-package-v8'

local function copy_plain(x)
  if type(x)~='table' then return x end
  local out={}
  for k,v in pairs(x) do out[k]=copy_plain(v) end
  return out
end

local function sig_data(sig)
  assert(type(sig)=='table','Package root signature required')
  return {
    authority={
      inputs=assert(sig.authority and sig.authority.inputs),
      outputs=assert(sig.authority and sig.authority.outputs),
    },
    values={
      inputs=assert(sig.values and sig.values.inputs),
      outputs=assert(sig.values and sig.values.outputs),
    },
  }
end

local function result_data(result)
  assert(type(result)=='table','Package root result required')
  local outputs=assert(result.values and result.values.outputs)
  assert(outputs=='all' or
    (type(outputs)=='number' and outputs%1==0 and outputs>=0),
    'Package result output extent must be finite or abstract')
  local out={values={outputs=outputs}}
  if result.authority~=nil then
    assert(type(result.authority)=='table','Package published authority projection required')
    local projection={}
    for _,side in ipairs{'inputs','outputs'} do
      local positions=result.authority[side]
      if positions~=nil then
        assert(positions=='all' or type(positions)=='table',
          'Package authority projection must select ports or all')
        if positions=='all' then projection[side]='all'
        else
          local seen={}
          projection[side]={}
          for i,pos in ipairs(positions) do
            assert(type(pos)=='number' and pos%1==0 and pos>=1 and not seen[pos],
              'Package authority projection ports must be positive and distinct')
            seen[pos]=true projection[side][i]=pos
          end
        end
      end
    end
    out.authority=projection
  end
  if result.contract~=nil then
    assert(type(result.contract)=='table' and type(result.contract.signature)=='table',
      'Package result contract required')
    Canonical.encode(result.contract)
    out.contract=copy_plain(result.contract)
  end
  if result.value_contract~=nil then
    assert(type(result.value_contract)=='table' and
      type(result.value_contract.signature)=='table',
      'Package result value contract required')
    Canonical.encode(result.value_contract)
    out.value_contract=copy_plain(result.value_contract)
  end
  return out
end

local function root_string(x)
  return type(x)=='string' and x:match('^relay:root:cubehash512:%x+$')~=nil
end

local function normal_links(links)
  local out={}
  for i,link in ipairs(links or {}) do out[i]=copy_plain(link) end
  return out
end

local function opaque_payload(payload,what)
  assert(type(payload)=='table' and type(payload.signature)=='table',what..' required')
  Canonical.encode(payload)
  return copy_plain(payload)
end

local function normal_parameters(parameters)
  local rows,names={},{}
  for i,p in ipairs(parameters or {}) do
    assert(type(p)=='table','Package root parameter required')
    local name=p.name or tostring(i)
    assert(type(name)=='string' and name~='','Package root parameter name required')
    assert(not names[name],'duplicate Package root parameter')
    assert((p.contract~=nil)~=(p.result~=nil),
      'Package root parameter requires exactly one of contract or result')
    names[name]=i
    if p.contract~=nil then
      rows[i]={contract=opaque_payload(p.contract,'Package root parameter contract')}
    else
      rows[i]={result=result_data(p.result)}
    end
  end
  return rows,names
end

local function normal_target(target,parameter_names)
  if type(target)=='string' then
    assert(target~='','Package local target required')
    return {definition=target}
  end
  assert(type(target)=='table','Package hole target required')
  if target.root then
    assert(root_string(target.root),'Package external target requires semantic root')
    return {root=target.root}
  end
  if target.definition then
    assert(type(target.definition)=='string' and target.definition~='',
      'Package local target required')
    return {definition=target.definition}
  end
  if target.parameter then
    local p=target.parameter
    if type(p)=='string' then p=assert(parameter_names[p],'unknown Package root parameter') end
    assert(type(p)=='number' and p%1==0 and p>=1,
      'Package root parameter index required')
    return {parameter=p}
  end
  if target.value then
    local selector=target.value
    assert(type(selector)=='table' and
      type(selector.hole)=='number' and selector.hole%1==0 and selector.hole>=1 and
      type(selector.port)=='number' and selector.port%1==0 and selector.port>=1,
      'Package value-selected hole needs a preceding hole and positive selector port')
    return {value={hole=selector.hole,port=selector.port}}
  end
  error('Package hole target requires root, definition, parameter or value',2)
end

local function normal_names(names)
  local out={}
  for i,n in ipairs(names or {}) do
    assert(type(n)=='number' and n%1==0 and n>=1,
      'Package exact-name argument must be a positive position')
    out[i]=n
  end
  return out
end

local function normal_arguments(arguments,parameter_names)
  local out={}
  for i,target in ipairs(arguments or {}) do
    local argument=normal_target(target,parameter_names)
    assert(not argument.value,
      'value-selected Package target is a hole, not a root-parameter argument')
    out[i]=argument
  end
  return out
end

local function source_definitions(spec)
  local by_identity,identities={},{ }
  for identity,definition in pairs(assert(spec.roots,'Package roots required')) do
    assert(type(identity)=='string' and identity~='','Package source root name required')
    assert(not by_identity[identity],'duplicate Package source root')
    local parameters,parameter_names=normal_parameters(definition.parameters)
    assert((definition.signature~=nil)~=(definition.result~=nil),
      'Package root requires exactly one of signature or result')
    local row={
      identity=identity,
      parameters=parameters,
      alternatives={},
    }
    if definition.signature~=nil then row.signature=sig_data(definition.signature)
    else row.result=result_data(definition.result) end
    if definition.names~=nil then
      assert(type(definition.names)=='number' and definition.names%1==0 and
        definition.names>=0,'Package exact-name context must be a natural number')
      if definition.names>0 then row.names=definition.names end
    end
    for i,alternative in ipairs(definition.alternatives or {}) do
      local holes={}
      for h,hole in ipairs(alternative.holes or {}) do
        local target=normal_target(hole.target,parameter_names)
        if target.value then
          assert(target.value.hole<h,
            'value-selected Package target must depend on an earlier hole')
          assert(#(hole.arguments or {})==0 and #(hole.names or {})==0,
            'value-selected Package target cannot invent root bindings or exact names')
        end
        local supply=hole.supply
        if supply then
          assert(target.value,
            'dependent Package supply requires a value-selected Form')
          assert(type(supply)=='table' and type(supply.hole)=='number' and
            supply.hole%1==0 and supply.hole>=1 and supply.hole<h and
            supply.hole~=target.value.hole,
            'dependent Package supply must name a distinct preceding hole')
          assert(#(hole.links or {})==0,
            'dependent Package supply has its own exact application correspondence')
        end
        holes[h]={
          target=target,
          arguments=normal_arguments(hole.arguments,parameter_names),
          names=normal_names(hole.names),
          links=normal_links(hole.links),
          supply=supply and {hole=supply.hole} or nil,
          value_contract=hole.value_contract and
            opaque_payload(hole.value_contract,'Package hole value contract') or nil,
        }
      end
      row.alternatives[i]={
        template=opaque_payload(alternative.template,'Package alternative template'),
        holes=holes,
      }
    end
    if row.result then
      for _,alternative in ipairs(row.alternatives) do
        if #alternative.holes==0 then
          local sig=alternative.template.signature
          assert(sig and sig.values and (row.result.values.outputs=='all' or
            sig.values.outputs==row.result.values.outputs),
            'Package result arity disagrees with an alternative')
        end
      end
    end
    if definition.preference~=nil then
      assert(type(definition.preference)=='table',
        'Package preference must be an alternative ordering')
      assert(#definition.preference==#row.alternatives,
        'Package preference must order every alternative exactly once')
      local seen={}
      row.preference={}
      for i,index in ipairs(definition.preference) do
        assert(type(index)=='number' and index%1==0 and index>=1 and
          index<=#row.alternatives,'Package preference alternative index invalid')
        assert(not seen[index],'Package preference repeats an alternative')
        seen[index]=true
        row.preference[i]=index
      end
    end
    by_identity[identity]=row
    identities[#identities+1]=identity
  end
  assert(#identities>0,'Package requires at least one root')
  return by_identity,identities
end

local function dependencies(row,known)
  local seen,out={},{}
  for _,alternative in ipairs(row.alternatives) do
    for _,hole in ipairs(alternative.holes) do
      local refs={hole.target}
      for _,argument in ipairs(hole.arguments or {}) do refs[#refs+1]=argument end
      for _,ref in ipairs(refs) do
        local id=ref.definition
        if id then
          assert(known[id],'Package local definition is undefined: '..tostring(id))
          if not seen[id] then seen[id]=true out[#out+1]=id end
        end
      end
    end
  end
  table.sort(out)
  return out
end

local function transform_target(target,slot,roots)
  if target.root then return {root=target.root} end
  if target.parameter then return {parameter=target.parameter} end
  if target.value then return {value=copy_plain(target.value)} end
  if slot and slot[target.definition] then return {slot=slot[target.definition]} end
  return {root=assert(roots[target.definition],'Package dependency root unresolved')}
end

local function semantic_row(row,transform)
  local alternatives,rendered={},{ }
  for i,alternative in ipairs(row.alternatives) do
    local holes={}
    for h,hole in ipairs(alternative.holes) do
      local hole_row={target=transform(hole.target),links=copy_plain(hole.links)}
      if hole.supply then hole_row.supply=copy_plain(hole.supply) end
      if hole.value_contract then
        hole_row.value_contract=copy_plain(hole.value_contract)
      end
      if #(hole.arguments or {})>0 then
        hole_row.arguments={}
        for j,argument in ipairs(hole.arguments) do
          hole_row.arguments[j]=transform(argument)
        end
      end
      if #(hole.names or {})>0 then hole_row.names=copy_plain(hole.names) end
      holes[h]=hole_row
    end
    rendered[i]={template=copy_plain(alternative.template),holes=holes}
    alternatives[i]=rendered[i]
  end
  table.sort(alternatives,function(a,b) return Canonical.encode(a)<Canonical.encode(b) end)
  local unique,last={},nil
  for _,alternative in ipairs(alternatives) do
    local bytes=Canonical.encode(alternative)
    if bytes~=last then unique[#unique+1]=alternative last=bytes end
  end
  local out={
    parameters=copy_plain(row.parameters),
    alternatives=unique,
  }
  if row.signature then out.signature=copy_plain(row.signature)
  else out.result=copy_plain(row.result) end
  if row.preference then
    out.preference={}
    for i,index in ipairs(row.preference) do
      out.preference[i]=Digest.content(ALT_DOMAIN,Canonical.encode(rendered[index]))
    end
  end
  if row.names then out.names=row.names end
  return out
end

local function derive(by_identity,identities,options)
  local edges={}
  for _,id in ipairs(identities) do edges[id]=dependencies(by_identity[id],by_identity) end
  local groups,which=Graph.components(identities,function(id) return edges[id] end)
  local roots,done={},{}
  local limit=(options and options.max_scc_permutations) or 200000

  local resolve_group
  resolve_group=function(group_index)
    if done[group_index] then return 'Hit' end
    local members=groups[group_index]
    for _,id in ipairs(members) do
      for _,dependency in ipairs(edges[id]) do
        local other=which[dependency]
        if other~=group_index then
          local kind,detail=resolve_group(other)
          if kind~='Hit' then return kind,detail end
        end
      end
    end
    local choices=Graph.factorial_limit(#members,limit)
    if choices>limit then
      return 'Deferred',{
        reason='package-scc-canonicalisation-work-limit',choices=choices,limit=limit,
      }
    end

    local best,minimisers=nil,{}
    Graph.permutations(members,function(permutation)
      local slot={}
      for i,id in ipairs(permutation) do slot[id]=i end
      local rows={}
      for i,id in ipairs(permutation) do
        rows[i]=semantic_row(by_identity[id],function(target)
          return transform_target(target,slot,roots)
        end)
      end
      local bytes=Canonical.encode({members=rows})
      if best==nil or bytes<best then
        best=bytes
        minimisers={{slot=slot}}
      elseif bytes==best then
        minimisers[#minimisers+1]={slot=slot}
      end
    end)

    local fingerprint=Digest.content(SCC_DOMAIN,assert(best))
    for _,id in ipairs(members) do
      local positions,seen={},{}
      for _,minimiser in ipairs(minimisers) do
        local position=minimiser.slot[id]
        if not seen[position] then seen[position]=true positions[#positions+1]=position end
      end
      table.sort(positions)
      roots[id]=ROOT_PREFIX..Digest.content(ENTRY_DOMAIN,Canonical.encode{
        scc=fingerprint,orbit=positions,
      })
    end
    done[group_index]=true
    return 'Hit'
  end

  for i=1,#groups do
    local kind,detail=resolve_group(i)
    if kind~='Hit' then return kind,nil,nil,detail end
  end

  local by_root={}
  for _,id in ipairs(identities) do
    local root=assert(roots[id])
    local row=semantic_row(by_identity[id],function(target)
      return transform_target(target,nil,roots)
    end)
    row.root=root
    local old=by_root[root]
    if old then
      assert(Canonical.encode(old)==Canonical.encode(row),
        'symmetric Package roots disagree on resolved meaning')
    else
      by_root[root]=row
    end
  end
  return 'Hit',roots,by_root
end

local function make(by_root,aliases)
  local roots={}
  for root in pairs(by_root) do roots[#roots+1]=root end
  table.sort(roots)
  local definitions={}
  for i,root in ipairs(roots) do definitions[i]=copy_plain(by_root[root]) end
  local payload={kind=PAYLOAD_KIND,definitions=definitions}
  local bytes=Canonical.encode(payload)
  return seal{
    payload=payload,
    bytes=bytes,
    bundle=Digest.content(BUNDLE_DOMAIN,bytes),
    by_root=by_root,
    aliases=aliases or {},
  }
end

function M.is(x) return is(x) end
function M.bytes(package) return assert(state(package),'Package graph required').bytes end
function M.bundle(package) return assert(state(package),'Package graph required').bundle end

function M.define(spec)
  assert(type(spec)=='table','Package graph specification required')
  local by_identity,identities=source_definitions(spec)
  local kind,roots,by_root,detail=derive(by_identity,identities,spec)
  if kind~='Hit' then return kind,nil,detail end
  return make(by_root,roots)
end

function M.definition_root(package,name)
  local st=assert(state(package),'Package graph required')
  if name~=nil then
    if st.by_root[name] then return name end
    return st.aliases[name]
  end
  local only=nil
  for root in pairs(st.by_root) do
    if only then return nil end
    only=root
  end
  return only
end
M.root=M.definition_root

function M.roots(package)
  local st=assert(state(package),'Package graph required')
  local out={}
  for root in pairs(st.by_root) do out[#out+1]=root end
  table.sort(out)
  return out
end

function M.definition(package,root)
  local st=assert(state(package),'Package graph required')
  root=M.root(package,root) or root
  local row=st.by_root[root]
  return row and copy_plain(row) or nil
end

function M.alternative_id(alternative)
  assert(type(alternative)=='table','Package alternative required')
  return Digest.content(ALT_DOMAIN,Canonical.encode(alternative))
end

local function source_from_resolved(definition,by_root)
  local row={
    identity=definition.root,
    parameters=copy_plain(definition.parameters or {}),
    alternatives={},
  }
  if definition.signature then row.signature=copy_plain(definition.signature)
  else row.result=copy_plain(definition.result) end
  if definition.names then row.names=definition.names end
  if definition.preference then
    local by_id={}
    for i,alternative in ipairs(definition.alternatives or {}) do
      by_id[Digest.content(ALT_DOMAIN,Canonical.encode(alternative))]=i
    end
    row.preference={}
    for i,id in ipairs(definition.preference) do
      row.preference[i]=assert(by_id[id],
        'Package preference references a missing alternative')
    end
  end
  for i,alternative in ipairs(definition.alternatives or {}) do
    local holes={}
    for h,hole in ipairs(alternative.holes or {}) do
      local target=hole.target
      if target.root and by_root[target.root] then target={definition=target.root}
      else target=copy_plain(target) end
      local hole_row={target=target,links=copy_plain(hole.links)}
      if hole.supply then hole_row.supply=copy_plain(hole.supply) end
      if hole.value_contract then
        hole_row.value_contract=copy_plain(hole.value_contract)
      end
      if #(hole.arguments or {})>0 then
        hole_row.arguments={}
        for j,argument in ipairs(hole.arguments) do
          local value=argument
          if argument.root and by_root[argument.root] then value={definition=argument.root}
          else value=copy_plain(argument) end
          hole_row.arguments[j]=value
        end
      end
      if #(hole.names or {})>0 then hole_row.names=copy_plain(hole.names) end
      holes[h]=hole_row
    end
    row.alternatives[i]={template=copy_plain(alternative.template),holes=holes}
  end
  return row
end

local function verify(by_root,options)
  local by_identity,identities={},{ }
  for root,definition in pairs(by_root) do
    by_identity[root]=source_from_resolved(definition,by_root)
    identities[#identities+1]=root
  end
  local kind,roots,rebuilt,detail=derive(by_identity,identities,options)
  if kind~='Hit' then return kind,detail end
  for old in pairs(by_root) do
    if roots[old]~=old then return 'Retry','Package carried a non-derived semantic root' end
    if Canonical.encode(rebuilt[old])~=Canonical.encode(by_root[old]) then
      return 'Retry','Package definition disagrees with derived meaning'
    end
  end
  return 'Hit'
end

function M.decode_checked(bytes,options)
  assert(type(bytes)=='string','Package bytes required')
  local payload=Canonical.decode(bytes)
  assert(type(payload)=='table' and payload.kind==PAYLOAD_KIND,
    'not a Relay Package graph')
  assert(Canonical.encode(payload)==bytes,'Package bytes are not canonical')
  local by_root,last={},nil
  for _,definition in ipairs(payload.definitions or {}) do
    local root=assert(definition.root,'Package definition root required')
    assert(root_string(root),'Package semantic root required')
    assert(not last or last<root,'Package definitions must be root sorted')
    last=root
    by_root[root]=copy_plain(definition)
  end
  local kind,detail=verify(by_root,options)
  if kind~='Hit' then return kind,nil,detail end
  return 'Hit',make(by_root,{})
end

function M.decode(bytes,options)
  local kind,package,detail=M.decode_checked(bytes,options)
  assert(kind=='Hit',detail or kind)
  return package
end

function M.link(packages,options)
  assert(type(packages)=='table' and #packages>0,'Package graph link inputs required')
  local by_root={}
  for _,package in ipairs(packages) do
    local st=assert(state(package),'Package graph link requires Package graph')
    for root,definition in pairs(st.by_root) do
      local old=by_root[root]
      if old then
        assert(Canonical.encode(old)==Canonical.encode(definition),
          'Package semantic-root collision')
      else
        by_root[root]=copy_plain(definition)
      end
    end
  end
  local kind,detail=verify(by_root,options)
  if kind~='Hit' then return kind,nil,detail end
  return 'Hit',make(by_root,{})
end

function M.dependencies(package,root,bindings)
  local st=assert(state(package),'Package graph required')
  root=M.root(package,root) or root
  local definition=assert(st.by_root[root],'Package root not linked')
  local seen,out={},{}
  local function add(x)
    if x and not seen[x] then seen[x]=true out[#out+1]=x end
  end
  local row=bindings and bindings[root]
  local function resolved(ref)
    if ref.root then return ref.root end
    if ref.parameter then return row and row[ref.parameter] or nil end
    return nil
  end
  for _,alternative in ipairs(definition.alternatives) do
    for _,hole in ipairs(alternative.holes) do
      add(resolved(hole.target))
      for _,argument in ipairs(hole.arguments or {}) do add(resolved(argument)) end
    end
  end
  table.sort(out)
  return out
end

function M.parameter_count(package,root)
  local definition=assert(M.definition(package,root),'Package root not linked')
  return #(definition.parameters or {})
end

M.ROOT_PREFIX=ROOT_PREFIX
return M
