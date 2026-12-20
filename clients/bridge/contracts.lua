-- Receiver-side equations. No instruction Faces or private machine names.
local W,D,X=require 'worlds',require 'worlds.data',require 'bridge.x86'
local E,G=require 'clients.check',W.geometry
local C={}

-- An instruction chain of length >= 2 has a common private demand.
-- Its whole spine joins the class of done iff an input returns. A
-- save/restore shortcut is forward along that spine. The receiver's
-- single operation has no private demand. The lane exposes its mark.
local function expected(kind)
  local machine,lane=kind=='machine',kind=='lane'
  local ports=machine and {'done','loop','start'} or lane and {'x','y'} or {'done','loop','receipt'}
  local b={version=4,bound=machine and 1 or 0,nodes=machine and 2 or 1,ports=ports,
    rows={home=G.M()},part={home=true},cons={},prod={}}
  local basic={[':home']=true,['']=true}
  local g,need={['@1']={}},{['@1']=D.copy(basic)}
  for i,k in ipairs(ports) do
    b.rows[k]=G.S('home'); b.part[k]=true
    if machine and i~=1 or not machine and i==1 then
      b.cons[k]=true; g[':'..k]={['@1']=basic}
    else
      b.prod[k]=true; g['@1'][':'..k]={}
    end
  end
  if lane then
    b.rows.p=G.P('home'); b.part.p=true; need['@1'][':p']=true
  elseif machine then
    -- At least two equal demands, and no internal offer of the mark.
    need['@1']['@1']=true; need['@2']=need['@1']
    g['@2']=g['@1']; g['@1']={['@2']=basic}
  end
  b.facts=require('worlds.support').facts(g,need)
  return b
end

function C.admit(kind,claim)
  assert(kind=='receiver' or kind=='lane')
  local context={law='open-v4',observer=kind}
  local use,why=E.establish(context,claim,function(c) return expected(c.observer) end)
  if not use then return nil,why end
  return use(context)
end
function C.machine(body,proof,catalogue,memo)
  if not proof or proof.root~=body.root then return nil,'stale proof' end
  local verified,why=X.check(body,proof.hex,memo)
  if not verified then return nil,why end
  local choices=catalogue[body.root]
  local claim=choices and choices[verified.hex]
  if not claim then return nil,'missing publication' end
  local context={law='sysv64-add-v1',observer='return-v4',body=body,hex=verified.hex}
  local use,err=E.establish(context,claim,function(c)
    if #verified.trace<2 then return nil,'trace' end
    return {width=#c.body.capture,child=expected('machine')}
  end)
  if not use then return nil,err end
  return use(context).child
end
function C.link(t,child,partner,start)
  local done,loop,receipt=t.wire(),t.wire(),t.wire()
  t.child(W.bind(child,{home='home',start=start,loop=loop,done=done},{home=true}))
  t.child(W.bind(partner,{home='home',done=done,loop=loop,receipt=receipt},{home=true}))
  return receipt
end
-- Fresh physical observations belong to this encounter only. The slot
-- is part of the key even when several expected values coincide.
local sig={slot='integer',code='string',value='integer',preserved='boolean'}
function C.receipts(want,got)
  if #D.array(want)~=#D.array(got) then return nil,'bad receipt' end
  local need=W.relation.new(sig,want)
  local supplied=W.relation.new(sig,got)
  local receiver=W.receiver({law='sysv64-add-v1',observer='return-v4'},{receipt=supplied})
  local actual=W.form{W.equation.var('receipt')}:at(receiver,{kind='equal',target=need})
  local proof=W.establish(actual)
  if not proof or not W.continue(actual.ref,proof) then return nil,'bad receipt' end
  return true
end
function C.observe(actual,want)
  if type(actual)~="table" or actual.returned~=true then return nil,'no return' end
  if type(actual.code)~='string' or math.type(actual.value)~='integer' or
     type(actual.preserved)~='boolean' then return nil,'bad receipt' end
  local got={slot=want.slot,code=actual.code,value=actual.value,preserved=actual.preserved}
  if not C.receipts({want},{got}) then return nil,'bad receipt' end
  return got
end
return C
