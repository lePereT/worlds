-- Runs in a different Lua process to the consumer. No Lua on the wire.
local P=require 'clients.process'
local dir=assert(arg[1])
local function output(name,rules)
  local f=assert(io.open(dir..'/'..name,'w'))
  f:write(P.publish(P.receive(rules,'integer')))
  f:close()
end
output('one',[[entry A
A positive answer pred A]])
output('two',[[entry Ready
Ready any answer keep Ready]])
-- Separately presented equivalent body, with an extra private phase.
output('alternative',[[entry Left
Left positive answer pred Right
Right positive answer pred Left]])
output('revision',[[entry Left
Left positive answer pred Right
Right positive answer pred Left
Left zero answer keep Left
Right zero answer keep Right]])
output('false',[[entry B
B positive answer pred C
C positive wrong pred B]])
