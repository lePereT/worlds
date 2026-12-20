-- Independent source-side control. Uses the external producer’s pinned Worlds.
local base,path=arg[1],arg[2]
local v=base..'/vendor/worlds-0.6.6/src/'
package.path=base..'/?.lua;'..base..'/?/init.lua;'..v..'?.lua;'..v..'?/init.lua;'..package.path
assert(require('worlds').development_builder)
local P,M,F=require 'relay.package',require 'relay.meaning',require 'relay.form_value'
local Prelude,I=require 'relay.prelude',require 'relay.domains.integer'
local function read(name)
  local f=assert(io.open(path..'/'..name..'.pkg','rb'))
  local root=f:read('l'); local p=P.decode(f:read('a')); f:close()
  return p,root
end
local function scalar(m)
  local c=M.exact_clauses(m)[1]
  return assert(I.known(c.knowledge,c.boundary.values.outputs[1]))
end
local c,cr=read('and_then')
local left,lr=read('make_forty_two')
for _,name in ipairs{'make_biased_add','affine'} do
  local rhs,rr=read(name)
  local status,link=P.link{c,left,rhs}
  assert(status=='Hit')
  local k,value,why=P.eliminate_result(link,cr,{{root=lr},{root=rr}},Prelude.Int.contract)
  assert(k=='Hit',why)
  assert(scalar(value)=='45')
  print('Relay eliminate_result',name,scalar(value))
end
local function form(name,args)
  local p,root=read(name)
  local kind,m=P.thaw_root(p,root,{})
  assert(kind=='Hit')
  local parts,links={m},{}
  for i,x in ipairs(args) do
    parts[i+1]=Prelude.literal(Prelude.Int,tostring(x))
    links[i]={kind='values',from={part=i+1,port=1},to={part=1,port=i}}
  end
  local k,value,why=M.cut(parts,links)
  assert(k=='Hit',why)
  local packages={}
  for _,d in ipairs(require('relay.canonical').decode(P.bytes(p)).definitions) do
    packages[d.root]=p
  end
  return value,packages
end
for _,x in ipairs{3,30} do
  local rhs,packages=form('affine_input',{x})
  local ok,value,err=F.apply(rhs,Prelude.literal(Prelude.Int,'42'),packages)
  assert(ok=='Hit',err)
  assert(tonumber(scalar(value))==42+x)
  print('Relay FormValue.apply','affine_input',scalar(value))
end
local function evaluate(x,a,b,body)
  local k,arg,why=F.perform(form('make_input',{x}))
  assert(k=='Hit',why)
  local rhs,packages=form(body,{a,b})
  local ok,value,err=F.apply(rhs,arg,packages)
  assert(ok=='Hit',err)
  return scalar(value)
end
for _,body in ipairs{'make_offsets','make_revised'} do
  for _,v in ipairs{{42,3,7},{-7,17,-3},{2147483647,2147483647,2147483647},
      {-2147483648,-2147483648,-2147483648}} do
    local n=evaluate(v[1],v[2],v[3],body)
    assert(tonumber(n)==v[1]+v[2]+v[3]+(body=='make_revised' and v[2] or 0))
    print('Relay FormValue.apply',body,n)
  end
end
