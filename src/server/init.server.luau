--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local ServerStorage = game:GetService("ServerStorage")
local Lighting = game:GetService("Lighting")

-- 🏎️ APEX COAST AUTOMATIC ENVIRONMENT & GRAPHICS INITIALIZATION
-- 1. Suppress Roblox procedural 3D grass decoration (stops grass blades piercing road surfaces)
-- Road underlay is authored as Ground by BuildWoodlandLandscape.
-- Terrain decoration is an editor setting, not a runtime dependency.

-- 2. Apply Premium Motorsport Lighting Stack & Atmospheric Stack (Sunset Golden Hour)
-- Configure the renderer in Studio; runtime scripts must not set it.
Lighting.ClockTime = 16.7
Lighting.Brightness = 2.4
Lighting.ExposureCompensation = 0.08
Lighting.ShadowSoftness = 0.12
Lighting.GlobalShadows = true
Lighting.Ambient = Color3.fromRGB(70, 80, 95)
Lighting.OutdoorAmbient = Color3.fromRGB(110, 122, 138)
Lighting.EnvironmentDiffuseScale = 0.75
Lighting.EnvironmentSpecularScale = 0.95

local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
atmosphere.Name = "Atmosphere"
atmosphere.Density = 0.20
atmosphere.Offset = 0.10
atmosphere.Haze = 0.55
atmosphere.Glare = 0.32
atmosphere.Color = Color3.fromRGB(205, 222, 242)
atmosphere.Decay = Color3.fromRGB(120, 140, 172)
atmosphere.Parent = Lighting

local grade = Lighting:FindFirstChild("ColorGrade") or Instance.new("ColorCorrectionEffect")
grade.Name = "ColorGrade"
grade.Contrast = 0.16
grade.Saturation = 0.05
grade.TintColor = Color3.fromRGB(254, 251, 246)
grade.Enabled = true
grade.Parent = Lighting

local bloom = Lighting:FindFirstChild("Bloom") or Instance.new("BloomEffect")
bloom.Name = "Bloom"
bloom.Intensity = 0.45
bloom.Size = 18
bloom.Threshold = 1.22
bloom.Enabled = true
bloom.Parent = Lighting

local sunRays = Lighting:FindFirstChild("SunRays") or Instance.new("SunRaysEffect")
sunRays.Name = "SunRays"
sunRays.Intensity = 0.08
sunRays.Spread = 0.65
sunRays.Enabled = true
sunRays.Parent = Lighting

-- Archived track copies must not collide with racers or act as extra spawn points.
-- Preserve them outside Workspace for this server session.
local world = (Workspace:FindFirstChild("RumbleRidesWorld") or Workspace:WaitForChild("ApexCoastWorld", 10))
assert(world, "Build a Apex Coast track before starting the server")

-- Preserve authored grass, runoff, and foliage materials; repair road underlay in edit mode.
local archivedTracks = world:FindFirstChild("TrackSets")
if archivedTracks then archivedTracks.Parent = ServerStorage end
local existingVehicles = world:FindFirstChild("Vehicles")
local displayPrototype = existingVehicles and existingVehicles:FindFirstChild("RR_Prototype01")
if displayPrototype then displayPrototype.Parent = ServerStorage end

local ApexCoastShared = (ReplicatedStorage:FindFirstChild("RumbleRides") or ReplicatedStorage:WaitForChild("ApexCoast"))
-- Publish a compact full circuit outline so streaming cannot truncate the HUD map.
local oldRoute = ApexCoastShared:FindFirstChild("CircuitRoute")
if oldRoute then oldRoute:Destroy() end
local route = Instance.new("Folder")
route.Name = "CircuitRoute"
route:SetAttribute("DisplayName", world:GetAttribute("TrackName") or world:GetAttribute("DisplayName") or "RUMBLE RIDES CIRCUIT")
route:SetAttribute("LengthStuds",world:GetAttribute("RouteLengthStuds") or 0)
local roads = {}
local track = world:FindFirstChild("Track")
if track then
    for _,part in ipairs(track:GetChildren()) do
        if part:IsA("BasePart") and part.Name:match("^Road_?%d+$") then table.insert(roads,part) end
    end
