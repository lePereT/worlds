local B,X,make=require 'bridge.package',require 'bridge.x86',require 'bridge.session'
local W,D,C=require 'worlds',require 'worlds.data',require 'relay.canonical'
local dir,runner=assert(arg[1]),assert(arg[2])
local function receive(name)
  local file=assert(io.open(dir..'/'..name..'.w','rb'))
  local bytes=file:read('a'); file:close()
  local b=C.decode(bytes)
  assert(C.encode(b)==bytes)
  return b
end
local catalogue,partner=receive('machine'),receive('receiver')
local function Session(run,memo) return make(run,memo,catalogue,partner) end
local function read(name) return B.load(dir..'/'..name..'.pkg') end
local caller,left,literal=read('and_then'),read('make_input'),read('make_forty_two')
local bias,two,revised,affine=read('make_biased_add'),read('make_offsets'),read('make_revised'),read('affine')
assert(affine.authority==1 and bias.authority==0)
assert(not package.loaded['relay.front'] and not package.loaded['relay.meaning'])
local function expect(reason,v,e) assert(v==nil and e==reason,tostring(e)..' expected '..reason) end
local memo,stats=require('worlds.data').memo()
local count=0
local function run(hex,x,env)
  assert(runner:match('^[%w%./_-]+$') and hex:match('^%x+$'))
  local cmd=string.format('%s %s %d %d %d',runner,hex,x,env[1] or 0,env[2] or 0)
  local p=assert(io.popen(cmd))
  local wire=p:read('*a')
  assert(p:close(),'no machine return')
  local bytes,value,kept=wire:match('^(%x+) (%-?%d+) ([01])\n$')
  count=count+1
  return {returned=bytes~=nil,value=tonumber(value),preserved=kept=='1',code=bytes}
end
local function proof(f,saved) return assert(X.check(f,X.emit(f,saved),memo)) end
local cheap,spill=proof(two,false),proof(two,true)
local direct=cheap.hex
local noReturn=spill.hex:sub(1,-5)
local wrongPC=noReturn..'c3'
local clobber=noReturn..'4883c408c3'
assert(X.execute(clobber,2).target=='continuation')
expect('incomplete',X.check(two,noReturn))
expect('return target',X.check(two,wrongPC))
expect('RBX',X.check(two,clobber))
expect('value',X.check(two,'4889f8480306480306c3'))
expect('load',X.check(bias,direct))
expect('unknown instruction',X.check(two,'90c3'))
expect('trailing bytes',X.check(two,direct..'c3'))
for _,c in ipairs{1,2} do
  local best=X.choose(two,{{hex=clobber,cost=0},{hex=direct,cost=c},
    {hex=spill.hex,cost=3-c}},memo)
  assert(best.hex==(c==1 and direct or spill.hex))
end
print('PASS completed-return counterexamples and checked choice')
-- Stand behind every admitted encoding of the same two-capture body.
-- A newly admitted encoding has to supply its own checked return.
do
  local R,Q=W.relation,W.equation
  local function codes(...)
    local rows={}
    for i,h in ipairs{...} do rows[i]={hex=h} end
    return R.new({hex='string'},rows)
  end
  local yes=R.new({},{{}})
  local context={body=two,contract='sysv64-add-v1'}
  local t=W.track({admitted=codes(direct),proved=codes(cheap.hex)},{
    {'safe',W.cover.all(yes,Q.var('admitted'),Q.var('proved'),{}, {'hex'})}
  })
  local safe=assert(t.retain('safe',context,yes))
  t.revise{admitted=codes(direct,spill.hex)}
  assert(not safe(context))
  t.revise{proved=codes(cheap.hex,spill.hex)}
  assert(safe(context))
  t.revise{admitted=codes(direct,spill.hex,clobber)}
  assert(not safe(context))
  t.revise{admitted=codes(direct)}
  assert(safe(context) and not safe({body=revised,contract=context.contract}))
end
print('PASS open return coverage under a new choice, damaged preservation and removal')
local function client(s,a,b,proof,via,width,role)
  return s.apply(caller,{a,b},{width=width or 2,role=role or 's'},proof,via)
