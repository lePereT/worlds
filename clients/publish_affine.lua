-- A separate publisher using Relay's native Meaning and FormValue APIs.
-- It contributes a real authority output paired with a child authority input.
local base,out=assert(arg[1]),assert(arg[2])
local v=base..'/vendor/worlds-0.6.6/src/'
package.path=base..'/?.lua;'..base..'/?/init.lua;'..v..'?.lua;'..v..'?/init.lua;'..package.path
assert(require('worlds').development_builder)
local W,M,I=require 'worlds',require 'relay.meaning',require 'relay.domains.integer'
local F,P=require 'relay.form_value',require 'relay.package'
local a=W.development_builder()
local home=a:membrane(nil,'body')
local bias=a:point(home,'bias')
local operand=a:point(home,'operand')
local sum=a:point(home,'sum')
local taken=a:strand(home,{},'taken')
local _,body=M.atom{geometry=a:finish(),knowledge=I.fact({bias,operand,sum},{I.add(operand,bias,sum)}),
  boundary={authority={inputs={taken}},values={inputs={bias,operand},outputs={sum}}}}
local child=assert(P.freeze(body))
local variable=arg[3]=='variable'
local name=variable and 'affine_input' or 'affine'
local b=W.development_builder()
local m=b:membrane(nil,'factory')
local x=b:point(m,'x')
local grant=b:strand(m,{},'grant')
local _,capture=M.atom{geometry=b:finish(),knowledge=I.fact({x},{variable and I.member(x) or I.value(x,'3')}),
  boundary={authority={outputs={grant}},values={inputs=variable and {x} or {},outputs={x}}}}
local package=assert(P.freeze(F.form(child,P.root(child),{capture})))
local ok,linked=P.link{package,child}
assert(ok=='Hit')
local bytes=P.bytes(linked)
assert(require('relay.judge').validate(P.decode(bytes))=='Hit')
local f=assert(io.open(out..'/'..name..'.pkg','wb'))
f:write(P.root(package),'\n',bytes); f:close()
print(name,#bytes)
