-- A declaration is revised without changing the receiver's interpretation.
local W=require 'worlds'
local R,Q=W.relation,W.equation
local function slots(...)
  local rows={}
  for _,x in ipairs{...} do rows[#rows+1]={time=x} end
  return R.new({time='integer'},rows)
end
local function open(...)
  return {domain=slots(0,1),evidence={offer={yes=slots(...)}}}
end
local receiver,revise=W.receiver({law='clock',version=1},{
  left=slots(0),right=open(1)
})
local subject=W.form(receiver,Q.cut({Q.var('left'),Q.var('right')},{}))
local yes=R.new({},{{}})
local function meet() return W.establish(subject,'include',yes) end
local _,why=meet()
assert(why=='unresolved')
revise{right=slots(1)}
_,why=meet()
assert(why=='refuted')
revise{right=open(0)}
local proof=assert(meet())
assert(W.continue(proof,receiver))
revise{right=slots(1)}
_,why=W.continue(proof,receiver)
assert(why=='stale')
print('Shared time was unresolved, refuted, established, then withdrawn.')
