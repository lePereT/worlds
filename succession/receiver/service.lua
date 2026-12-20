-- Test host. NEW models a fresh authenticated issuance, available only
-- to the harness. The two owners have separate exact local namespaces.
local E=require 'extent'
local current,first,pending
local attempt=0
local function install(k,word)
  if word=='-' then return end
  local w=E.install(k,word)
  current[k]=w
  first[k]=w.ports.token -- an old alias carries no access to an old extent
end

local function act(op,k,via,offers,complete)
  if op=='NEW' then
    assert(not pending)
    current,first={},{}
    install('A',k); install('B',via)
    return 'installed'
  end
  if pending then
    local p=pending; pending=nil
    if op~='RET' or k~=p.owner or via~=p.cmd or offers~='ok' or complete~=tostring(attempt) then return 'failed' end
    current[k]=p.after
    return 'commit'
  end
  local w=current[k]
  if not w then return 'absent' end
  if op=='SIZE' then return tostring(w.size) end
  if op=='DROP' then
    assert(via=='permit' or via=='L' or via=='R')
    local nextWorld=E.remove(w,via)
    if not nextWorld then return 'absent' end
    current[k]=nextWorld
    return 'withdrawn'
  end
  assert(op=='CALL' or op=='OLD')
  if current[via]~=w then return 'binding' end
  if op=='OLD' and first[k]~=w.ports.token then return 'stale' end
  local route=E.role(w,'token')
  if not route or not w.ports[route] or (w.renew and not w.ports.permit) then
    return 'spent'
  end
  local eligible=E.role(w,route)
  local cmd
  for slot=0,1 do
    local candidate=route..slot
    if (eligible==candidate or eligible==route..'*') and offers:find(candidate,1,true) then
      cmd=candidate; break
    end
  end
  if not cmd then return complete=='closed' and 'refused' or 'unresolved' end
  local after=E.propose(w,cmd)
  assert(attempt<math.maxinteger)
  attempt=attempt+1
  pending={owner=k,cmd=cmd,after=after}
  return 'send '..k..' '..cmd..' '..attempt
end
return function(line)
  local args={}
  for s in line:gmatch('%S+') do args[#args+1]=s end
  return act(table.unpack(args))
end
