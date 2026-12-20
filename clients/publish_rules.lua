-- An independently published control family. Its observer includes
-- one authorised issue of a successor after a completed rendezvous.
package.path='../src/?.lua;../?.lua;../?/init.lua;'..package.path
local P,C=require 'clients.process',require 'relay.canonical'
local packages={
  finite={'rank','entry A\nA positive answer pred B\nB positive answer pred A'},
  renew={'productive','entry Z\nZ any answer keep Z'},
  changed={'productive','entry A\nA positive answer pred B\nB positive answer pred A\nA zero answer keep A\nB zero answer keep B'}
}
for name,p in pairs(packages) do
  local body=P.receive(p[2],'integer')
  local wire={rules=P.publish(body),law=p[1],proof=assert(P.prove(body,p[1]))}
  local f=assert(io.open(arg[1]..'/'..name..'.w','wb'))
  f:write(C.encode(wire)); f:close()
end
