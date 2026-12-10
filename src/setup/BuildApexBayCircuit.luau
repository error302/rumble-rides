--!strict
-- Project Rumble Rides — Apex Bay Circuit (Solara Coast)
-- Reference Board 2: 5.8 km, 18 Turns, 2 DRS Zones, Coastal elevation changes & cliffside sweeps.

assert(not game:GetService("RunService"):IsRunning(), "Edit mode only")

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TrackDefs = require(ReplicatedStorage.RumbleRides.TrackDefinitions)
local trackConfig = TrackDefs.Circuits.ApexBay

local origin = Vector3.new(8000, 25, 0)

-- 18 Turn control points derived from the official Solara Coast map blueprint
local controls = {
    -- Sector 1: Solara Boulevard & Beachside Sweep (Turns 1 - 4)
    {-600, 0, -400},   -- Turn 18 Exit / Main Straight (DRS Zone 1)
    {-300, 0, -400},   -- Start / Finish Gantry
    {100,  0, -400},   -- Turn 1: Medium Right Entry
    {350,  2, -350},   -- Turn 2: High-Speed Chicane
    {550,  4, -260},   -- Turn 3: Chicane Exit
    {680,  8, -120},   -- Turn 4: Coastal Left Sweeper

    -- Sector 2: The Cliffside Ascent & Summit Switchbacks (Turns 5 - 10)
    {720,  18, 50},    -- Turn 5: Heavy Braking Hairpin Entry
    {620,  32, 180},   -- Turn 6: Climbing S-Bend Left
    {500,  48, 280},   -- Turn 7: Climbing S-Bend Right
    {340,  62, 380},   -- Turn 8: Blind Crest Left at Summit Overlook
    {150,  55, 420},   -- Turn 9: Fast Downhill Sweeper
    {-50,  45, 360},   -- Turn 10: Technical Rock-Cut Chicane

    -- Sector 3: DRS Zone 2 Cliffside Straight & Harbor Descent (Turns 11 - 18)
    {-220, 36, 260},   -- Turn 11: Turn onto Cliffside Straight (DRS Zone 2 Entry)
    {-450, 28, 120},   -- Turn 12: High-Speed Kink (DRS Active)
    {-620, 16, -10},   -- Turn 13: Heavy Braking Right Hairpin Entry
    {-580, 8,  -140},  -- Turn 14: Sharp Left Descent toward Marina
    {-480, 2,  -240},  -- Turn 15: Marina S-Curve
    {-520, 0,  -340},  -- Turn 16 & 17: Sweeping Marina Carousel Entry
}

local points: { Vector3 } = {}
for _, p in ipairs(controls) do
    table.insert(points, Vector3.new(p[1], p[2], p[3]) + origin)
end