end
local function check(s,a,b,p,n,w)
  local r=assert(client(s,a,b,p,nil,w))
  assert(r.value==n and r.code==p.hex)
  expect('spent',client(s,a,b,p,nil,w))
  return r
end
for _,reason in ipairs{'missing partner','missing publication'} do
  local h=make(run,memo,reason=='missing publication' and {} or catalogue,
    reason=='missing publication' and partner or nil)
  local x,y=h.form(left,{42}),h.form(two,{3,7})
  expect(reason,client(h,x,y,cheap))
end
assert(count==0)
print('PASS two independent native publications required')
for _,f in ipairs{bias,affine} do
  local s=Session(run,memo)
  local h=s.form(f,{})
  check(s,s.form(literal,{}),h,proof(f,true),45,1)
end
-- Two selected Forms share a Root. Revoke just the real Relay grant
-- while retaining the token and the capture value. Reverse their roles.
for i=1,2 do
  local s=Session(run,memo)
  local a=s.form(literal,{})
  local h={s.form(affine,{}),s.form(affine,{})}
  local p=proof(affine,false)
  expect('binding',client(s,a,h[i],p,h[3-i],1))
  assert(s.withdraw(h[i],'grant'))
  expect('spent',client(s,a,h[i],p,nil,1))
  check(s,a,h[3-i],p,45,1)
end
print('PASS original Relay lexical capture and affine authority in both directions')
local dyn=read('affine_input')
assert(dyn.root==affine.root and dyn.authority==1)
local function coupled(cache,price,withdraw)
  local h=Session(run,cache)
  local a=h.form(left,{42})
  local values={3,30}
  local originals={h.form(dyn,{values[1]}),h.form(dyn,{values[2]})}
  local x,y=h.forward(originals[withdraw]),h.forward(originals[3-withdraw])
  local p=assert(X.choose(dyn,{{hex=X.emit(dyn,false),cost=price},
      {hex=X.emit(dyn,true),cost=3-price}},cache))
  assert(p.hex==X.emit(dyn,price==2))
  expect('binding',client(h,a,x,p,y,1))
  assert(h.withdraw(originals[withdraw],'grant'))
  expect('spent',client(h,a,x,p,nil,1))
  expect('binding',client(h,a,y,p,nil,2))
  local answer=check(h,a,y,p,42+values[3-withdraw],1)
  expect('spent',client(h,h.form(left,{42}),originals[3-withdraw],p,nil,1))
  return answer
end
for i=1,2 do for price=1,2 do
  assert(D.key(coupled(memo,price,i))==D.key(coupled(nil,price,i)))
end end
print('PASS one Root, two values and grants, another cut, revocation and both installed choices')
local s=Session(run,memo)
local env={3,7}
local a=s.form(left,{42})
local b=s.form(two,env)
env[1]=999 -- no reference to caller-owned mutable storage
local other=s.form(two,{10,20})
local initial=count
expect('missing receiver',s.apply(caller,{a,b},nil,cheap))
expect('binding',client(s,a,b,cheap,other))
expect('binding',client(s,a,b,cheap,nil,1))
expect('scope',client(s,a,b,cheap,nil,2,'r'))
expect('RBX',client(s,a,b,{root=two.root,hex=clobber}))
assert(count==initial)
local result=check(s,a,b,cheap,52)
local alt=check(s,s.form(left,{42}),other,spill,72)
assert(result.root==alt.root and result.owner~=alt.owner)
local a2=s.form(left,{17})
local c,d=s.form(two,{3,7}),s.form(two,{3,7})
assert(s.withdraw(c,2))
expect('spent',client(s,a2,c,spill))
check(s,a2,d,spill,27)
print('PASS selected runtime environments, non-commit, scope and replay')
-- Bad physical observations must leave the selected bindings available.
for _,bad in ipairs{{returned=false},{returned=true,code=direct,value=52,preserved=false},
    {returned=true,code=direct,value=53,preserved=true},
    {returned=true,code=spill.hex,value=52,preserved=true}} do
  local first=true
  local h=Session(function(...) if first then first=false; return bad end return run(...) end,memo)
  local x,k=h.form(left,{42}),h.form(two,{3,7})
  expect(bad.returned and 'bad receipt' or 'no return',client(h,x,k,cheap))
  check(h,x,k,cheap,52)
