--!strict
--[[
    RUN THIS IN ROBLOX STUDIO COMMAND BAR (View -> Command Bar)
    Instantly builds the complete Rumble Rides V0.1 Greybox Test World!
]]

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")
local StarterPlayerScripts = StarterPlayer:WaitForChild("StarterPlayerScripts")

local function getOrCreate(parent: Instance, name: string, className: string): Instance
    local obj = parent:FindFirstChild(name)
    if not obj then
        obj = Instance.new(className)
        obj.Name = name
        obj.Parent = parent
    end
    return obj
end

-- 1. Setup Architecture Folders
local rsRoot = getOrCreate(ReplicatedStorage, "RumbleRides", "Folder")
getOrCreate(rsRoot, "Config", "Folder")
getOrCreate(rsRoot, "Shared", "Folder")
getOrCreate(rsRoot, "Remotes", "Folder")

local sssRoot = getOrCreate(ServerScriptService, "RumbleRidesServer", "Folder")
getOrCreate(sssRoot, "Services", "Folder")

local clientRoot = getOrCreate(StarterPlayerScripts, "RumbleRidesClient", "Folder")

local world = getOrCreate(Workspace, "RumbleRidesWorld", "Folder")
local trackFolder = getOrCreate(world, "Track", "Folder")
local vehiclesFolder = getOrCreate(world, "Vehicles", "Folder")
local checkpointsFolder = getOrCreate(world, "Checkpoints", "Folder")
local boostPadsFolder = getOrCreate(world, "BoostPads", "Folder")
local cratesFolder = getOrCreate(world, "RumbleCrates", "Folder")

trackFolder:ClearAllChildren()
checkpointsFolder:ClearAllChildren()
boostPadsFolder:ClearAllChildren()
cratesFolder:ClearAllChildren()

-- 2. Build Modern PBR Track Geometry
local roadColor = Color3.fromRGB(42, 44, 48)
local curbRed = Color3.fromRGB(218, 38, 38)
local curbWhite = Color3.fromRGB(245, 248, 252)
local armcoColor = Color3.fromRGB(130, 138, 146)

local segmentIndex = 0
local function makeRoadSegment(cframe: CFrame, size: Vector3, name: string): Part
    segmentIndex += 1
    local road = Instance.new("Part")
    road.Name = name or ("Road_" .. segmentIndex)
    road.Size = size
    road.CFrame = cframe
    road.Anchored = true
    road.Material = Enum.Material.Asphalt
    road.Color = roadColor
    road.TopSurface = Enum.SurfaceType.Smooth
    road.Parent = trackFolder

    -- Center dashed line
    local centerLine = Instance.new("Part")
    centerLine.Name = "CenterLine"
    centerLine.Size = Vector3.new(0.35, 0.05, size.Z * 0.7)
    centerLine.CFrame = cframe * CFrame.new(0, size.Y / 2 + 0.025, 0)
    centerLine.Anchored = true
    centerLine.CanCollide = false
    centerLine.Material = Enum.Material.SmoothPlastic
    centerLine.Color = curbWhite
    centerLine.Parent = trackFolder

    -- 3D Apex Rumble Kerbs & Armco Crash Barriers
    for _, side in ipairs({-1, 1}) do
        -- White Edge Line
        local edge = Instance.new("Part")
        edge.Name = "EdgePaint"
        edge.Size = Vector3.new(0.25, 0.05, size.Z)
        edge.CFrame = cframe * CFrame.new(side * (size.X / 2 - 0.5), size.Y / 2 + 0.025, 0)
        edge.Anchored = true
        edge.CanCollide = false
        edge.Material = Enum.Material.SmoothPlastic
        edge.Color = curbWhite
        edge.Parent = trackFolder

        -- 3D Apex Rumble Kerb
        local curb = Instance.new("Part")
        curb.Name = "Curb"
        curb.Size = Vector3.new(2.4, 0.28, size.Z)
        curb.CFrame = cframe * CFrame.new(side * (size.X / 2 + 1.2), size.Y / 2 + 0.14, 0)
        curb.Anchored = true
        curb.Material = Enum.Material.Concrete
        curb.Color = (segmentIndex % 2 == 0) and curbRed or curbWhite
        curb.Parent = trackFolder

        -- Armco Crash Barrier
        local barrier = Instance.new("Part")
        barrier.Name = "Barrier"
        barrier.Size = Vector3.new(0.4, 3.2, size.Z)
        barrier.CFrame = cframe * CFrame.new(side * (size.X / 2 + 3.5), 1.6, 0)
        barrier.Anchored = true
        barrier.Material = Enum.Material.Metal
        barrier.Color = armcoColor
        barrier.Parent = trackFolder
    end
    return road
end

-- Start/Finish Straight (36 studs wide - fits 8 cars)
makeRoadSegment(CFrame.new(0, 2, 0), Vector3.new(36, 2, 220), "StartFinishStraight")

