-- Restricted open world. Only the host's current named ports can be
-- reached in future. Fresh local names never re-enter via an old alias.
local G,D=require 'worlds.geometry',require 'worlds.data'
local E={}

-- Project the reference-closed live ports, including exact earlier
-- support, after a committed reaction. No history table is consulted.
local function cut(rows,after,ports,serial)
  local keep={}
  for _,id in pairs(ports) do
    assert(after.old[id]==2)
    keep[#keep+1]=id
  end
  local nextRows,b,count=G.boundary(rows,after,keep)
  return {rows=nextRows,before=b,ports=ports,serial=serial,size=count}
end

local function fresh(w)
  assert(w.serial<math.maxinteger)
  w.serial=w.serial+1
  return 's'..w.serial
end
local function issue(w,k,role)
  local id=fresh(w)
  w.rows[id]=G.S('home',{{'s',w.owner},{'r',role}})
  w.ports[k]=id
  return id
end

function E.install(owner,word)
  assert(word:match('^[LR][01*][01*]?$'))
  local w={owner=owner,rows={home=G.M(),[owner]=G.P('home')},ports={},serial=0}
  local route=word:sub(1,1)
  local outputs={}
  local function bind(key,role)
    w.rows[role]=G.P('home')
    outputs[#outputs+1]=issue(w,key,role)
  end
  bind('token',route)
  bind(route,route..word:sub(2,2))
  if #word==3 then
    local other=route=='L' and 'R' or 'L'
    bind(other,other..word:sub(3,3))
    bind('permit','renew')
  end
  w.rows.seed=G.S('home')
  w.rows.install=G.F('home',{'seed'},outputs)
  local a=assert(G.react(w.rows,{old={seed=2},known={home=true}},{install=true}))
  assert(a.known[owner] and not a.known[route]) -- reference alone is passive
  local out=cut(w.rows,a,w.ports,w.serial)
  out.owner=owner
  out.renew=#word==3
  return out
end

function E.role(w,k)
  local id=w.ports[k]
  if id then return w.rows[id].scope[2][2] end
end
function E.remove(w,k)
  local id=w.ports[k]
  if not id then return nil end
  local rows,ports=D.copy(w.rows),D.copy(w.ports)
  local supply={serial=w.serial}
  local drop=fresh(supply)
  rows[drop]=G.F('home',{id},{})
  local after=assert(G.react(rows,w.before,{[drop]=true}))
  ports[k]=nil
  local out=cut(rows,after,ports,supply.serial)
  out.owner,out.renew=w.owner,w.renew
  return out
end

-- Private copies only. A missing or damaged observation discards this
-- entire candidate, including the proposed successor.
function E.propose(old,cmd)
  local w=D.copy(old)
  local r=assert(E.role(w,'token'))
  local role=assert(E.role(w,r))
  assert(cmd==role or (role==r..'*' and (cmd==r..'0' or cmd==r..'1')))
  w.rows[cmd]=G.P('home')
  local inputs={w.ports.token,w.ports[r]}
  w.ports.token,w.ports[r]=nil,nil
  local outputs={}
  if w.renew then
    inputs[#inputs+1]=assert(w.ports.permit)
    local nextRoute=r=='L' and 'R' or 'L'
    w.rows[nextRoute]=G.P('home')
    outputs[1]=issue(w,'token',nextRoute)
    outputs[2]=issue(w,r,role)
    outputs[3]=issue(w,'permit','renew')
  end
  local req,ack,send,peer,finish=fresh(w),fresh(w),fresh(w),fresh(w),fresh(w)
  w.rows[req]=G.S('home',{{'s',w.owner},{'r',cmd}})
  w.rows[ack]=G.S('home',{{'s',w.owner},{'r',cmd}})
  w.rows[send]=G.F('home',inputs,{req})
  w.rows[peer]=G.F('home',{req},{ack})
  w.rows[finish]=G.F('home',{ack},outputs)
  local a=assert(G.react(w.rows,w.before,{[send]=true,[peer]=true,[finish]=true}))
  for _,i in ipairs(inputs) do assert(a.old[i]==3) end
  local out=cut(w.rows,a,w.ports,w.serial)
  if out.size==0 then return {size=0,ports={}},cmd end
  out.owner,out.renew=w.owner,w.renew
  return out,cmd
end
return E
