-- The local interpretations end here. Only the common headings meet.
local number=require 'number'
local permission=require 'permission'
local R,Q,C=require 'worlds.relation',require 'worlds.equation',require 'worlds.cover'
local J=require "worlds.judgement"
local function form(mode,n,proof,graph,cert,grant)
  local late=mode:sub(1,1)=='~'
  if late then mode=mode:sub(2) end
  assert(mode=='once' or mode=='renew')
  local r=number(n,proof)
  local slots=permission(graph,cert)
  assert(grant:match('^[01][01][01][01]$'))
  local required={{route=r}}
  -- n goes to n+1 after each real response. Parity is closed under this update.
  if mode=='renew' then required[2]={route=1-r} end
  local needs=R.new({route='integer'},required)
  local heading={route='integer',slot='integer'}
  local policy,available={},{}
  for i=1,4 do
    local row={route=(i-1)//2,slot=(i-1)%2}
    if slots[i] then policy[#policy+1]=row end
    if grant:sub(i,i)=='1' then available[#available+1]=row end
  end
  local receiver=J.receiver({protocol=1,mode=mode},{
    arithmetic=needs,permission=R.new(heading,policy),grant=R.new(heading,available)})
  local subject=J.form(receiver,Q.cut({Q.var('arithmetic'),Q.var('permission'),
    Q.var('grant')},{'route','slot'}))
  local joint=assert(J.continue(assert(J.establish(subject)),receiver))
  if next(Q.solve(C.gap(needs,joint)).rows) then return '-' end
  -- When selection is deferred, keep all feasible decisions. Otherwise
  -- retain one witness now. The receiver sees only the resulting rights.
  local selected={}
  for _,row in pairs(joint.rows) do
    local old=selected[row.route]
    selected[row.route]=old and (late and '*' or math.min(row.slot,old)) or row.slot
  end
  local word=r==0 and 'L' or 'R'
  for _,k in ipairs(required) do word=word..selected[k.route] end
  return word
end
return function(line)
  local words={}
  for s in line:gmatch('%S+') do words[#words+1]=s end
  if #words~=6 then return 'invalid' end
  local ok,result=pcall(form,table.unpack(words))
  if not ok then return 'invalid' end
  return result
end