-- Start/Finish Arch
local archL = Instance.new("Part")
archL.Size = Vector3.new(4, 24, 4)
archL.Position = Vector3.new(-19, 12, -60)
archL.Anchored = true
archL.Color = Color3.fromRGB(20, 20, 20)
archL.Parent = trackFolder

local archR = archL:Clone()
archR.Position = Vector3.new(19, 12, -60)
archR.Parent = trackFolder

local archTop = Instance.new("Part")
archTop.Size = Vector3.new(42, 6, 4)
archTop.Position = Vector3.new(0, 24, -60)
archTop.Anchored = true
archTop.Color = Color3.fromRGB(255, 215, 0)
archTop.Material = Enum.Material.Neon
archTop.Parent = trackFolder

-- Turn 1 & 2: High speed sweeping curve
makeRoadSegment(CFrame.new(45, 2, 130) * CFrame.Angles(0, math.rad(-45), 0), Vector3.new(36, 2, 100), "Turn1_Sweep")
makeRoadSegment(CFrame.new(115, 2, 165) * CFrame.Angles(0, math.rad(-90), 0), Vector3.new(36, 2, 120), "Turn2_Flat")

-- Elevation Jump Ramp
local ramp = Instance.new("Part")
ramp.Name = "RampJump"
ramp.Size = Vector3.new(36, 4, 80)
ramp.CFrame = CFrame.new(205, 8, 165) * CFrame.Angles(0, math.rad(-90), math.rad(9))
ramp.Anchored = true
ramp.Material = Enum.Material.Concrete
ramp.Color = Color3.fromRGB(75, 75, 85)
ramp.Parent = trackFolder

-- Jump Landing Pad
makeRoadSegment(CFrame.new(310, 2, 165) * CFrame.Angles(0, math.rad(-90), 0), Vector3.new(36, 2, 110), "LandingStraight")

-- Hairpin Turn (Tight drifting zone)
makeRoadSegment(CFrame.new(385, 2, 115) * CFrame.Angles(0, math.rad(-145), 0), Vector3.new(36, 2, 100), "Hairpin_Entry")
makeRoadSegment(CFrame.new(385, 2, 25) * CFrame.Angles(0, math.rad(-180), 0), Vector3.new(36, 2, 120), "Hairpin_Apex")

-- Chicane & Back Straight
makeRoadSegment(CFrame.new(280, 2, -45) * CFrame.Angles(0, math.rad(135), 0), Vector3.new(36, 2, 110), "Chicane_S")
makeRoadSegment(CFrame.new(150, 2, -65) * CFrame.Angles(0, math.rad(90), 0), Vector3.new(36, 2, 180), "BackStraight")

-- Final Return Turn
makeRoadSegment(CFrame.new(25, 2, -65) * CFrame.Angles(0, math.rad(45), 0), Vector3.new(36, 2, 100), "FinalTurn")

-- 3. Checkpoints (Numbered 1 to 5)
local checkpointData = {
    {pos = Vector3.new(0, 10, -60), num = 1, name = "CP1_StartFinish"},
    {pos = Vector3.new(115, 10, 165), num = 2, name = "CP2_PreJump"},
    {pos = Vector3.new(310, 10, 165), num = 3, name = "CP3_PostJump"},
    {pos = Vector3.new(385, 10, 25), num = 4, name = "CP4_Hairpin"},
    {pos = Vector3.new(150, 10, -65), num = 5, name = "CP5_BackStraight"}
}

for _, cp in ipairs(checkpointData) do
    local part = Instance.new("Part")
    part.Name = "Checkpoint_" .. cp.num
    part.Size = Vector3.new(42, 18, 4)
    part.Position = cp.pos
    part.Anchored = true
    part.CanCollide = false
    part.Transparency = 0.75
    part.Color = (cp.num == 1) and Color3.fromRGB(0, 255, 120) or Color3.fromRGB(255, 210, 0)
    part.Material = Enum.Material.Neon
    part:SetAttribute("Index", cp.num)
    part.Parent = checkpointsFolder
end

-- 4. Boost Pads
local boostCoords = {
    Vector3.new(0, 3.2, 10),
    Vector3.new(160, 6.2, 165),
    Vector3.new(210, 3.2, -65)
}

for i, pos in ipairs(boostCoords) do
    local pad = Instance.new("Part")
    pad.Name = "BoostPad_" .. i
    pad.Size = Vector3.new(16, 0.5, 14)
    pad.Position = pos
    pad.Anchored = true
    pad.Color = Color3.fromRGB(0, 195, 255)
    pad.Material = Enum.Material.Neon
    pad:SetAttribute("BoostMultiplier", 1.7)
    pad:SetAttribute("Duration", 1.4)
    pad.Parent = boostPadsFolder
end

