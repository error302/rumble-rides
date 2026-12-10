-- Each transaction reads the latest stored profile; no cached profile is written back.
local Players=game:GetService("Players")
local DSS=game:GetService("DataStoreService")
local RS=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local HttpService=game:GetService("HttpService")
local Shared=RS:FindFirstChild("RumbleRides") or RS:WaitForChild("ApexCoast")
local Rules=require(Shared:WaitForChild("CareerRules"))
local store=DSS:GetDataStore(RunService:IsStudio() and "RumbleRidesCareer_Studio_v1" or "RumbleRidesCareer_v1")
local session=HttpService:GenerateGUID(false)
local Service={}
local queues,ready,lastBuy={},{},{}
local pending=0
local function publish(player,p)
    player:SetAttribute("Credits",p.Credits)
    player:SetAttribute("EngineLevel",p.Engine)
    player:SetAttribute("DriverLevel",1+math.floor(p.XP/500))
    player:SetAttribute("LevelProgress",(p.XP%500)/500)
end
local function enqueue(player,work)
    local queue=queues[player]
    if queue then table.insert(queue,work);return end
    queue={work};queues[player]=queue;pending+=1
    task.spawn(function()
        while #queue>0 do
            local job=table.remove(queue,1)
            local ok,err=pcall(job)
            if not ok then
                player:SetAttribute("CareerStatus","Saving unavailable. Rejoin to refresh your career.")
                warn("[Career] Transaction unavailable: "..tostring(err))
            end
        end
        queues[player]=nil;pending-=1
        if player.Parent~=Players then ready[player]=nil;lastBuy[player]=nil end
    end)
end
local function transaction(player,transform)
    player:SetAttribute("CareerStatus","Saving…")
    local result
    local ok,err
    for attempt=1,3 do
        ok,err=pcall(function()
            result=store:UpdateAsync("player:"..player.UserId,function(raw)
                return transform(Rules.profile(raw))
            end)
        end)
        if ok then break end
        if attempt<3 then task.wait(attempt*2) end
    end
    if not ok then error(err) end
    publish(player,Rules.profile(result))
    return result
end
function Service.AwardFinish(player,roundId,rank)
    -- Only called by RaceManager after ordered server checkpoint completion.
    local receipt=session..":"..roundId
    enqueue(player,function()
        if not ready[player] then error("Career was not loaded; reward could not be saved") end
        transaction(player,function(p) return (Rules.reward(p,receipt,rank)) end)
        player:SetAttribute("CareerStatus","Race reward saved.")
    end)
end
function Service.Init(remotes)
    local buy=remotes:FindFirstChild("BuyEngineUpgrade") or Instance.new("RemoteEvent")
    buy.Name="BuyEngineUpgrade";buy.Parent=remotes
    local function load(player)
        player:SetAttribute("CareerStatus","Loading career…")
        enqueue(player,function()
            local p=Rules.profile(store:GetAsync("player:"..player.UserId))
            publish(player,p);ready[player]=true
            player:SetAttribute("CareerStatus",RunService:IsStudio() and "Studio test career loaded." or "Career loaded.")
        end)
    end
    Players.PlayerAdded:Connect(load)
    for _,player in ipairs(Players:GetPlayers()) do load(player) end
    Players.PlayerRemoving:Connect(function(player)
        if not queues[player] then ready[player]=nil;lastBuy[player]=nil end
    end)
    buy.OnServerEvent:Connect(function(player,expectedLevel)
        if type(expectedLevel)~="number" or expectedLevel%1~=0 or expectedLevel<0 or expectedLevel>2 then return end
        if not ready[player] or player:GetAttribute("RaceReady")==true then return end
        if lastBuy[player] and os.clock()-lastBuy[player]<1 then return end
        lastBuy[player]=os.clock()
        enqueue(player,function()
            if player:GetAttribute("RaceReady")==true then return end
            local message=""
            transaction(player,function(p)
                local nextProfile,reason=Rules.buyEngine(p,expectedLevel)
                message=reason
                return nextProfile or p
            end)
            player:SetAttribute("CareerStatus",message)
        end)
    end)
    game:BindToClose(function()
        local deadline=os.clock()+25
        while pending>0 and os.clock()<deadline do task.wait(.1) end
    end)
end
return Service
