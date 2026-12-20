-- Publication binds junction and support variables without guessing
-- exterior feedback. No private carrier declarations are transmitted.
local G,I,D,J=require 'worlds.geometry',require 'worlds.incidence',require 'worlds.data',require 'worlds.junction'
local N={}
function N.publish(rows,active,expose,children,limit)
  children=children or {}
  local public=G.interface(rows,expose)
  local P,why=I.plan(rows,active,rows,children)
  if not P then return nil,why end
  local b={version=4,rows={},ports={},cons={},prod={},part={}}
  for k in pairs(public) do
    assert(rows[k].kind~='F','Face identities must remain private')
    b.rows[k]=D.copy(rows[k])
    if rows[k].kind=='S' then b.ports[#b.ports+1]=k end
    b.cons[k],b.prod[k],b.part[k]=P.cons[k],P.prod[k],P.part[k]
  end
  table.sort(b.ports)
  for k in pairs(P.cons) do
    if not P.prod[k] and not public[k] then return nil,'private input needs a port' end
  end
  b.facts,b.nodes,b.bound=J.build(P,rows,active,children,public)
  if limit then
    assert(math.type(limit)=='integer' and limit>=0,'fact limit')
    for _,r in pairs(b.facts) do for _ in pairs(r.rows) do
      if limit==0 then return nil,'incomplete' end
      limit=limit-1
    end end
  end
  return b
end

function N.bind(b,at,rigid)
  assert(b.version==4,'native version')
  local used={}
  for x in pairs(b.rows) do
    local name=assert(at[x],'unbound port')
    assert(not used[name],'alias requires a new publication')
    used[name]=true
  end
  local function rename(set)
    local out={}
    for k in pairs(set) do out[assert(at[k])]=true end
    return out
  end
  local ports={}
  for i,x in ipairs(b.ports) do ports[i]=at[x] end
  table.sort(ports)
  return {version=4,rows=G.bind(b.rows,at,rigid),ports=ports,prod=rename(b.prod),
    cons=rename(b.cons),part=rename(b.part),nodes=b.nodes,bound=b.bound,facts=J.bind(b.facts,at)}
end
-- A derivation assembled solely from previously checked open premises.
-- The receiver chooses the premises, their maps and the desired heading.
function N.compose(plan,expose,limit)
  local rows,children={},{}
  for i,item in ipairs(D.array(plan)) do
    local child=N.bind(item.surface,item.at,item.rigid)
    for k,v in pairs(child.rows) do
      if rows[k] and D.key(rows[k])~=D.key(v) then return nil,'port mismatch' end
      rows[k]=v
    end
    children[i]=child
  end
  return N.publish(rows,{},expose,children,limit)
end

function N.establish(context,claim,limit)
  return require('worlds.residual').establish(context,claim,function(c)
    if c.version~=4 then return nil,'version' end
    return N.compose(c.plan,c.expose,limit)
  end)
end
return N
