--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local ServerStorage = game:GetService("ServerStorage")
local Lighting = game:GetService("Lighting")

-- 🏎️ APEX COAST AUTOMATIC ENVIRONMENT & GRAPHICS INITIALIZATION
-- 1. Suppress Roblox procedural 3D grass decoration (stops grass blades piercing road surfaces)
Workspace.Terrain.Decoration = false

-- 2. Apply Premium Motorsport Lighting Stack & Atmospheric Stack (Sunset Golden Hour)
Lighting.Technology = Enum.Technology.Future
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
local world = Workspace:WaitForChild("ApexCoastWorld", 10)
assert(world, "Build a Apex Coast track before starting the server")

-- Cleanse any track parts using Grass material to solid asphalt/smooth plastic
for _, desc in ipairs(world:GetDescendants()) do
    if desc:IsA("BasePart") and desc.Material == Enum.Material.Grass then
        desc.Material = Enum.Material.SmoothPlastic
        if desc.Name:find("Runoff") then
            desc.Material = Enum.Material.Pebble
            desc.Color = Color3.fromRGB(145, 138, 125)
        else
            desc.Color = Color3.fromRGB(45, 65, 48)
        end
    end
end

local archivedTracks = world:FindFirstChild("TrackSets")
if archivedTracks then archivedTracks.Parent = ServerStorage end
local existingVehicles = world:FindFirstChild("Vehicles")
local displayPrototype = existingVehicles and existingVehicles:FindFirstChild("RR_Prototype01")
if displayPrototype then displayPrototype.Parent = ServerStorage end

local ApexCoastShared = ReplicatedStorage:WaitForChild("ApexCoast")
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
RaceManager.Init(RemotesFolder, function(state, racers, roundId)
    if state == Config.RACE_STATES.COUNTDOWN then
        VehicleSpawnerService.ResetGrid(racers)
        VehicleSpawnerService.SetVehiclesFrozen(true)
    elseif state == Config.RACE_STATES.RACING or state == Config.RACE_STATES.WAITING then
        VehicleSpawnerService.SetVehiclesFrozen(false)
    end
end)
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
    joining[player] = true
    local ok, car = pcall(VehicleSpawnerService.SpawnVehicleForPlayer, player, player.Character)
    joining[player] = nil
    if player.Parent ~= Players then return end
    if ok and car then
        player:SetAttribute("RaceReady", true)
        joinStatusRemote:FireClient(player, true)
    else
        joinStatusRemote:FireClient(player, false, "Your car is not ready yet. Please try again.")
        if not ok then warn("[Apex Coast] Join failed: " .. tostring(car)) end
    end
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
