-- Trusted launcher. The handler has no files, environment, clock, native
-- loader, debug library, subprocess facility, import search or raw streams.
local mode=arg[1]
local modules={}
for i=2,#arg do modules[arg[i]]=true end
local env={assert=assert,error=error,pcall=pcall,ipairs=ipairs,pairs=pairs,
  type=type,tostring=tostring,tonumber=tonumber,next=next,getmetatable=getmetatable,
  string=string,table=table,math=math,setmetatable=setmetatable}
local loaded={}
local function import(k)
  assert(modules[k],'undeclared dependency '..k)
  if not loaded[k] then
    local code=assert(loadfile(k:gsub('%.','/')..'.lua','t',env))
    loaded[k]=assert(code())
    io.stderr:write(k,'\n')
  end
  return loaded[k]
end
env.require=import
local handle=import(mode)
assert(env.io==nil and env.os==nil and env.debug==nil and env.load==nil)
for line in io.lines() do
  local reply=handle(line)
  assert(type(reply)=='string' and not reply:find('\n'))
  io.write(reply,'\n')
end
