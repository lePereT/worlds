-- Closed instruction vocabulary for one SysV AMD64 leaf.
-- RDI is the supplied Int. RSI points to consecutive signed 64-bit captures.
local W,D=require 'worlds',require 'worlds.data'
local L,R=require 'clients.check',W.relation
local X={}

-- Generate candidates. The verifier below reads the actual byte string.
function X.emit(body,saved)
  local n=#body.capture
  local slots,arguments={},0
  local function visit(t)
    if t.input==n+1 then arguments=arguments+1
    elseif t.input then slots[#slots+1]=t.input
    else assert(t[1] and t[2],'outside addition subset'); visit(t[1]); visit(t[2]) end
  end
  visit(body.expression)
  assert(body.remaining==1 and arguments==1 and #slots<=4,'unsupported target expression')
  local bytes=saved and '534889fb' or '4889f8'
  for i=1,#slots do
    local k=slots[saved and (#slots+1-i) or i]
    bytes=bytes..assert((saved and {'48031e','48035e08'} or {'480306','48034608'})[k])
  end
  return bytes..(saved and '4889d85bc3' or 'c3')
end

-- Decode into the expressions actually left in registers and the PC route.
-- A return is identified by RET and its popped target, before any ABI test.
local function execute(hex,n)
  local pc,trace,stack=1,{}, {'continuation'}
  local regs={rax='incoming.rax',rbx='incoming.rbx',rdi={input=n+1}}
  local function take(op)
    if hex:sub(pc,pc+#op-1)~=op then return false end
    pc=pc+#op; trace[#trace+1]=op; return true
  end
  local function add(dst,k)
    if k>n or type(regs[dst])~='table' then return false end
    regs[dst]={regs[dst],{input=k}}
    return true
  end
  while pc<=#hex do
    if take('53') then
      if #stack~=1 then return nil,'stack extent' end
      stack[#stack+1]=regs.rbx
    elseif take('5b') then regs.rbx=table.remove(stack)
    elseif take('4883c408') then table.remove(stack)
    elseif take('4889f8') then regs.rax=regs.rdi
    elseif take('4889fb') then regs.rbx=regs.rdi
    elseif take('4889d8') then regs.rax=regs.rbx
    elseif take('480306') then if not add('rax',1) then return nil,'load' end
    elseif take('48034608') then if not add('rax',2) then return nil,'load' end
    elseif take('48031e') then if not add('rbx',1) then return nil,'load' end
    elseif take('48035e08') then if not add('rbx',2) then return nil,'load' end
    elseif take('c3') then
      if pc<=#hex then return nil,'trailing bytes' end
      return {target=table.remove(stack),depth=#stack,rax=regs.rax,rbx=regs.rbx,trace=trace}
    else return nil,'unknown instruction' end
    if #stack==0 then return nil,'stack underflow' end
  end
  return nil,'incomplete'
end
X.execute=execute

-- One bit column. The mathematical side totals all occurrences at once.
-- The machine side retains a separate carry for each decoded hardware ADD.
local function columns(source,machine,arity)
  local function total(t,bits)
    if t.input then return (bits>>(t.input-1))&1 end
    return total(t[1],bits)+total(t[2],bits)
  end
  local function ripple(t,bits,carries,out)
    if t.input then return (bits>>(t.input-1))&1 end
    local a=ripple(t[1],bits,carries,out)
    local b=ripple(t[2],bits,carries,out)
    local c=carries[#out+1] or 0
    out[#out+1]=(a&b)|(c&(a~b))
    return a~b~c
  end
  local states,U,good,rows={},{},{},{}
  local function intern(v)
    local key=D.key(v)
    if not U[key] then U[key]=true; states[#states+1]=v end
    return key
  end
  local initial=intern({0,{}})
  local count=1<<arity
  for _,state in ipairs(states) do
    local key=D.key(state)
    good[key]=true
    for bits=0,count-1 do
      local sum=state[1]+total(source,bits)
      local carry={}
      local bit=ripple(machine,bits,state[2],carry)
      if bit~=(sum&1) then good[key]=nil end
      rows[#rows+1]={src=key,bits=bits,dst=intern({sum>>1,carry})}
    end
  end
  local columns=R.new({src='string',bits='integer',dst='string'},rows)
  local E={}
  for row in R.rows(columns) do
    E[row.src]=E[row.src] or {}
    E[row.src][row.dst]=true
  end
  local invariant=L.invariant(U,good,E)
  return invariant[initial],#states,#rows
end

-- The fixed decoder has no branches, memory stores other than stack saves,
-- or writes to RBP or R12..R15. Its loads require the indicated prefix.
function X.check(body,hex,memo)
  local function establish()
    local n=#body.capture
    local actual,reason=execute(hex,n)
    if not actual then return {error=reason} end
    if actual.target~='continuation' or actual.depth~=0 then return {error='return target'} end
    if actual.rbx~='incoming.rbx' then return {error='RBX'} end
    if type(actual.rax)~='table' then return {error='undefined result'} end
    local terms=0
    local function supported(t)
      if t.input then terms=terms+1; return t.input>=1 and t.input<=n+1 end
      return t[1] and t[2] and supported(t[1]) and supported(t[2])
    end
    if body.remaining~=1 or n>2 or not supported(body.expression) or terms>5 then
      return {error='arithmetic domain'}
    end
    local ok,states,obligations=columns(body.expression,actual.rax,n+1)
    if not ok then return {error='value'} end
    return {root=body.root,hex=hex,trace=actual.trace,states=states,columns=obligations}
  end
  local proof
  if memo then proof=memo({'sysv-leaf-v1',body,hex},establish) else proof=establish() end
  if proof.error then return nil,proof.error end
  return proof
end

function X.choose(body,offers,memo)
  local best,cost
  for _,o in ipairs(offers) do
    local proof=X.check(body,o.hex,memo)
    if proof and (not cost or o.cost<cost) then best,cost=proof,o.cost end
  end
  return best
end
return X
