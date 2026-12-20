-- Scalar contributions shared by direct reaction and open publication.
local D=require 'worlds.data'
local I={}
local function add(A,B) for k in pairs(B) do A[k]=true end end
local function ancestry(rows,x,set)
  while x and not set[x] do set[x]=true; x=rows[x].home end
end
local function once(A,B)
  for k in pairs(B) do if A[k] then return false end; A[k]=true end
  return true
end

function I.plan(rows,active,decl,children)
  local P={prod={},cons={},part={},support={}}
  for s in pairs(decl) do
    local r=rows[s]
    if r.kind=='S' then
      local S={}
      ancestry(rows,r.home,S)
      for _,p in ipairs(r.scope) do if p[1]=='s' then ancestry(rows,p[2],S) end end
      P.support[s]=S
    end
  end
  for f in pairs(active) do
    local r=assert(rows[f])
    assert(r.kind=='F' and active[f]==true,'invalid active Face')
    P.part[f]=true; ancestry(rows,r.home,P.part)
    for _,s in ipairs(r.inputs) do
      if P.cons[s] then return nil,'double consumption' end
      P.cons[s]=true
    end
    for _,s in ipairs(r.outputs) do
      if P.prod[s] then return nil,'double production' end
      P.prod[s]=true
    end
  end
  for _,b in ipairs(D.array(children)) do
    assert(b.version==4,'native version')
    for k,r in pairs(b.rows) do
      assert(rows[k] and D.key(rows[k])==D.key(r),'port mismatch')
      if not decl[k] then return nil,'missing port' end
    end
    if not once(P.prod,b.prod) then return nil,'double production' end
    if not once(P.cons,b.cons) then return nil,'double consumption' end
    add(P.part,b.part)
  end
  for s,S in pairs(P.support) do
    if P.prod[s] or P.cons[s] then P.part[s]=true; add(P.part,S) end
  end
  return P
end
return I
