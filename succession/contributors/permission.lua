-- A finite inductive policy. Discover finite derivations by propagating
-- acknowledgement through predecessor lists. A bare cycle gives no grant.
for graph in io.lines() do
  local back,need,rank,todo={},{},{},{}
  for word in graph:gmatch('[^;]+') do
    local i=#need+1
    local op=word:sub(1,1)
    local n=0
    for j in word:gmatch('%d+') do
      j=tonumber(j); back[j]=back[j] or {}
      table.insert(back[j],i)
      n=n+1
    end
    need[i]=op=='a' and n or 1
    rank[i]=0
    if op=='+' then todo[#todo+1]=i; rank[i]=1 end
  end
  local head=1
  while head<=#todo do
    local j=todo[head]; head=head+1
    for _,i in ipairs(back[j] or {}) do
      need[i]=need[i]-1
      if need[i]==0 and rank[i]==0 then
        rank[i]=rank[j]+1; todo[#todo+1]=i
      end
    end
  end
  print(table.concat(rank,','))
end
