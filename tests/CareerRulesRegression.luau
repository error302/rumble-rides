local p=Career.profile(nil)
assert(p.Credits==0 and p.Engine==0)
local earned
p,earned=Career.reward(p,"server-a:1",1);assert(earned==350 and p.Credits==350 and p.XP==100)
local duplicate,again=Career.reward(p,"server-a:1",1)
assert(again==0 and duplicate.Credits==350 and duplicate.XP==100)
local bought=Career.buyEngine(p,0);assert(bought and bought.Credits==0 and bought.Engine==1)
assert(p.Credits==350 and p.Engine==0,"Callback mutated its input")
assert(Career.buyEngine(bought,0)==nil,"Concurrent/replayed purchase charged twice")
assert(Career.buyEngine(bought,1)==nil,"Insufficient funds accepted")
for _,bad in ipairs({-1,3,.5,"0",{},math.huge,0/0}) do assert(Career.buyEngine(p,bad)==nil) end
for rank=1,12 do local q,n=Career.reward(nil,"rank:"..rank,rank);assert(n>=200 and q.Credits==n) end
local ok=pcall(Career.profile,{Version=2});assert(not ok,"Unknown schema silently overwritten")
ok=pcall(Career.profile,{Version=1,Credits=-1,XP=0,Engine=0,Receipts={}});assert(not ok)
local rich=Career.profile(nil);rich.Credits=10000
for level=0,2 do rich=assert(Career.buyEngine(rich,level)) end
assert(rich.Credits==6950 and rich.Engine==3 and Career.buyEngine(rich,3)==nil)
local base={TopSpeed=100,Acceleration=50}
local tuned=Career.tuning(base,3);assert(math.abs(tuned.TopSpeed-112)<.001 and tuned.Acceleration==62 and base.TopSpeed==100)
print("Career transactions: rewards, duplicate receipts, replayed purchases, balances, schema and tuning passed")
