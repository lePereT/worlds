-- One occupancy bit, two lanes. The contract promises that exactly one
-- lane is free. The resolver will eventually disclose which one.
local W=require 'worlds'
local Q,R=W.equation,W.relation
local yes,no=R.new({},{{}}),R.new({},{})
local right=Q.var('busy')
local either=Q.union(right,Q.minus(yes,right))
local context,revise=W.receiver('pending occupancy',{busy={domain=yes}})
local available=W.form(context,either)
local proof,reason=W.establish(available,'include',yes)
if not proof then
  assert(reason=='unresolved')
  print('BOUND  Opposite signs of one unknown do not establish occupancy coverage')
end
-- Represent the two total completions explicitly and retain their common
-- coordinate until the resolver has been observed.
local states=R.new({busy='boolean'},{{busy=true},{busy=false}})
local lanes=R.new({lane='string'},{{lane='left'},{lane='right'}})
local policy=R.new({busy='boolean',lane='string'},{
  {busy=true,lane='right'},{busy=false,lane='left'}})
local late=Q.solve(W.cover.all(yes,states,policy))
local early=Q.solve(W.cover.all(lanes,R.cut({states,lanes},{'busy','lane'}),policy))
assert(next(late.rows) and not next(early.rows))
-- Both resolutions must validate coverage. Withdrawing a premise during a
-- change must invalidate that particular proof, even if coverage survives.
local old
for _,occupancy in ipairs{yes,no} do
  revise{busy=occupancy}
  if old then
    local valid,why=W.continue(old,context)
    assert(not valid and why=='stale')
  end
  old=assert(W.establish(available,'include',yes))
  assert(W.continue(old,context))
end
print('Choice passed. Both completions covered, no uniform lane')