end
table.sort(roads,function(a,b) return tonumber(a.Name:match("%d+")) < tonumber(b.Name:match("%d+")) end)
local step = math.max(1,math.ceil(#roads/320))
for i=1,#roads,step do
    local point=Instance.new("Vector3Value")
    point.Name=tostring(i); point.Value=roads[i].Position; point.Parent=route
end
route.Parent=ApexCoastShared

local RemotesFolder = ApexCoastShared:FindFirstChild("Remotes") :: Folder?
if not RemotesFolder then
    RemotesFolder = Instance.new("Folder")
    RemotesFolder.Name = "Remotes"
    RemotesFolder.Parent = ApexCoastShared
end
local Config = require(ApexCoastShared:WaitForChild("Config") :: any)


-- Helper to ensure remote exists
local function ensureRemote(name: string, isFunction: boolean?): Instance
    local existing = RemotesFolder:FindFirstChild(name)
    if not existing then
        local remote = Instance.new(isFunction and "RemoteFunction" or "RemoteEvent")
        remote.Name = name
        remote.Parent = RemotesFolder
        return remote
    end
    return existing
end

-- Create required RemoteEvents
ensureRemote("RaceStateChanged")
ensureRemote("CountdownTick")
ensureRemote("ProgressUpdated")
ensureRemote("RaceFinished")
local worldEventRemote = ensureRemote("WorldEventChanged") :: RemoteEvent
local joinRaceRemote = ensureRemote("JoinRace") :: RemoteEvent
local joinStatusRemote = ensureRemote("JoinStatus") :: RemoteEvent
local returnGarageRemote = ensureRemote("ReturnToGarage") :: RemoteEvent
local returnGarageStatus = ensureRemote("ReturnToGarageStatus") :: RemoteEvent

-- Universal Service Loader (supports both Rojo and MasterInstaller hierarchies)
local function getService(name: string): any
    local found = script:FindFirstChild(name)
        or (script.Parent and script.Parent:FindFirstChild(name))
        or (script.Parent and script.Parent:FindFirstChild("Services") and script.Parent.Services:FindFirstChild(name))
        or (script:FindFirstChild("Services") and script.Services:FindFirstChild(name))
    
    if found and found:IsA("ModuleScript") then
        return require(found)
    end
    
    local services = script.Parent:WaitForChild("Services", 5)
    if services then
        local mod = services:WaitForChild(name, 5)
        if mod and mod:IsA("ModuleScript") then
            return require(mod)
        end
    end
    error("🏎️ [Apex Coast Server]: Could not find service module: " .. name)
end

local RaceManager = getService("RaceManager")
local VehicleSpawnerService = getService("VehicleSpawnerService")
local VoiceChatManager = getService("VoiceChatManager")

-- Initialize core multiplayer services
VehicleSpawnerService.Init()
getService("PaintService").Init(RemotesFolder)
local CareerService=getService("CareerService")
CareerService.Init(RemotesFolder)
RaceManager.Init(RemotesFolder, function(state, racers, roundId)
    if state == Config.RACE_STATES.COUNTDOWN then
        VehicleSpawnerService.ResetGrid(racers)
        VehicleSpawnerService.SetVehiclesFrozen(true)
    elseif state == Config.RACE_STATES.RACING or state == Config.RACE_STATES.WAITING then
        VehicleSpawnerService.SetVehiclesFrozen(false)
    end
end, CareerService.AwardFinish)
VoiceChatManager.Init()

-- Multiplayer vehicle spawning & seat assignment for all joining racers
local function onPlayerAdded(player: Player)
    player:SetAttribute("RaceReady", false)
    player.CharacterAdded:Connect(function(character)
        task.wait(0.5)
        if player:GetAttribute("RaceReady") then
            VehicleSpawnerService.SpawnVehicleForPlayer(player, character)
        end
    end)
end

for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(onPlayerAdded, player)
end
Players.PlayerAdded:Connect(onPlayerAdded)

local joining: { [Player]: boolean } = {}
joinRaceRemote.OnServerEvent:Connect(function(player)
    if joining[player] then return end
    if player:GetAttribute("RaceReady") then joinStatusRemote:FireClient(player, true); return end
    local state=RaceManager.GetState()
    if state~=Config.RACE_STATES.WAITING and state~=Config.RACE_STATES.FINISHED then
        joinStatusRemote:FireClient(player,false,"A race is in progress. Join when the session finishes.")
        return
    end
    joining[player] = true
    local ok, car = pcall(VehicleSpawnerService.SpawnVehicleForPlayer, player, player.Character)
    joining[player] = nil
    if player.Parent ~= Players then return end
    if ok and car then
        local stateAfterSpawn=RaceManager.GetState()
        if stateAfterSpawn~=Config.RACE_STATES.WAITING and stateAfterSpawn~=Config.RACE_STATES.FINISHED then
            VehicleSpawnerService.ReturnToPaddock(player)
            joinStatusRemote:FireClient(player,false,"The grid closed while your car was preparing. Join the next session.")
            return
        end
        player:SetAttribute("RaceReady", true)
        joinStatusRemote:FireClient(player, true)
        if RaceManager.GetState()==Config.RACE_STATES.FINISHED then task.spawn(RaceManager.StartCountdown) end
    else
        joinStatusRemote:FireClient(player, false, "Your car is not ready yet. Please try again.")
        if not ok then warn("[Apex Coast] Join failed: " .. tostring(car)) end
    end
end)
returnGarageRemote.OnServerEvent:Connect(function(player)
    if joining[player] then returnGarageStatus:FireClient(player,false,"Your car is still preparing. Try again shortly.");return end
    player:SetAttribute("RaceReady",false)
    local result=RaceManager.Withdraw(player)
    VehicleSpawnerService.ReturnToPaddock(player)
    returnGarageStatus:FireClient(player,true,result)
end)
Players.PlayerRemoving:Connect(function(player) joining[player] = nil end)

-- Auto start race cycle when players are present
task.spawn(function()
    task.wait(4)
    while true do
        if #Players:GetPlayers() > 0 and RaceManager.GetState() == Config.RACE_STATES.WAITING then
            RaceManager.StartCountdown()
        end
        task.wait(1)
    end
end)

print("🏁 [Apex Coast Server]: Motorsport engine initialized")
