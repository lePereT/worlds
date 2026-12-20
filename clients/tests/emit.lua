-- Emit only proved candidates. Link the exact bytes as immutable text.
local B,X=require 'bridge.package',require 'bridge.x86'
local path,out=arg[1],arg[2]
local asm=assert(io.open(out..'/leaves.S','w'))
local header=assert(io.open(out..'/leaves.h','w'))
local index=assert(io.open(out..'/code.map','w'))
local unique={}
asm:write('.text\n')
for i=3,#arg do
  local f=B.load(path..'/'..arg[i]..'.pkg')
  for _,saved in ipairs{false,true} do
    local hex=X.emit(f,saved)
    local proof=assert(X.check(f,hex))
    local id='leaf'..(i*2+(saved and 1 or 0))
    assert(not unique[hex]); unique[hex]=true
    asm:write(('.global %s, %s_end\n%s:\n.byte %s\n%s_end:\n'):format(
      id,id,id,hex:gsub('..','0x%0,'):sub(1,-2),id))
    header:write('extern int64_t '..id..'(int64_t,const int64_t*);\nextern const unsigned char '..id..'_end[];\n')
    index:write(id,' ',hex,'\n')
    print(arg[i],id,hex,proof.states..' carry states',proof.columns..' columns')
  end
end
asm:write('.section .note.GNU-stack,"",@progbits\n')
index:close(); asm:close()
header:write('static const struct leaf leaves[]={\n')
local map=assert(io.open(out..'/code.map'))
for row in map:lines() do
  local id,hex=row:match('^(%w+) (%x+)$')
  header:write(('{"%s",%s,%s_end},\n'):format(hex,id,id))
end
map:close(); header:write('};\n'); header:close()
