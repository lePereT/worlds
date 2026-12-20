local T,W,D=require 'tests.check',require 'worlds',require 'worlds.data'
local E,N,G=require 'clients.check',require('worlds.geometry').surface,W.geometry
local at={definition='x',observer='result',assumptions={absent=true}}
local claim={value=1}
local use=assert(E.establish(at,claim,function() return {value=1} end))
claim.value=7
local view=use(at); view.value=5
T.eq(use(at),{value=1})
for _,field in ipairs{'definition','observer','assumptions'} do
  local changed=D.copy(at)
  changed[field]=nil
  local value,reason=use(changed)
  T.eq(value,nil); T.eq(reason,'context')
end
local falseTest=assert(E.establish(at,false,function() return false end))
T.eq(falseTest(at),false)
local missing,reason=E.establish(at,false,function() return nil,'incomplete' end)
T.eq(missing,nil); T.eq(reason,'incomplete')
T.group('Evidence, mutation, absent assumptions and incomplete derivation')

local H=require('worlds').host()
local function issue(t,inputs)
  return t.issue('body',{width=3},{private=42},{'s','bare'},inputs)
end
local original=assert(H.step(issue))
local alias=H.forward(original)
local sibling=assert(H.step(issue))
local h=H.select(original)
T.eq(H.select(alias),h)
T.ok(h.owner~=H.select(sibling).owner)
T.ok(not H.select(alias,{width=2}))
T.ok(not H.select(original,nil,sibling))
T.rejects(function() return require('worlds').host().select(original) end)
h.value.private=9
T.eq(H.select(original).value.private,42)
local abandoned,late
local no,why=H.step(function(t)
  abandoned=issue(t,h.rights)
  late=t
  return abandoned,function()
    local other,err=H.step(issue)
    T.eq(other,nil); T.eq(err,'busy')
    T.rejects(t.wire)
    return false,'no receipt'
  end
end)
T.eq(no,nil); T.eq(why,'no receipt')
T.rejects(late.wire)
T.rejects(function() return H.select(abandoned) end)
T.ok(H.select(original))
local child=assert(H.step(function(t) return issue(t,h.rights) end))
T.ok(not H.select(alias)); T.ok(not H.select(original))
T.ok(H.select(child).owner~=h.owner)
T.ok(H.withdraw(child,3)); T.ok(not H.select(child))
T.ok(H.select(sibling))
T.group('Forwarding, staged issue, re-entry, failed observation and revocation')

local rows={r=G.M(),x=G.S('r'),y=G.S('r'),f=G.F('r',{'x'},{'y'})}
local leaf=assert(N.publish(rows,{f=true},{'x','y'}))
local plan={{surface=leaf,at={r='r',x='x',y='z'}},{surface=leaf,at={r='r',x='z',y='y'}}}
local context={version=4,plan=plan,expose={'x','y'}}
local checked=assert(require('clients.check').surface(context,leaf,6))
T.eq(checked(context),leaf)
local _,code=require('clients.check').surface(context,leaf,1)
T.eq(code,'incomplete')
context.plan[2].at.x='w'
T.ok(not checked(context))
T.ok(not require('clients.check').surface(context,leaf,6))
context.plan[2].at.x='z'; context.expose[3]='z'
T.ok(not checked(context))
T.ok(not require('clients.check').surface(context,leaf,5))
T.group('Open composition, dependencies, observation and budget')
