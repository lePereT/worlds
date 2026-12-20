local scalar=require 'tests.scalar'
-- Optional differential test. Use the unmodified membranes-01 oracle as
-- an external dependency. All declarations present, no inactive slots.
local W=require 'worlds'
local G,D=W.geometry,require 'worlds.data'
local path=assert(arg[1],'path to membranes-01')
package.path=path..'/?.lua;'..path..'/ladder/?.lua;'..package.path
local X,L,V,flow=require 'fixtures',require 'logic',require 'readings',require 'oracle.flow'
local M,P,S,F=X.M,X.P,X.S,X.F
local out=assert(io.open(assert(arg[2]),'w'))
local function test(label,rows,existing)
  local r,faces,axes={}, {}, {}
  for k,v in pairs(rows) do
    local h=v.home and v.home[1]
    if v.kind=='S' then
      local scope={}
      for i,p in ipairs(v.scope) do scope[i]={p[1],p[2][1]} end
      r[k]=G.S(h,scope)
    elseif v.kind=='F' then
      local a,b={},{}
      for i,x in ipairs(v.inputs) do a[i]=x[1][1] end
      for i,x in ipairs(v.outputs) do b[i]=x[1][1] end
      r[k]=G.F(h,a,b); faces[#faces+1]=k
    elseif v.kind=='M' then r[k]=G.M(h)
    else r[k]=G.P(h) end
    if existing[k] then axes[#axes+1]=k end
  end
  table.sort(faces); table.sort(axes)
  local law=L.whole(flow.compile(rows,existing))
  out:write('(reset)\n(set-option :timeout 10000)\n',L.decls(law),'(assert ',L.smt(law),')\n')
  local n,yes,old,K=0,0,{},{}
  local function run(i)
    if axes[i] then
      local k=axes[i]
      if r[k].kind=='S' then
        for v=0,3 do old[k]=v; run(i+1) end
      else
        K[k]=nil; run(i+1); K[k]=true; run(i+1)
      end
      return
    end
    for mask=0,(1<<#faces)-1 do
      local a,before={}, {known=K,old=old}
      for j,k in ipairs(faces) do if mask & (1<<(j-1))~=0 then a[k]=true end end
      local y=G.react(r,before,a)
      local z=scalar(r,before,a)
      assert(D.key(y or false)==D.key(z or false))
      local pre,post={},{}
      local function eq(t,v,b) t[#t+1]=L.eq(v,b) end
      for k,v in pairs(r) do
        pre[#pre+1]=V.decl(k)
        if y then eq(post,V.part(k),not not y.part[k]) end
        if v.kind=='F' then eq(pre,V.act(k),not not a[k])
        elseif v.kind=='S' then
          eq(pre,V.old(k),old[k] or 0)
          if y then eq(post,V.occ(k),y.old[k]) end
        else
          eq(pre,V.known(k),not not K[k])
          if y then
            eq(post,V.nextknown(k),not not y.known[k])
            eq(post,V.introduced(k),not not y.introduced[k])
          end
        end
      end
      n=n+1
      out:write('(push)\n(assert ',L.smt(L.And(pre)),')\n; expect ',y and 'sat' or 'unsat','\n(check-sat)\n')
      if y then
        yes=yes+1
        out:write('(assert ',L.smt(L.Not(L.And(post))),')\n; expect unsat\n(check-sat)\n')
      end
      out:write('(pop)\n')
    end
  end
  run(1); assert(yes>0)
  print(label,n,'cases',yes,'lawful')
end
test('79',{r=M(),m1=M('r'),m2=M('m1'),p1=P('m1'),
  s1=S('m2','p1'),s2=S('m1','p1'),s3=S('r'),s4=S('r'),s5=S('m1','p1'),
  f1=F('m2',{'s1'},{'s3'}),f2=F('m2',{'s3'},{'s5','s1'}),
  f3=F('m1',{'s2','s3'},{'s1'}),f4=F('m1',{'s3','s2'},{})},
  {r=true,s1=true,s2=true,s3=true})
test('109',{r=M(),m1=M('r'),m2=M('m1'),p1=P('r'),p2=P('m1'),
  s1=S('m2'),s2=S('m1','p1'),s3=S('r','p2'),s4=S('r'),
  f1=F('m1',{'s4','s1'},{'s2'}),f2=F('m1',{'s3','s1'},{'s4'}),
  f3=F('m2',{'s2'},{'s1','s4'})},{r=true,p1=true,p2=true})
for _,t in ipairs{X.cycle(),X.nested(),X.quota(),X.chain()} do test(t.name,t.rows,t.existing) end
out:close()
