-- Can the factory choose one body before it sees the caller's layout?
-- Small abstract return machine, with one real captured value per layout.
local W=require 'worlds'
local R,Q,C=W.relation,W.equation,W.cover
local names={'left','right','dispatch','clobber','redirect','stall'}
local function execute(body,layout,input,environment)
  if body=='stall' then return nil end
  local slot=body=='left' and 1 or body=='right' and 2 or layout
  return {value=input+environment[slot],saved=body=='clobber' and 0 or 11,
    target=body=='redirect' and 'other' or 'caller'}
end
local trials,valid={},{}
for layout=1,2 do
  local env=layout==1 and {7,-3} or {-3,7}
  for input=-1,1 do
    trials[#trials+1]={layout=layout,arg=input}
    for _,body in ipairs(names) do
      local r=execute(body,layout,input,env)
      if r and r.value==input+7 and r.saved==11 and r.target=='caller' then
        valid[#valid+1]={layout=layout,arg=input,body=body}
      end
    end
  end
end
local cases=R.new({layout='integer',arg='integer'},trials)
local evidence=R.new({layout='integer',arg='integer',body='string'},valid)
local function catalogue(mask)
  local rows={}
  for i,body in ipairs(names) do
    if mask&(1<<(i-1))~=0 then rows[#rows+1]={body=body} end
  end
  return R.new({body='string'},rows)
end
local context,revise=W.receiver('return machine',{admitted=catalogue(0),correct=evidence})
local body=Q.var('admitted')
local offer=Q.cut({body,Q.var('correct')},{'body','layout','arg'})
local need=Q.cut({body,cases},{'body','layout','arg'})
local fixed=W.form{C.all(body,need,offer,{'body'},{'body','layout','arg'})}
local early=fixed:at(context)
local late=W.form{C.all(R.new({},{{}}),cases,offer)}:at(context)
local function possible(s)
  return next(W.continue(s.ref,assert(W.establish(s))).rows)~=nil
end
local gap=0
for mask=0,63 do
  revise{admitted=catalogue(mask)}
  local fixed,flexible=possible(early),possible(late)
  -- Only dispatch works on both layouts. The two fixed bodies together
  -- work if selection may be deferred. The remaining bodies always fail.
  assert(fixed==(mask&4~=0),mask)
  assert(flexible==(mask&4~=0 or mask&3==3),mask)
  if flexible and not fixed then gap=gap+1 end
end
assert(gap==8)
local req=fixed:at(context,{kind='include',target=catalogue(4)})
local selected=assert(W.establish(req))
revise{admitted=catalogue(3)}
local ok,why=W.continue(req.ref,selected)
assert(not ok and why=='stale' and possible(late) and not possible(early))
print('Return passed',64,'catalogues',gap,'require deferred selection')
