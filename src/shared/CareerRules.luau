-- Pure progression transactions. The server chooses rewards and reads latest stored data.
local Rules={EngineCosts={350,900,1800},MaxEngineLevel=3}
local function integer(value,min,max)
    return type(value)=="number" and value==value and value%1==0 and value>=min and value<=max
end
function Rules.profile(raw)
    if raw==nil then return {Version=1,Credits=0,XP=0,Engine=0,Receipts={}} end
    assert(type(raw)=="table" and raw.Version==1,"Unsupported career data")
    assert(integer(raw.Credits,0,100000000) and integer(raw.XP,0,100000000),"Invalid career balance")
    assert(integer(raw.Engine,0,3) and type(raw.Receipts)=="table","Invalid career upgrades")
    local receipts={}
    assert(#raw.Receipts<=64,"Invalid receipt history")
    for _,receipt in ipairs(raw.Receipts) do
        assert(type(receipt)=="string" and #receipt<=128,"Invalid receipt")
        table.insert(receipts,receipt)
    end
    return {Version=1,Credits=raw.Credits,XP=raw.XP,Engine=raw.Engine,Receipts=receipts}
end
function Rules.reward(raw,id,rank)
    local p=Rules.profile(raw)
    assert(type(id)=="string" and #id>0 and #id<=128,"Invalid race receipt")
    assert(integer(rank,1,12),"Invalid race rank")
    if table.find(p.Receipts,id) then return p,0 end
    local amount=200+(({150,100,50})[rank] or 0)
    p.Credits=math.min(100000000,p.Credits+amount)
    p.XP=math.min(100000000,p.XP+100)
    table.insert(p.Receipts,id)
    if #p.Receipts>64 then table.remove(p.Receipts,1) end
    return p,amount
end
function Rules.buyEngine(raw,expectedLevel)
    local p=Rules.profile(raw)
    if not integer(expectedLevel,0,2) or p.Engine~=expectedLevel then return nil,"Upgrade changed. Refresh and try again." end
    local cost=Rules.EngineCosts[p.Engine+1]
    if p.Credits<cost then return nil,"Complete more races to earn credits." end
    p.Credits-=cost;p.Engine+=1
    return p,"Engine upgrade saved."
end
function Rules.tuning(base,level)
    level=integer(level,0,3) and level or 0
    local result=table.clone(base)
    result.TopSpeed=base.TopSpeed*(1+level*.04)
    result.Acceleration=base.Acceleration*(1+level*.08)
    return result
end
return Rules