end
local lo,hi=-2147483648,2147483647
for _,v in ipairs{{lo,lo,lo},{hi,hi,hi},{lo,hi,1},{hi,lo,-1},{0,0,0},{-7,17,-3},{42,3,7}} do
  for _,body in ipairs{two,revised} do
    local expected=v[1]+v[2]+v[3]+(body==revised and v[2] or 0)
    for _,saved in ipairs{false,true} do
      local h=Session(run,memo)
      local x,y=h.form(left,{v[1]}),h.form(body,{v[2],v[3]})
      if body==revised then expect('stale proof',client(h,x,y,cheap)) end
      local p=proof(body,saved)
      assert(D.key(p)==D.key(assert(X.check(body,p.hex))))
      check(h,x,y,p,expected)
    end
  end
end
assert(not pcall(s.form,left,{hi+1}))
assert(not pcall(s.form,left,{lo-1}))
expect('value',X.check(revised,cheap.hex,memo))
local function roleTrial(cache,role)
  local h=Session(run,cache)
  local x,k=h.form(left,{42}),h.form(revised,{3,7},role)
  local p=proof(revised,false)
  if role=='r' then expect('scope',client(h,x,k,p)) end
  return assert(client(h,x,k,p,nil,2,role))
end
for _,role in ipairs{'s','r','s'} do
  local r=roleTrial(memo,role)
  assert(r.value==55 and D.key(r)==D.key(roleTrial(nil,role)))
end
print('PASS private arithmetic revision, changed scope, stale proofs and machine boundaries')
local file=assert(io.open(dir..'/make_offsets.pkg','rb'))
local root,wire=file:read('l'),file:read('a'); file:close()
local pack=C.decode(wire)
for i,d in ipairs(pack.definitions) do if d.root==two.root then table.remove(pack.definitions,i); break end end
local ok,why=pcall(B.read,root..'\n'..C.encode(pack))
assert(not ok and tostring(why):find('missing body',1,true),why)
assert(not pcall(B.read,root..'\n'..wire:gsub('s3:add','s3:sub',1)))
assert(stats.hits>0)
print('PASS missing body, modified package and independent receiver')
local service=require 'bridge.service'
local lane,four=receive('lane'),receive('four')
local finite,renew,changed=receive('finite'),receive('renew'),receive('changed')
local Process=require 'clients.process'
for _,trial in ipairs{{finite,changed},{changed,finite},{finite,renew}} do
  local old,new=table.unpack(trial)
  local p=Process.receive(new.rules,'integer')
  local updated,_,report=Process.prove(p,new.law,nil,old.proof)
  assert(updated and report and D.key(updated)==D.key(new.proof))
  assert(Process.check(p,new.law,updated))
end
local receipts=require('bridge.contracts').receipts
local first={slot=1,code=direct,value=45,preserved=true}
local second=D.copy(first); second.slot=2
local both={first,second}
assert(receipts(both,{second,first}))
expect('bad receipt',receipts(both,{second,second}))
expect('bad receipt',receipts(both,{first,second,second}))
for k,v in pairs{code=spill.hex,value=44,preserved=false,slot=3} do
  local wrong=D.copy(second); wrong[k]=v
  expect('bad receipt',receipts(both,{first,wrong}))
  expect('bad receipt',receipts(both,{first,second,wrong}))
end
print('PASS three repaired publications, duplicate, missing and altered receipts')
local function instance(w,cache,exec)
  return assert(service(exec or run,cache,dyn,w,catalogue,partner,lane,cache and {[4]=four} or nil))
end
local start=count
local splitBinding=D.copy(four)
splitBinding.bound=2
local function replaceFact(rel,row,new)
  assert(rel.rows[D.key(row)])
  rel.rows[D.key(row)]=nil
  if new then rel.rows[D.key(new)]=new end
