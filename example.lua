local W=require 'worlds'
local G,R,P=W.geometry,W.relation,require 'clients.process'

-- A single private Boolean controls an encounter and its visible reading.
local relation=W.form({
  rows={root=G.M(),input=G.S('root'),output=G.S('root'),
        transfer=G.F('root',{'input'},{'output'})},
  before={known={root=true},old={input=2}},
  active={transfer='choose'},
  factors={R.new({choose='boolean'},{{choose=false},{choose=true}})},
  read={after={'old','output'}}
},{'after'})
local possible={}
for _,row in pairs(relation.rows) do possible[row.after]=true end
assert(possible[0] and possible[2] and not possible[3])
print('Output can be absent or live.')

-- A caller needs the handle and shape, never the private count.
local body=P.receive('entry A\nA positive tick pred A','integer')
assert(P.prove(body,'rank'))
local s=P.session()
local handle=s.form(body,3,'2')
assert(s.available(handle,'sustained')==false)
while s.available(handle,'immediate') do
  local width=s.shape(handle)
  local xs={}
  for i=1,width do xs[i]=i end
  local response=assert(s.apply(handle,xs))
  print(response.label,table.concat(response.tuple,', '))
  handle=response.successor
end
local answer,reason=s.apply(handle,{1,2,3})
assert(answer==nil and reason=='refuted')
print('The selected service has finished.')
