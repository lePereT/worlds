local Q,R=require('worlds').equation,require('worlds').relation
local D=require 'worlds.data'
return function(context,claim)
  local answer=Q.solve(context.term,context.inputs)
  for i,pair in ipairs{{answer,claim},{claim,answer}} do
    local row=R.missing(pair[1],pair[2])
    if row then return nil,i==1 and 'loss' or 'gain',D.copy(row) end
  end
  return require('clients.check').establish(context,claim,function() return answer end)
end
