local D=require 'worlds.data'
local T={n=0}
print(_VERSION)
function T.ok(b,why)
  assert(b,why or 'expected true')
  T.n=T.n+1
end
function T.eq(x,y)
  if x==nil or y==nil then T.ok(x==y,'unexpected nil'); return end
  T.ok(D.key(x)==D.key(y),'values differ')
end
function T.rejects(f)
  local ok=pcall(f)
  T.ok(not ok,'expected invalid input')
end
function T.count(A)
  local n=0
  for _ in pairs(A) do n=n+1 end
  return n
end
function T.group(name)
  print(string.format('%-53s %6d assertions',name,T.n))
  T.n=0
end
return T