end
replaceFact(splitBinding.facts.need,{v='@1',m='@1'},{v='@1',m='@2'})
expect('evidence',service(run,memo,dyn,finite,catalogue,partner,lane,{[4]=splitBinding}))
expect('evidence',service(run,memo,dyn,finite,catalogue,partner,lane,{[3]=four}))
local tamper=D.copy(catalogue)
local hx=X.emit(dyn,false)
local bad=tamper[dyn.root][hx].child
replaceFact(bad.facts.offer,{u=':start',v='@1',m=''})
expect('evidence',service(run,memo,dyn,finite,tamper,partner,lane))
local corrupt=D.copy(lane); corrupt.rows.p=nil
expect('evidence',service(run,memo,dyn,finite,catalogue,partner,corrupt))
local bogus=D.copy(partner); replaceFact(bogus.facts.arc,{u='@1',v=':loop'})
expect('evidence',service(run,memo,dyn,finite,catalogue,bogus,lane))
expect('missing partner',service(run,memo,dyn,finite,catalogue,nil,lane))
local forged=D.copy(finite); forged.proof.invariant.B=nil
expect('successor',service(run,memo,dyn,forged,catalogue,partner,lane))
forged=D.copy(finite); forged.rules=changed.rules
expect('coverage',service(run,memo,dyn,forged,catalogue,partner,lane))
forged=D.copy(finite); forged.proof.body=renew.rules
expect('evidence',service(run,memo,dyn,forged,catalogue,partner,lane))
assert(count==start)
print('PASS independent checker rejected altered paths, marks, feedback, rule scope and missing premises')
local function exercise(w,cache,m)
  local h=instance(w,cache)
  local caps,request={},{}
  for i=1,m do caps[i]=i*3; request[i]=42-i end
  local current=h.form(caps,'2')
  local other=h.form(caps,'2')
  local initial=h.forward(h.forward(current))
  assert(h.shape(initial).width==m)
  assert(h.available(initial,'immediate'))
  assert(h.available(initial,'sustained')==(w.law=='productive'))
  expect('binding',h.apply(initial,request,false,other))
  expect('context',h.apply(initial,{},false))
  local outside=D.copy(request); outside[m]=2147483648
  expect('domain',h.apply(initial,outside,false))
  local before=count
  if m>1 then expect('introduction',h.apply(initial,request,false,nil,true)) end
  assert(count==before)
  assert(h.withdraw(other,1))
  expect('spent',h.apply(other,request,false))
  caps[1]=999
  local trace={}
  for j=1,3 do
    local alias=h.forward(current)
    local result,problem=h.apply(alias,request,j%2==0)
    if j==3 and w.law=='rank' then
      assert(not result and problem=='refuted')
      assert(h.available(alias,'immediate')==false)
      assert(h.available(alias,'sustained')==false)
      trace[j]=problem
    else
      assert(result and result.label=='answer',problem)
      assert(result.code==X.emit(dyn,j%2==0))
      assert(result.successor~=alias and h.shape(result.successor).width==m)
      for i=1,m do assert(result.tuple[i]==42+2*i) end
      trace[j]={result.code,result.tuple}
      expect('spent',h.apply(current,request,false))
      expect('spent',h.available(initial,'sustained'))
      current=result.successor
    end
  end
  return trace
end
for _,m in ipairs{1,2,4,16} do
  for _,w in ipairs{finite,renew,changed} do
    assert(D.key(exercise(w,memo,m))==D.key(exercise(w,nil,m)))
  end
end
local many=instance(finite,memo)
local long=many.form({10},'10000000000000000000000000000000000000000')
assert(not many.available(long,'sustained') and many.available(long,'immediate'))
local alias=many.forward(long)
assert(many.withdraw(alias,'permit'))
expect('spent',many.apply(long,{1},false))
local calls=0
local retry=instance(renew,memo,function(...)
  calls=calls+1
  if calls==4 then return {returned=false} end
  return run(...)
end)
local handle=retry.form({3,7,10,20},'0')
local q={1,2,3,4}
expect('no return',retry.apply(handle,q,false))
assert(retry.available(handle,'immediate'))
local success=assert(retry.apply(handle,q,true))
assert(D.key(success.tuple)==D.key({4,9,13,24}))
assert(retry.available(success.successor,'sustained'))
assert(retry.withdraw(success.successor,2))
expect('spent',retry.available(success.successor,'immediate'))
print('PASS recursive native family, new grants, private rank, revision, split ring, failed fourth return and retry')
print('Combined native returns',count-start)
print('Native returns checked',count)
