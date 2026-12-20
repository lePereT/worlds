-- Comparison process only. Replay the receiver's actual inputs with
-- every past row retained, using literal reachability on each encounter.
local G,D=require 'worlds.geometry',require 'worlds.data'
local E=require 'extent'
local react=G.react
local whole,prior,checked={},nil,0
local function count(t)
  local n=0; for _ in pairs(t) do n=n+1 end; return n
end
function G.react(rows,before,active)
  for k,row in pairs(rows) do
    assert(not whole[k] or D.key(whole[k])==D.key(row))
    whole[k]=D.copy(row)
  end
  local compact=assert(react(rows,before,active))
  prior=assert(react(whole,prior or before,active,nil,{reference=true}))
  for k in pairs(rows) do
    for _,field in ipairs{'old','known','part','introduced','binding'} do
      assert(compact[field][k]==prior[field][k],field)
    end
  end
  checked=checked+1
  return compact
end

local function compare(w)
  -- Neither a leaked fresh right nor a missing old one is admissible.
  for k,v in pairs(prior.old) do
    if v==2 then assert(w.before.old[k]==2) end
  end
  if w.size==0 then return end
  for k in pairs(w.rows) do
    for _,field in ipairs{'old','known','binding'} do
      assert(w.before[field][k]==prior[field][k],field)
    end
  end
end

return function()
  local largest,small=0,0
  for _,r in ipairs{'L','R'} do
    for _,s in ipairs{'0','1','*'} do
      for _,t in ipairs{'','0','1','*'} do
        whole,prior={},nil
        local w=E.install('A',r..s..t)
        compare(w)
        for j=1,t=='' and 1 or 12 do
          local route=E.role(w,'token')
          local cmd=E.role(w,route):gsub('%*',tostring((j//2)%2))
          w=E.propose(w,cmd); compare(w)
          if count(whole)>largest then largest,small=count(whole),w.size end
        end
        if t~='' then
          w=assert(E.remove(w,'permit')); compare(w)
          w=assert(E.remove(w,'L')); compare(w)
        end
      end
    end
  end
  -- One passive reference, two different histories. Reintroduction fails
  -- when support is already known. Erasing this one bit changes the law.
  local rows={h=G.M(),p=G.P('h'),i=G.S('h',{{'r','p'}}),o=G.S('h',{{'s','p'}}),
    f=G.F('h',{'i'},{'o'})}
  local bad,why=react(rows,{old={i=2},known={h=true,p=true}},{f=true})
  assert(not bad and why=='introduction')
  assert(react(rows,{old={i=2},known={h=true}},{f=true}))
  return 'Native replay matched '..checked..' reactions. Largest retained history '..largest..
    ' rows vs '..small..' live. Erasing prior support changed admission.'
end
