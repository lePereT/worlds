-- All the pieces may be individually unusable. Only a complete
-- circuit with actual ingress grounds both demands for the fresh Point.
local W=require 'worlds'
local G=W.geometry
local live=W.receiver{before={known={m=true},old={seed=2}}}
local vacant=W.receiver{before={known={m=true}}}

local function piece(i,n,seeded)
  local a,b='x'..((i-2)%n+1),'x'..i
  local rows={m=G.M(),p=G.P('m'),[a]=G.S('m'),[b]=G.S('m')}
  local ins,outs,ports={a},{b},{a,b,'p'}
  if i==1 and seeded then
    rows.seed=G.S('m')
    ins[2]='seed'
    ports[4]='seed'
  end
  if i<=2 then
    local key='private'..i
    rows[key]=G.S('m',{{'s','p'}})
    outs[2]=key
  end
  local face='f'..i
  rows[face]=G.F('m',ins,outs)
  local raw=W.form{{active={[face]=true}},{rows=rows}}
  local cut=assert(W.publish(raw,ports))
  assert(not cut.rows[face] and not cut.rows['private'..i])
  return raw,cut
end

local function check(subject,receiver,want)
  local req=W.form{subject,{read={fresh={'introduced','p'}}}}:at(receiver)
  local got=W.continue(req.ref,assert(W.establish(req)))
  assert(W.relation.empty(got)==not want)
  for row in W.relation.rows(got) do assert(row.fresh) end
end
local function balanced(p,i,j)
  if i==j then return p[i] end
  local k=(i+j)//2
  return W.form{balanced(p,i,k),balanced(p,k+1,j)}
end

for _,n in ipairs{3,64} do
  local raw,cut,ungrounded={},{},{}
  local left,right=W.form{},W.form{}
  for i=1,n do
    raw[i],cut[i]=piece(i,n,true)
    ungrounded[i]=piece(i,n,false)
    left=W.form{left,cut[i]}
    right=W.form{cut[i],right}
    check(left,live,i==n)
  end
  check(W.form(raw),live,true)
  check(right,live,true)
  check(balanced(cut,1,n),live,true)
  check(left,vacant,false)
  check(W.form(ungrounded),vacant,false)
  local final=assert(W.publish(left,{'seed','p'}))
  assert(#final.ports==1)
  check(final,live,true)
  if n==3 then
    for i=1,3 do for j=1,3 do if i~=j then
      local a,b,c=cut[i],cut[j],cut[6-i-j]
      local owner=(i==1 or j==1) and live or vacant
      check(a,i==1 and live or vacant,false)
      check(W.form{a,b},owner,false)
      check(W.form{W.form{a,b},c},live,true)
      check(W.form{a,W.form{b,c}},live,true)
    end end end
  end
  print('Ring passed',n,'pieces. Only the final prefix reacts. Erased to one Strand port')
end
