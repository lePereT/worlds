local D=require 'worlds.data'
local R=require 'worlds.relation'
local G=require 'worlds.geometry'
local J=require 'worlds.judgement'
local W={
  host=require "worlds.host",receiver=J.receiver,establish=J.establish,continue=J.continue,
  geometry=G,relation=R,memo=D.memo,
  cover=require 'worlds.cover',track=require 'worlds.track',
  equation=require 'worlds.equation',residual=require 'worlds.residual',
  native=require 'worlds.native',logic=require 'worlds.logic'
}

-- The native law is one more joint factor. Guard and activity expressions
-- are Boolean constants or coordinates of the supplied finite factors.
function W.form(w,observe,options)
  if J.owns(w) then
    assert(options==nil,'unexpected subject options')
    return J.form(w,observe)
  end
  options=options or {}
  assert(not options.flat,'expanded comparison moved to tests.scalar')
  local rows=w.rows
  for key in pairs(w) do
    assert(({rows=true,before=true,factors=true,guard=true,active=true,read=true,children=true})[key],
      'unknown world field')
  end
  local expose,required,inputs,types={},{},{},{}
  local factors={}
  for i,t in ipairs(D.array(w.factors or {})) do
    local f=W.equation.solve(t)
    factors[i]=f
    for k,t in pairs(f.types) do inputs[k]=t end
  end
  local function retain(k)
    if inputs[k] then required[k]=true end
  end
  for _,k in ipairs(observe) do retain(k) end
  local function driver(v)
    if type(v)~='boolean' then
      assert(inputs[v]=='boolean','undeclared driver')
      retain(v)
    end
  end
  local function drivers(map,face)
    for x,v in pairs(map or {}) do
      assert(rows[x] and (not face or rows[x].kind=='F'),'invalid driver')
      driver(v)
    end
  end
  drivers(w.guard); drivers(w.active,true)
  assert(not options.children,'put children in the world')
  for _,entry in ipairs(D.array(w.children or {})) do
    for k in pairs(entry) do assert(k=='surface' or k=='guard','unknown child field') end
    if entry.guard~=nil then driver(entry.guard) end
    assert(entry.surface.version==4,'native version')
    for k,r in pairs(entry.surface.rows) do
      assert(rows[k] and D.key(rows[k])==D.key(r),'port mismatch')
    end
  end
  for name,p in pairs(w.read or {}) do
    assert(#D.array(p)==2,'invalid observation')
    local field,x=p[1],p[2]
    local t=assert(rows[x],'unknown reading').kind
    assert(field=='declared' or field=='part' or (field=='old' and t=='S') or
      ((field=='known' or field=='introduced') and (t=='M' or t=='P')),'invalid reading')
    types[name]=field=='old' and 'integer' or 'boolean'
    expose[#expose+1]=x
    retain(name)
  end
  local interface=G.interface(rows,expose)
  local keys={}
  for k in pairs(required) do
    keys[#keys+1]=k
    assert(not types[k] or types[k]==inputs[k],'incompatible reading')
    types[k]=inputs[k]
  end
  local choices=R.cut(factors,keys,options.memo)
  if not next(choices.rows) then G.validate(rows,w.before) end
  local answers={}
  for _,row in pairs(choices.rows) do
    local function enabled(v)
      if type(v)=='boolean' then return v end
      return row[v]
    end
    local decl,act={},{}
    for x in pairs(rows) do
      if not w.guard or w.guard[x]==nil or enabled(w.guard[x]) then decl[x]=true end
      if w.active and enabled(w.active[x]) then act[x]=true end
    end
    local children={}
    for _,entry in ipairs(w.children or {}) do
      if entry.guard==nil or enabled(entry.guard) then children[#children+1]=entry.surface end
    end
    local function build()
      local result=G.react(rows,w.before,act,decl,{children=children,reference=options.reference})
      return result or false
    end
    local result
    if options.memo then
      result=options.memo({'reaction',rows,w.before,act,decl,children,not not options.reference},build)
    else result=build() end
    if result then
      local a,ok=D.copy(row),true
      for name,p in pairs(w.read or {}) do
        local v=result[p[1]][p[2]]
        if v==nil then v=p[1]=='old' and 0 or false end
        if a[name]~=nil and a[name]~=v then ok=false end
        a[name]=v
      end
      if ok then answers[#answers+1]=a end
    end
  end
  return R.cut({R.new(types,answers)},observe,options.memo),interface
end
W.version="0.7.0"
W.profiles={native=4}
return W