local function point(i: number): Vector3
    return points[(i - 1) % #points + 1]
end

local function catmullRom(i: number, t: number): Vector3
    local p0, p1, p2, p3 = point(i - 1), point(i), point(i + 1), point(i + 2)
    return 0.5 * (
        (2 * p1) +
        (-p0 + p2) * t +
        (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t +
        (-p0 + 3 * p1 - 3 * p2 + p3) * t * t * t
    )
end

-- Generate smooth interpolated road samples
local samples: { Vector3 } = {}
for i = 1, #points do
    local dist = (point(i + 1) - point(i)).Magnitude
    local steps = math.max(12, math.ceil(dist / 9))
    for j = 0, steps - 1 do
        table.insert(samples, catmullRom(i, j / steps))
    end
end

-- Container model
local existing = Workspace:FindFirstChild("ApexBayCircuit")
if existing then existing:Destroy() end

local model = Instance.new("Model")
model.Name = "ApexBayCircuit"
model:SetAttribute("CircuitId", "ApexBay")
model:SetAttribute("CircuitName", "Apex Bay Circuit")
model:SetAttribute("Region", "Solara Coast")
model:SetAttribute("Biome", "Coastal")
model:SetAttribute("Turns", 18)
model:SetAttribute("DrsZones", 2)
model:SetAttribute("TotalCheckpoints", 18)

local trackFolder = Instance.new("Folder")
trackFolder.Name = "Track"
trackFolder.Parent = model

local detailFolder = Instance.new("Folder")
detailFolder.Name = "Trackside"
detailFolder.Parent = model

local checkpointFolder = Instance.new("Folder")
checkpointFolder.Name = "Checkpoints"
checkpointFolder.Parent = model

local gridFolder = Instance.new("Folder")
gridFolder.Name = "StartingGrid"
gridFolder.Parent = model

local function makePart(name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, parent: Instance, collision: boolean): Part
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.CFrame = cf
    p.Color = color
    p.Material = material
    p.Anchored = true
    p.CanCollide = collision
    p.CanTouch = false
    p.CanQuery = collision
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = parent
    return p
end

-- Construct the physical road and curbs
local totalLength = 0
local maxGrade = 0
local roadWidth = 44 -- Broad GP-spec width

for i, a in ipairs(samples) do
    local b = samples[i % #samples + 1]
    local delta = b - a
    local segLen = delta.Magnitude
    totalLength += segLen
    local cf = CFrame.lookAt((a + b) / 2, b)
    
    local grade = math.abs(delta.Y) / math.max(0.01, Vector3.new(delta.X, 0, delta.Z).Magnitude)
    if grade > maxGrade then maxGrade = grade end

    -- Asphalt road deck
    local road = makePart("Road_" .. i, Vector3.new(roadWidth, 2.2, segLen + 1.2), cf, Color3.fromRGB(50, 52, 56), Enum.Material.Asphalt, trackFolder, true)
    road:SetAttribute("RouteIndex", i)

    -- Left and Right curbs & Armco barriers
    for _, side in ipairs({ -1, 1 }) do
        -- White boundary line
        makePart("BoundaryLine", Vector3.new(0.3, 0.05, segLen + 1.2), cf * CFrame.new(side * (roadWidth / 2 - 1), 1.12, 0), Color3.fromRGB(240, 242, 245), Enum.Material.SmoothPlastic, detailFolder, false)
        
        -- FIA Rumble Curbing (Red & White alternating)
        local curbColor = (math.floor(i / 3) % 2 == 0) and Color3.fromRGB(220, 35, 35) or Color3.fromRGB(245, 245, 245)
        makePart("FIA_Curb", Vector3.new(3.5, 0.35, segLen + 1.2), cf * CFrame.new(side * (roadWidth / 2 + 1.7), 1.15, 0), curbColor, Enum.Material.Concrete, detailFolder, true)

        -- Gravel / Pebble Runoff
        makePart("Runoff", Vector3.new(16, 0.6, segLen + 1.2), cf * CFrame.new(side * (roadWidth / 2 + 11), 0.7, 0), Color3.fromRGB(165, 155, 135), Enum.Material.Sand, detailFolder, true)

        -- Dual-tier galvanized metal barrier
        for tier = 0, 1 do
            makePart("ArmcoBarrier", Vector3.new(0.4, 0.75, segLen + 1.2), cf * CFrame.new(side * (roadWidth / 2 + 20), 2.2 + tier * 0.9, 0), Color3.fromRGB(150, 155, 160), Enum.Material.Metal, detailFolder, true)
        end
    end
end

-- 18 Checkpoints spanning the 18 turns
local numCPs = 18
for k = 1, numCPs do
    local idx = math.floor((k - 1) * #samples / numCPs) + 1
    local a = samples[idx]
    local b = samples[idx % #samples + 1]
    local cpCF = CFrame.lookAt(a + Vector3.new(0, 8, 0), b + Vector3.new(0, 8, 0))
    
    local cp = makePart("Checkpoint_" .. k, Vector3.new(roadWidth + 4, 16, 2), cpCF, Color3.fromRGB(0, 200, 255), Enum.Material.SmoothPlastic, checkpointFolder, false)
    cp.Transparency = 0.88
    cp:SetAttribute("Index", k)
    cp:SetAttribute("RouteIndex", idx)
end

-- Start / Finish Archway Gantry (at Checkpoint 1)
local sfIdx = 1
local sfA = samples[sfIdx]
local sfB = samples[sfIdx % #samples + 1]
local sfCF = CFrame.lookAt(sfA + Vector3.new(0, 14, 0), sfB + Vector3.new(0, 14, 0))

local gantryBeam = makePart("GantryBeam", Vector3.new(roadWidth + 12, 3.5, 6), sfCF, Color3.fromRGB(24, 28, 36), Enum.Material.Metal, detailFolder, false)
local gantrySign = makePart("GantryBanner", Vector3.new(roadWidth, 2.5, 0.4), sfCF * CFrame.new(0, 0, 3.1), Color3.fromRGB(15, 18, 24), Enum.Material.SmoothPlastic, detailFolder, false)

local gantryPillarL = makePart("GantryPillarL", Vector3.new(3.5, 28, 6), sfCF * CFrame.new(-(roadWidth / 2 + 5), -8, 0), Color3.fromRGB(35, 40, 50), Enum.Material.Metal, detailFolder, true)
local gantryPillarR = makePart("GantryPillarR", Vector3.new(3.5, 28, 6), sfCF * CFrame.new((roadWidth / 2 + 5), -8, 0), Color3.fromRGB(35, 40, 50), Enum.Material.Metal, detailFolder, true)

-- SurfaceGui on Start/Finish Gantry
local gantryGui = Instance.new("SurfaceGui")
gantryGui.Name = "BannerGui"
gantryGui.Face = Enum.NormalId.Back
gantryGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
gantryGui.PixelsPerStud = 50
gantryGui.Parent = gantrySign

local gantryFrame = Instance.new("Frame")
gantryFrame.Size = UDim2.fromScale(1, 1)
gantryFrame.BackgroundColor3 = Color3.fromRGB(12, 15, 20)
gantryFrame.BorderSizePixel = 0
gantryFrame.Parent = gantryGui

local gantryTitle = Instance.new("TextLabel")
gantryTitle.Size = UDim2.fromScale(1, 1)
gantryTitle.Text = "APEX BAY CIRCUIT  ·  SOLARA COAST"
gantryTitle.Font = Enum.Font.GothamBlack
gantryTitle.TextSize = 28
gantryTitle.TextColor3 = Color3.fromRGB(255, 175, 30)
gantryTitle.BackgroundTransparency = 1
gantryTitle.Parent = gantryFrame

-- 8 Staggered Starting Grid Slots behind Start/Finish
for slot = 1, 8 do
    local backIdx = ((sfIdx - 6 - (slot * 3) - 1) % #samples) + 1
    local pA = samples[backIdx]
    local pB = samples[backIdx % #samples + 1]
    local slotCF = CFrame.lookAt(pA + Vector3.new(0, 1.2, 0), pB + Vector3.new(0, 1.2, 0))
    local laneOffset = (slot % 2 == 1) and -9 or 9
    
    local gridMarker = makePart("GridSlot_" .. slot, Vector3.new(8, 0.1, 14), slotCF * CFrame.new(laneOffset, 0, 0), Color3.fromRGB(240, 240, 240), Enum.Material.SmoothPlastic, gridFolder, false)
    gridMarker.Transparency = 0.4
    gridMarker:SetAttribute("SlotIndex", slot)
end

-- 2 DRS Activation Gantries
local drs1Idx = math.floor(#samples * 0.05) -- Solara Main Straight
local drs2Idx = math.floor(#samples * 0.68) -- Cliffside Straight

for zNum, dIdx in ipairs({ {1, drs1Idx}, {2, drs2Idx} }) do
    local dA = samples[dIdx[2]]
    local dB = samples[dIdx[2] % #samples + 1]
    local dCF = CFrame.lookAt(dA + Vector3.new(0, 12, 0), dB + Vector3.new(0, 12, 0))
    local dBeam = makePart("DRS_Gantry_" .. dIdx[1], Vector3.new(roadWidth + 8, 2, 4), dCF, Color3.fromRGB(20, 25, 32), Enum.Material.Metal, detailFolder, false)
    dBeam:SetAttribute("DRS_Zone", dIdx[1])
end

model.Parent = Workspace

-- Verification surface raycast audit
local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Include
ray.FilterDescendantsInstances = { trackFolder }

local misses = 0
local probes = 0

for _, p in ipairs(trackFolder:GetChildren()) do
    if p:IsA("Part") then
        for _, x in ipairs({ -16, 0, 16 }) do
            for _, z in ipairs({ -0.35, 0, 0.35 }) do
                local q = p.CFrame:PointToWorldSpace(Vector3.new(x, 0, p.Size.Z * z))
                probes += 1
                if not Workspace:Raycast(q + Vector3.yAxis * 15, Vector3.yAxis * -30, ray) then
                    misses += 1
                end
            end
        end
    end
end

model:SetAttribute("SurfaceProbesCount", probes)
model:SetAttribute("SurfaceProbeMisses", misses)
model:SetAttribute("LengthStuds", totalLength)
model:SetAttribute("MaxGrade", maxGrade)

print(string.format("🏁 Apex Bay Circuit built: %d segments, %.1f studs, 18 checkpoints, %d surface probes (%d misses).", #samples, totalLength, probes, misses))
return {
    CircuitId = "ApexBay",
    Segments = #samples,
    LengthStuds = totalLength,
    MaxGrade = maxGrade,
    Probes = probes,
    Misses = misses,
    Status = "Apex Bay Circuit Geometry and Trackside built successfully"
}
