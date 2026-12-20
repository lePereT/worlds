local M={}

function M.dense(xs,what)
  assert(type(xs)=='table',what..' must be an array')
  local n=#xs
  for k in pairs(xs) do
    assert(type(k)=='number' and k%1==0 and k>=1 and k<=n,
      what..' must be a dense array')
  end
  return xs
end

function M.copy(xs)
  local out={}
  for i,x in ipairs(xs or {}) do out[i]=x end
  return out
end

function M.kind()
  local mt={}
  local function seal(st) return setmetatable({_state=st},mt) end
  local function state(x) return getmetatable(x)==mt and x._state or nil end
  local function is(x) return state(x)~=nil end
  return seal,state,is
end

return M