-- 5. Mystery Rumble Crates
local crateCoords = {
    Vector3.new(0, 5, 60),
    Vector3.new(385, 5, 70),
    Vector3.new(100, 5, -65)
}

for i, pos in ipairs(crateCoords) do
    local crate = Instance.new("Part")
    crate.Name = "RumbleCrate_" .. i
    crate.Size = Vector3.new(5, 5, 5)
    crate.Position = pos
    crate.Anchored = true
    crate.CanCollide = false
    crate.Color = Color3.fromRGB(255, 150, 0)
    crate.Material = Enum.Material.Neon
    crate.Parent = cratesFolder

    local glow = Instance.new("Highlight")
    glow.FillColor = Color3.fromRGB(255, 220, 0)
    glow.OutlineColor = Color3.fromRGB(255, 255, 255)
    glow.Parent = crate
end

-- 6. Multiplayer Starting Grid Slots (8 Racers, Staggered 2x4)
local spawnPointsFolder = getOrCreateFolder("SpawnPoints")
for slot = 1, 8 do
    local isLeft = (slot % 2 ~= 0)
    local xPos = isLeft and -7 or 7
    local zPos = -80 - ((slot - 1) * 15)

    local gridSlot = Instance.new("Part")
    gridSlot.Name = "GridSlot_" .. slot
    gridSlot.Size = Vector3.new(10, 0.4, 12)
    gridSlot.Position = Vector3.new(xPos, 3.2, zPos)
    gridSlot.Anchored = true
    gridSlot.CanCollide = false
    gridSlot.Material = Enum.Material.Concrete
    gridSlot.Color = Color3.fromRGB(40, 40, 40)
    gridSlot:SetAttribute("SlotNumber", slot)
    gridSlot.Parent = spawnPointsFolder

    -- Checkered painted grid border lines
    local line = Instance.new("Part")
    line.Name = "GridLine"
    line.Size = Vector3.new(10, 0.45, 1)
    line.Position = Vector3.new(xPos, 3.25, zPos + 5.5)
    line.Anchored = true
    line.CanCollide = false
    line.Material = Enum.Material.Neon
    line.Color = Color3.fromRGB(255, 255, 255)
    line.Parent = gridSlot
end

-- Default Lobby SpawnLocation
local defaultSpawn = Instance.new("SpawnLocation")
defaultSpawn.Name = "LobbySpawn"
defaultSpawn.Size = Vector3.new(14, 1, 14)
defaultSpawn.Position = Vector3.new(0, 3.5, -210)
defaultSpawn.Anchored = true
defaultSpawn.CanCollide = true
defaultSpawn.Neutral = true
defaultSpawn.Material = Enum.Material.Neon
defaultSpawn.Color = Color3.fromRGB(0, 200, 100)
defaultSpawn.Parent = spawnPointsFolder

-- 7. Modern Roblox Future Lighting & Post-Processing Stack
local lighting = game:GetService("Lighting")
lighting.Technology = Enum.Technology.Future
lighting.ClockTime = 16.5
lighting.Brightness = 2.2
lighting.ExposureCompensation = 0.05
lighting.ShadowSoftness = 0.18
lighting.GlobalShadows = true
lighting.Ambient = Color3.fromRGB(75, 85, 100)
lighting.OutdoorAmbient = Color3.fromRGB(115, 126, 142)
lighting.EnvironmentDiffuseScale = 0.65
lighting.EnvironmentSpecularScale = 0.88

local atmosphere = lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
atmosphere.Name = "GrandPrixAtmosphere"
atmosphere.Density = 0.28
atmosphere.Offset = 0.08
atmosphere.Haze = 1.2
atmosphere.Glare = 0.25
atmosphere.Color = Color3.fromRGB(200, 212, 228)
atmosphere.Decay = Color3.fromRGB(115, 132, 155)
atmosphere.Parent = lighting

local grade = lighting:FindFirstChild("GrandPrixGrade") or Instance.new("ColorCorrectionEffect")
grade.Name = "GrandPrixGrade"
grade.Contrast = 0.14
grade.Saturation = 0.06
grade.TintColor = Color3.fromRGB(252, 248, 242)
grade.Enabled = true
grade.Parent = lighting

local bloom = lighting:FindFirstChild("GrandPrixBloom") or Instance.new("BloomEffect")
bloom.Name = "GrandPrixBloom"
bloom.Intensity = 0.65
bloom.Size = 22
bloom.Threshold = 1.15
bloom.Enabled = true
bloom.Parent = lighting

local sunRays = lighting:FindFirstChild("GrandPrixSunRays") or Instance.new("SunRaysEffect")
sunRays.Name = "GrandPrixSunRays"
sunRays.Intensity = 0.12
sunRays.Spread = 0.65
sunRays.Enabled = true
sunRays.Parent = lighting

print("🎉 [Rumble Rides]: Full World, 8-Player Circuit, Checkpoints, Boost Pads, Crates, and Modern Future Lighting Built Successfully!")
