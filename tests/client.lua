-- A caller with no definitions, private count or list of shapes.
return function(session,key)
  local width,sort=session.shape(key)
  local args={}
  for i=1,width do args[i]=sort=='string' and tostring(i) or i end
  return session.apply(key,args)
end
