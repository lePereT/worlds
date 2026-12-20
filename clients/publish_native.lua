-- Producer only. The intermediate control and saved-register Strands,
-- instruction Faces and private support may be discarded after publication.
package.path='../src/?.lua;../?.lua;'..package.path
local scalar=require 'tests.scalar'
local W,D,C=require 'worlds',require 'worlds.data',require 'relay.canonical'
local B,X=require 'bridge.package',require 'bridge.x86'
local G=W.geometry
local function publish(trace)
  local r={home=G.M(),start=G.S('home'),loop=G.S('home'),done=G.S('home'),owner=G.P('home')}
  local active,pc,saved={},'start'
  for i,op in ipairs(trace) do
    local ins={pc}
    if i==1 then ins[2]='loop' end
    pc=i==#trace and 'done' or 'pc'..i
    r[pc]=G.S('home')
    -- An extra private participation obligation makes feedback observable.
    local effect='effect'..i
    r[effect]=G.S('home',{{'s','owner'}})
    local outs={pc,effect}
    if op=='53' then
      saved='saved'; r[saved]=G.S('home'); outs[3]=saved
    elseif op=='5b' then ins[2]=assert(saved); saved=nil end
    r['op'..i]=G.F('home',ins,outs); active['op'..i]=true
  end
  assert(not saved)
  local b=assert(W.publish(W.form{{rows=r,active=active}},{'start','loop','done'}))
  assert(not b.rows.owner and not b.rows.saved)
  local before={old={start=2,loop=2},known={home=true}}
  local _,flat=scalar(r,before,active)
  local _,sealed=G.react(b.rows,before,{},nil,{children={b}})
  assert(flat=='introduction' and sealed=='introduction')
  local again=assert(W.publish(W.form{b},b.ports))
  assert(D.key(b)==D.key(again))
  return again
end
local catalogue={}
for _,name in ipairs{'make_biased_add','make_offsets','make_revised','affine'} do
  local f=B.load(arg[1]..'/'..name..'.pkg')
  local choices,baseline={},nil
  for _,saved in ipairs{false,true} do
    local p=assert(X.check(f,X.emit(f,saved)))
    local b=publish(p.trace)
    assert(not baseline or D.key(b)==baseline)
    baseline=D.key(b)
    choices[p.hex]={width=#f.capture,child=b}
  end
  catalogue[f.root]=choices
end
local out=assert(io.open(arg[1]..'/machine.w','wb'))
out:write(C.encode(catalogue)); out:close()
print('PASS native publication, equivalent open geometry and no-feedback controls')
