-- Project a deliberately small subset of Relay Package v8. No source AST.
local Pack,C=require 'relay.internal.package_graph',require 'relay.canonical'
local D=require 'worlds.data'
local B={}
local function equal(x,y) assert(C.encode(x)==C.encode(y),'unsupported Relay structure') end
local function only(xs) assert(#D.array(xs)==1,'expected singleton'); return xs[1] end
local function profile(t,allowGrant)
  assert(t.representation=='relay-meaning-v2')
  local p=only(t.profiles)
  local s,c=p.structure,only(p.cover)
  local g,v=s.geometry,s.values
  local ai,ao=#D.array(s.authority.inputs),#D.array(s.authority.outputs)
  assert(ai+ao==0 or (allowGrant and ai+ao==1),'unsupported authority')
  equal(s.authority,{inputs=ai==1 and {1} or {},outputs=ao==1 and {1} or {},
    open={inputs={},outputs={},required_outputs={}}})
  equal(s.causal,ai==1 and {{}} or {}); equal(s.substitution,{})
  equal(g.strands,ai+ao==0 and {} or {{membrane=1,points={}}})
  assert(g.parameters==0)
  for _,m in ipairs(D.array(g.membranes)) do equal(m,{parent=0}) end
  local count=#D.array(g.points)
  assert(#D.array(c.context)==count and #D.array(c.form.public)==count)
  -- Form coordinates and geometrical Point numbers may be permuted.
  local position={}
  for i,pt in ipairs(g.points) do
    assert(g.membranes[pt.membrane] and c.form.public[i]==i)
    assert(not position[c.context[i]],'repeated context')
    position[c.context[i]]=i
  end
  for i=1,count do assert(position['P'..i],'missing point') end
  v=D.copy(v)
  equal(t.signature,{authority={inputs=ai,outputs=ao},
    values={inputs=#D.array(v.inputs),outputs=#D.array(v.outputs)}})
  for _,ports in ipairs{v.inputs,v.outputs} do
    for j,x in ipairs(ports) do
      assert(g.points[x]); ports[j]=position['P'..x]
    end
  end
  return v,D.array(c.form.atoms),c.form.points,ai,ao
end

-- Read the actual ordered holes: parameter selection, performance,
-- parameter selection, performance supplied with the earlier result.
local function caller(d,a)
  equal(d.result,{authority={inputs='all',outputs='all'},values={outputs=1}})
  assert(#D.array(d.parameters)==2 and #D.array(a.holes)==4)
  for _,p in ipairs(d.parameters) do
    equal(p,{result={authority={inputs='all',outputs='all'},values={outputs='all'}}})
  end
  local _,atoms,n=profile(a.template)
  assert(n==0 and #atoms==0)
  local seen,order={},{}
  for i=1,4,2 do
    local select,apply=a.holes[i],a.holes[i+1]
    local j=select.target.parameter
    assert(d.parameters[j] and not seen[j]); seen[j]=true
    equal(select,{links={},target={parameter=j}})
    local expected={links={},target={value={hole=i,port=1}},value_contract=apply.value_contract}
    if i>1 then expected.supply={hole=i-1} end
    equal(apply,expected)
    local v,tests,count=profile(apply.value_contract)
    equal(v,{inputs={},outputs={1}}); assert(count==1)
    equal(only(tests),{id='relay.integer-v4',data={kind='member'},support={1}})
    order[#order+1]=j
  end
  return {order=order,root=d.root}
end

local function equation(d)
  local a=only(d.alternatives)
  assert(not d.preference and (d.names or 0)==0,'unsupported root conditions')
  if d.result then return caller(d,a) end
  equal(d.parameters,{}); equal(a.holes,{}); equal(d.signature,a.template.signature)
  local v,atoms,n,ai,ao=profile(a.template,true)
  local values,adds={},{}
  local function assign(k,x)
    assert(not values[k] and math.type(k)=='integer' and k>=1 and k<=n,'conflicting equation')
    values[k]=x
  end
  for i,k in ipairs(v.inputs) do assign(k,{input=i}) end
  for _,atom in ipairs(atoms) do
    local kind,s=atom.data.kind,D.array(atom.support)
    if atom.id=='relay.theory.semantic-root.v2' then
      assert(kind=='denotes' and type(atom.data.root)=='string')
      assign(only(s),{root=atom.data.root})
    else
      assert(atom.id=='relay.integer-v4','unknown theory')
      if kind=='value' then
        local z=math.tointeger(tonumber(atom.data.value))
        assert(z and tostring(z)==atom.data.value and z>=-2147483648 and z<=2147483647)
        assign(only(s),{literal=z})
      elseif kind=='member' then assert(values[only(s)] and values[s[1]].input)
      elseif kind=='add' then
        assert(#s==3); adds[#adds+1]=s
      else error('unsupported Integer atom') end
    end
  end
  while #adds>0 do
    local old=#adds
    for i=old,1,-1 do
      local s=adds[i]
      local l,r=values[s[1]],values[s[2]]
      if l and r then
        assert(not l.root and not r.root)
        assign(s[3],{l,r}); table.remove(adds,i)
      end
    end
    assert(#adds<old,'open or cyclic arithmetic')
  end
  local outputs={}
  for i,x in ipairs(v.outputs) do outputs[i]=assert(values[x]) end
  return {take=ai,give=ao,arity=#v.inputs,outputs=outputs,root=d.root}
end

function B.read(wire)
  local root,body=wire:match('^([^\n]+)\n(.+)$')
  assert(root and Pack.bytes(Pack.decode(body))==body,'invalid package')
  local defs={}
  for _,d in ipairs(C.decode(body).definitions) do defs[d.root]=equation(d) end
  local f=assert(defs[root],'missing entry')
  if f.order then return f end
  local chosen=assert(f.outputs[1].root,'not a factory')
  local subject=assert(defs[chosen],'missing body')
  local capture={}
  for i=2,#f.outputs do
    local v=f.outputs[i]
    assert(v.input or v.literal,'unsupported capture')
    capture[i-1]=v
  end
  assert(subject.arity>=#capture and #capture<=2,'capture signature')
  assert(f.take==0 and subject.give==0 and f.give==subject.take,'authority mismatch')
  local expression=only(subject.outputs)
  local terms=0
  local function inspect(t)
    if t.input or t.literal then
      terms=terms+1
      assert(terms<=5,'too many terms')
    else
      assert(t[1] and t[2],'not an Int')
      inspect(t[1]); inspect(t[2])
    end
  end
  inspect(expression)
  return {authority=f.give,root=chosen,factory=root,arity=f.arity,capture=capture,
    remaining=subject.arity-#capture,expression=expression}
end

function B.load(path)
  local f=assert(io.open(path,'rb'))
  local wire=f:read('*a'); f:close()
  return B.read(wire)
end

function B.eval(t,values)
  if t.input then return assert(values[t.input]) end
  if t.literal then return t.literal end
  return B.eval(t[1],values)+B.eval(t[2],values)
end
return B
