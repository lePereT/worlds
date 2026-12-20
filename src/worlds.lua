-- The native distribution can also be used independently.
local W={}
for k,v in pairs(require 'worlds.core') do W[k]=v end
W.profiles={native=4,structural="0.6.6"}
function W.describe(g) return require('worlds.describe')(g) end
-- Accessing the legacy structural interface loads it on demand.
return setmetatable(W,{__index=function(t,k)
  local old=require "worlds.legacy"
  for name,fn in pairs(old) do if rawget(t,name)==nil then t[name]=fn end end
  setmetatable(t,nil)
  return rawget(t,k)
end})
