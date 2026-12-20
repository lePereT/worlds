-- Independent local proof rule. Check n = 2q+r by signed decimal
-- multiplication with carry. No Lua conversion of the whole number.
return function(n,certificate)
  local q,r=certificate:match('^([^,]+),([01])$')
  assert(q and (q=='0' or q:match('^%-?[1-9]%d*$')))
  local sign=q:sub(1,1)=='-' and -1 or 1
  local carry=sign*tonumber(r)
  local digits={}
  for j=#q,sign<0 and 2 or 1,-1 do
    local v=2*(q:byte(j)-48)+carry
    digits[#digits+1]=v%10
    carry=v//10
  end
  if carry>0 then digits[#digits+1]=carry end
  while #digits>1 and digits[#digits]==0 do table.remove(digits) end
  local result=(sign<0 and '-' or '')..table.concat(digits):reverse()
  assert(result==n,'arithmetic evidence')
  return tonumber(r)
end
