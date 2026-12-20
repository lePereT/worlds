-- Positive membership needs strict descent. Complete coverage also
-- requires closure, so omissions cannot be used as negative evidence.
local function split(s,sep)
  local out={}
  for word in s:gmatch('[^'..sep..']+') do out[#out+1]=word end
  assert(#out>0 and table.concat(out,sep)==s)
  return out
end
local function index(s,max)
  local n=tonumber(s)
  assert(math.type(n)=='integer' and n>=0 and n<=max and tostring(n)==s)
  return n
end
return function(graph,certificate)
  local nodes,ranks=split(graph,';'),split(certificate,',')
  assert(#nodes>=4 and #nodes==#ranks)
  for i,x in ipairs(ranks) do ranks[i]=index(x,#nodes) end
  for i,w in ipairs(nodes) do
    local rank=ranks[i]
    local ok=w=='+'
    if w~='+' and w~='-' then
      local op=w:sub(1,1)
      assert(op=='a' or op=='e')
      local hits,edges=0,split(w:sub(2),',')
      for _,word in ipairs(edges) do
        local j=index(word,#nodes)
        assert(j>0)
        if ranks[j]>0 and (rank==0 or ranks[j]<rank) then hits=hits+1 end
      end
      ok=hits>0 and (op=='e' or hits==#edges)
    end
    assert(ok==(rank>0),'policy evidence')
  end
  local grants={}
  for i=1,4 do grants[i]=ranks[i]>0 end
  return grants
end
