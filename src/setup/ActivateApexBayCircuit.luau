--!strict
-- Project Rumble Rides — Reversible activation of Apex Bay Circuit (Solara Coast)
-- Reference Board 2: 5.8 km, 18 Turns, 2 DRS Zones, coastal elevation profile.

assert(not game:GetService("RunService"):IsRunning(), "Edit mode only")

local Workspace = game:GetService("Workspace")
local ServerStorage = game:GetService("ServerStorage")

local oldWorld = Workspace:FindFirstChild("RumbleRidesWorld")
if oldWorld and oldWorld:GetAttribute("TrackName") == "Apex Bay Circuit" then
    return "Apex Bay Circuit is already active."
end

local draft = Workspace:FindFirstChild("ApexBayCircuit")
if not draft then
    local buildApex = require(script.Parent.BuildApexBayCircuit)
    draft = assert(Workspace:FindFirstChild("ApexBayCircuit"), "Failed to generate Apex Bay Circuit draft")
end

local w = draft:Clone()
w.Name = "ApexBayPending"
w.Parent = Workspace

local roads = w.Track:GetChildren()
table.sort(roads, function(a, b)
    return a:GetAttribute("RouteIndex") < b:GetAttribute("RouteIndex")
end)

local startIndex = 1
local cpFolder = w.Checkpoints

for _, p in ipairs(cpFolder:GetChildren()) do
    p.Transparency = 1
    p.CanTouch = true
    p.CanQuery = false
    p.CanCollide = false
end

-- Wire starting grid slots into SpawnPoints folder for VehicleSpawnerService
local spawnFolder = Instance.new("Folder")
spawnFolder.Name = "SpawnPoints"
spawnFolder.Parent = w

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = { w.Track }

for slot = 1, 8 do
    local rIdx = ((startIndex - 6 - (slot * 3) - 1) % #roads) + 1
    local r = roads[rIdx]
    local offsetLane = (slot % 2 == 1) and -9 or 9
    local pos = r.CFrame:PointToWorldSpace(Vector3.new(offsetLane, 12, 0))
    local hit = Workspace:Raycast(pos, Vector3.new(0, -30, 0), params)
    
    local slotPart = Instance.new("Part")
    slotPart.Name = "GridSlot_" .. slot
    slotPart.Size = Vector3.new(1, 1, 1)
    slotPart.Anchored = true
    slotPart.Transparency = 1
    slotPart.CanCollide = false
    slotPart.CanQuery = false
    slotPart.CanTouch = false
    
    local groundY = hit and (hit.Position.Y + 0.6) or pos.Y
    local center = Vector3.new(pos.X, groundY, pos.Z)
    slotPart.CFrame = CFrame.lookAt(center, center + r.CFrame.LookVector)
    slotPart.Parent = spawnFolder
end

-- Dedicated vehicle storage folder
local vehicles = Instance.new("Folder")
vehicles.Name = "Vehicles"
vehicles.Parent = w

-- Paddock spawn location for joining drivers
local paddockSpawn = Instance.new("SpawnLocation")
paddockSpawn.Name = "PaddockSpawn"
paddockSpawn.Size = Vector3.new(30, 1.2, 30)
paddockSpawn.CFrame = CFrame.new(7400, 26, -420)
paddockSpawn.Anchored = true
paddockSpawn.Neutral = true
paddockSpawn.Duration = 0
paddockSpawn.Material = Enum.Material.Asphalt
paddockSpawn.Color = Color3.fromRGB(55, 60, 68)
paddockSpawn.Parent = w

-- Clone boost pads / crates if present from old world
if oldWorld then
    for _, name in ipairs({ "BoostPads", "RumbleCrates" }) do
        local oldFolder = oldWorld:FindFirstChild(name)
        if oldFolder then
            local newFolder = oldFolder:Clone()
            newFolder.Parent = w
            local list = newFolder:GetChildren()
            for i, item in ipairs(list) do
                if item:IsA("BasePart") then
                    local targetRoad = roads[(startIndex + math.floor(i * #roads / (#list + 1))) % #roads + 1]
                    item.CFrame = targetRoad.CFrame * CFrame.new(0, 1 + item.Size.Y / 2, 0)
                end
            end
        end
    end
end

-- Set World Attributes
w:SetAttribute("TrackName", "Apex Bay Circuit")
w:SetAttribute("Region", "Solara Coast")
w:SetAttribute("Biome", "Coastal")
w:SetAttribute("TotalCheckpoints", 18)
w:SetAttribute("Turns", 18)
w:SetAttribute("DrsZones", 2)
w:SetAttribute("DistanceKm", 5.8)
w:SetAttribute("MenuCameraPosition", roads[startIndex].Position + Vector3.new(45, 24, 60))
w:SetAttribute("MenuFocusPoint", roads[startIndex].Position)

-- Reversible backup of previous world
local timestamp = os.time()
local backup = Instance.new("Folder")
backup.Name = "WorldBackup_BeforeApexBay_" .. timestamp
backup.Parent = ServerStorage

if oldWorld then
    oldWorld.Name = "PreviousWorld"
    oldWorld.Parent = backup
end
draft.Parent = backup

w.Name = "RumbleRidesWorld"

print(string.format("🏎️ Activated Apex Bay Circuit (Solara Coast): 18 Checkpoints, 8 Grid slots, backed up previous world to %s.", backup.Name))
return {
    Backup = backup.Name,
    GridSlots = 8,
    Checkpoints = 18,
    TrackName = "Apex Bay Circuit",
    Region = "Solara Coast"
}
