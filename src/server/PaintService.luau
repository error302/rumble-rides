local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Shared = RS:FindFirstChild("RumbleRides") or RS:WaitForChild("ApexCoast")
local palette = require(Shared:WaitForChild("PaintPalette"))
local Service = {}
function Service.Init(remotes)
    local remote = remotes:FindFirstChild("SelectPaint") or Instance.new("RemoteEvent")
    remote.Name = "SelectPaint"; remote.Parent = remotes
    local last = {}
    local function setup(player)
        player:SetAttribute("CarPaintIndex", 1)
        player:SetAttribute("CarPaint",palette[1].Color)
    end
    for _, player in ipairs(Players:GetPlayers()) do setup(player) end
    Players.PlayerAdded:Connect(setup)
    Players.PlayerRemoving:Connect(function(player) last[player] = nil end)
    remote.OnServerEvent:Connect(function(player,index)
        if typeof(index) ~= "number" or index ~= index or index%1 ~= 0 or not palette[index] then return end
        local now = os.clock()
        if now-(last[player] or -math.huge) < 0.15 then return end
        last[player] = now
        player:SetAttribute("CarPaintIndex",index)
        player:SetAttribute("CarPaint",palette[index].Color)
    end)
end
return Service
