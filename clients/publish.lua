-- Run once per translation unit, in the supplied Relay compiler environment.
local base,name,out=assert(arg[1]),assert(arg[2]),assert(arg[3])
local vendor=base..'/vendor/worlds-0.6.6/src/'
package.path=base..'/?.lua;'..base..'/?/init.lua;'..vendor..'?.lua;'..vendor..'?/init.lua;'..package.path
assert(require('worlds').development_builder)
local Front,Package,Judge=require 'relay.front',require 'relay.package',require 'relay.judge'
local file='source/'..name..'.relay'
local f=assert(io.open(file)); local src=f:read('*a'); f:close()
local compiled=Front.compile(src,name,file)
local bytes=Package.bytes(compiled.package)
assert(Judge.validate(Package.decode(bytes))=='Hit')
local wire=assert(io.open(out..'/'..name..'.pkg','wb'))
wire:write(compiled.root,'\n',bytes); wire:close()
print(name,#bytes)
