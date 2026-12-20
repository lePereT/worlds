-- This independent co-participant has no knowledge of the machine graph.
package.path='../src/?.lua;../?.lua;'..package.path
local W,C=require 'worlds',require 'relay.canonical'
local G=W.geometry
local r={home=G.M(),done=G.S('home'),loop=G.S('home'),receipt=G.S('home'),
  accept=G.F('home',{'done'},{'loop','receipt'})}
local b=assert(W.publish(W.form{{rows=r,active={accept=true}}},{'done','loop','receipt'}))
local out=assert(io.open(arg[1]..'/receiver.w','wb'))
out:write(C.encode(b)); out:close()
-- A single lane of a width-indexed rendezvous. Its shared point remains
-- public until all the copies have been assembled at the receiving cut.
local lane={home=G.M(),p=G.P('home'),x=G.S('home'),y=G.S('home'),
  effect=G.S('home',{{'s','p'}}),step=G.F('home',{'x'},{'y','effect'})}
local a=assert(W.publish(W.form{{rows=lane,active={step=true}}},{'p','x','y'}))
local f=assert(io.open(arg[1]..'/lane.w','wb'))
f:write(C.encode(a)); f:close()
-- Independently send the width-four specialisation as a proposal.
local rows,children,names={},{},{}
for i=1,4 do
  local x,y='x'..i,'y'..i
  local b=W.bind(a,{home='home',p='shared',x=x,y=y})
  for k,v in pairs(b.rows) do rows[k]=v end
  names[#names+1]=x; names[#names+1]=y; children[i]=b
end
local joint=assert(W.publish(W.form(children),names))
local wire=assert(io.open(arg[1]..'/four.w','wb'))
wire:write(C.encode(joint)); wire:close()
