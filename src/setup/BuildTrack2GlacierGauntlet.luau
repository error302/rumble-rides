--[[ 
    RUMBLE RIDES - TRACK 2 "GLACIER GAUNTLET" BUILDER + MULTI-TRACK ACTIVATION
    Run in Studio command bar or via Studio MCP execute_luau.

    Multi-track design:
      - Each track lives in RumbleRidesWorld.TrackSets.<SetName> with subfolders
        Track / Checkpoints / BoostPads / RumbleCrates / SpawnPoints.
      - On first run, the current canonical folders are archived to
        TrackSets.Track1_BedrockBlitz so Track 1 is never lost.
      - Activation clones the chosen set's content into the canonical folders
        (world.Checkpoints etc.) that the runtime services already read.
      - Swap tracks by editing ACTIVE below and re-running in EDIT mode
        (server Touched wiring happens at play start, so no service changes needed).
]]

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local ACTIVE = "Track2_GlacierGauntlet" -- track to activate after building

local function getOrCreate(parent: Instance, name: string, className: string): Instance
	local obj = parent:FindFirstChild(name)
	if not obj then
		obj = Instance.new(className)
		obj.Name = name
		obj.Parent = parent
	end
	return obj
end

local world = getOrCreate(Workspace, "RumbleRidesWorld", "Folder")
local trackSets = getOrCreate(world, "TrackSets", "Folder")
getOrCreate(world, "Vehicles", "Folder")

local CANON = { "Track", "Checkpoints", "BoostPads", "RumbleCrates", "SpawnPoints" }

-- =====================================================================
-- 0. MULTI-TRACK ARCHIVE + ACTIVATE
-- =====================================================================
local function archiveCanonical(setName: string)
	local set = getOrCreate(trackSets, setName, "Folder")
	if next(set:GetChildren()) then
		return -- already archived
	end
	local moved = 0
	for _, folderName in ipairs(CANON) do
		local canonFolder = world:FindFirstChild(folderName)
		if canonFolder and #canonFolder:GetChildren() > 0 then
			local copy = Instance.new("Folder")
			copy.Name = folderName
			copy.Parent = set
			for _, child in ipairs(canonFolder:GetChildren()) do
				child:Clone().Parent = copy
				moved += 1
			end
		end
	end
	return moved
end

local function activate(setName: string): string
	local set = trackSets:FindFirstChild(setName)
	if not set then
		return "ACTIVATE FAILED: no set named " .. setName
	end
	for _, folderName in ipairs(CANON) do
		local canonFolder = getOrCreate(world, folderName, "Folder")
		canonFolder:ClearAllChildren()
		local src = set:FindFirstChild(folderName)
		if src then
			for _, child in ipairs(src:GetChildren()) do
				child:Clone().Parent = canonFolder
			end
		end
	end
	return "ACTIVATED " .. setName
end

local archived = archiveCanonical("Track1_BedrockBlitz")

-- =====================================================================
-- 1. BUILD Track2_GlacierGauntlet INTO ITS SET
-- =====================================================================
local set = getOrCreate(trackSets, "Track2_GlacierGauntlet", "Folder")
local function setFolder(name: string): Folder
	local f = set:FindFirstChild(name)
	if not f then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = set
	end
	f:ClearAllChildren()
	return f :: Folder
end

local trackFolder = setFolder("Track")
local checkpointsFolder = setFolder("Checkpoints")
local boostPadsFolder = setFolder("BoostPads")
local cratesFolder = setFolder("RumbleCrates")
local spawnFolder = setFolder("SpawnPoints")

local function basePart(props: { [string]: any }): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in pairs(props) do
		(p :: any)[k] = v
	end
	return p
end

-- =====================================================================
-- 2. CIRCUIT CONTROL POINTS (closed loop; travel order = list order)
--    Signature: the FROZEN LAKE straight (CP 4 -> 6) with stacked boost pads
-- =====================================================================
local CP = {
	Vector3.new(-160, 6, 60),   -- 1  back straight onto start grid
	Vector3.new(0, 6, 0),       -- 2  START/FINISH
	Vector3.new(200, 6, -60),   -- 3  kink left toward the lake
	Vector3.new(420, 8, -40),   -- 4  lake entry
	Vector3.new(620, 6, 120),   -- 5  FROZEN LAKE straight (triple boost)
	Vector3.new(560, 6, 340),   -- 6  lake exit                -> CP3
	Vector3.new(380, 10, 460),  -- 7  glacier sweep
	Vector3.new(140, 18, 520),  -- 8  climbing ridge           -> CP4
	Vector3.new(-80, 26, 460),  -- 9  summit
	Vector3.new(-260, 12, 300), -- 10 downhill
	Vector3.new(-420, 8, 120),  -- 11 hairpin apex          -> CP5
	Vector3.new(-300, 6, -40),  -- 12 hairpin exit
}
local n = #CP
local function cpAt(idx: number): Vector3
	return CP[((idx - 1) % n) + 1]
end

local function catmull(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: number): Vector3
	local t2 = t * t
	local t3 = t2 * t
	return 0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (-p0 + 3 * p1 - 3 * p2 + p3) * t3)
end

local pos: { Vector3 } = {}
local cpStart: { number } = {}
for i = 1, n do
	cpStart[i] = #pos + 1
	local p0, p1, p2, p3 = cpAt(i - 1), cpAt(i), cpAt(i + 1), cpAt(i + 2)
	local steps = math.max(2, math.floor((p2 - p1).Magnitude / 5))
	for s = 0, steps - 1 do
		pos[#pos + 1] = catmull(p0, p1, p2, p3, s / steps)
	end
end
local N = #pos
local function smp(i: number): Vector3
	return pos[((i - 1) % N) + 1]
end

-- Map each sample group to its control-point region (for lake segments)
local function regionOfGroup(g: number, groupCount: number): number
	local i0 = math.floor((g - 1) * N / groupCount) + 1
	for i = 1, n do
		local nextStart = if i < n then cpStart[i + 1] else N + 1
		if i0 >= cpStart[i] and i0 < nextStart then
			return i
		end
	end
	return n
end

-- =====================================================================
-- 3. ROAD SEGMENTS + SNOWBANK BARRIERS (ice surface on the lake)
-- =====================================================================
local ROAD_W = 36
local groupCount = math.floor(N / 6)
local roadColor = Color3.fromRGB(200, 214, 224) -- packed snow
local lakeColor = Color3.fromRGB(150, 210, 245) -- frozen lake ice
local blueC = Color3.fromRGB(0, 170, 255)
local whiteC = Color3.fromRGB(235, 245, 255)

local function headingOf(a: Vector3, b: Vector3): Vector3
	local d = (b - a) * Vector3.new(1, 0, 1)
	if d.Magnitude < 0.01 then
		return Vector3.new(1, 0, 0)
	end
	return d.Unit
end

for g = 1, groupCount do
	local i0 = math.floor((g - 1) * N / groupCount) + 1
	local i1 = math.floor(g * N / groupCount)
	local a, b = pos[i0], pos[math.min(i1, N)]
	local mid = (a + b) / 2
	local cf = CFrame.lookAt(mid, b)
	local h1 = headingOf(a, b)
	local h2 = headingOf(b, smp(i1 + 3))
	local crossY = h1.Z * h2.X - h1.X * h2.Z
	local roll = math.clamp(crossY * 3, -0.2, 0.2)
	cf = cf * CFrame.Angles(0, 0, roll)

	local region = regionOfGroup(g, groupCount)
	local onLake = (region == 4 or region == 5)

	local road = basePart({
		Name = "Road_" .. g,
		Size = Vector3.new(ROAD_W, 2, (b - a).Magnitude + 0.8),
		CFrame = cf * CFrame.new(0, (g % 2) * 0.03, 0),
		Material = if onLake then Enum.Material.Ice else Enum.Material.Concrete,
		Color = if onLake then lakeColor else roadColor,
	})
	road.Parent = trackFolder

	local barrierColor = (math.floor(g / 4) % 2 == 0) and blueC or whiteC
	local barrierMat = if onLake then Enum.Material.Ice else Enum.Material.SmoothPlastic
	for _, side in ipairs({ -1, 1 }) do
		basePart({
			Name = "Barrier_" .. g .. ((side == -1) and "_L" or "_R"),
			Size = Vector3.new(2, 4.5, (b - a).Magnitude + 0.8),
			CFrame = cf * CFrame.new(side * (ROAD_W / 2 + 1), 2.25, 0),
			Material = barrierMat,
			Color = barrierColor,
		}).Parent = trackFolder
	end
end

-- =====================================================================
-- 4. CHECKPOINT GATES (5 triggers; Index 1 = start/finish)
-- =====================================================================
local cpMarkers = { { cp = 2, idx = 1 }, { cp = 6, idx = 2 }, { cp = 8, idx = 3 }, { cp = 9, idx = 4 }, { cp = 11, idx = 5 } }
local gateCF1: CFrame? = nil

for _, m in ipairs(cpMarkers) do
	local s = cpStart[m.cp]
	local p = smp(s)
	local cf = CFrame.lookAt(p, smp(s + 2))
	if m.idx == 1 then
		gateCF1 = cf
	end

	local trigger = basePart({
		Name = "Checkpoint_" .. m.idx,
		Size = Vector3.new(46, 18, 8),
		CFrame = cf * CFrame.new(0, 8, 0),
		Transparency = 1,
		CanCollide = false,
	})
	trigger:SetAttribute("Index", m.idx)
	trigger.Parent = checkpointsFolder

	local isFinish = (m.idx == 1)
	local gateColor = if isFinish then Color3.fromRGB(0, 255, 120) else Color3.fromRGB(0, 200, 255)
	for _, side in ipairs({ -1, 1 }) do
		basePart({
			Name = "CPGate" .. m.idx .. "_Post",
			Size = Vector3.new(3, 20, 3),
			CFrame = cf * CFrame.new(side * 23, 10, 0),
			Material = Enum.Material.Neon,
			Color = gateColor,
		}).Parent = trackFolder
	end
	basePart({
		Name = "CPGate" .. m.idx .. "_Top",
		Size = Vector3.new(49, 3, 3),
		CFrame = cf * CFrame.new(0, 21, 0),
		Material = Enum.Material.Neon,
		Color = gateColor,
	}).Parent = trackFolder
end

-- =====================================================================
-- 5. START / FINISH: checkerboard + banner arch + 8-slot spawn grid
-- =====================================================================
local gateCF = gateCF1 :: CFrame
for row = 0, 1 do
	for col = 0, 8 do
		basePart({
			Name = "StartLine_Tile",
			Size = Vector3.new(4, 0.2, 4),
			CFrame = gateCF * CFrame.new(-16 + col * 4, 1.12, row * -4),
			Material = Enum.Material.SmoothPlastic,
			Color = if (col + row) % 2 == 0 then Color3.fromRGB(25, 25, 35) else Color3.fromRGB(240, 248, 255),
		}).Parent = trackFolder
	end
end

local archL = basePart({ Name = "StartArch_Post", Size = Vector3.new(4, 26, 4), CFrame = gateCF * CFrame.new(-23, 13, 0), Material = Enum.Material.Ice, Color = Color3.fromRGB(180, 225, 250) })
archL.Parent = trackFolder
local archR = archL:Clone()
archR.CFrame = gateCF * CFrame.new(23, 13, 0)
archR.Parent = trackFolder
local archTop = basePart({ Name = "StartArch_Banner", Size = Vector3.new(50, 5, 6), CFrame = gateCF * CFrame.new(0, 26, 0), Material = Enum.Material.Ice, Color = Color3.fromRGB(160, 210, 245) })
archTop.Parent = trackFolder
for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.CanvasSize = Vector2.new(1200, 120)
	gui.Parent = archTop
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.FredokaOne
	lbl.Text = "GLACIER GAUNTLET"
	lbl.TextColor3 = Color3.fromRGB(0, 225, 255)
	lbl.TextScaled = true
	lbl.Parent = gui
end

for i = 1, 8 do
	local row = math.floor((i - 1) / 2)
	local col = (i - 1) % 2
	local slot = Instance.new("SpawnLocation")
	slot.Name = "GridSlot_" .. i
	slot.Size = Vector3.new(10, 1, 20)
	slot.CFrame = gateCF * CFrame.new((col == 0) and -9 or 9, 1.5, 14 + row * 24)
	slot.Anchored = true
	slot.Neutral = true
	slot.Duration = 0
	slot.Transparency = 0.35
	slot.Material = Enum.Material.Neon
	slot.Color = Color3.fromRGB(80, 255, 120)
	slot.TopSurface = Enum.SurfaceType.Smooth
	slot.Parent = spawnFolder
end

-- =====================================================================
-- 6. BOOST PADS (signature: triple boost on the frozen lake)
-- =====================================================================
local padMarkers = {
	{ cp = 4, off = 8, mult = 1.7 },
	{ cp = 5, off = 6, mult = 1.9 },
	{ cp = 5, off = 40, mult = 2.1 },
	{ cp = 10, off = 8, mult = 1.7 },
}
for i, mk in ipairs(padMarkers) do
	local s = cpStart[mk.cp] + mk.off
	local p = smp(s)
	local cf = CFrame.lookAt(p, smp(s + 2))
	basePart({
		Name = "BoostPad_" .. i,
		Size = Vector3.new(16, 0.4, 22),
		CFrame = cf * CFrame.new(0, 1.2, 0),
		Material = Enum.Material.Neon,
		Color = Color3.fromRGB(0, 195, 255),
		CanCollide = false,
	}).Parent = boostPadsFolder
	local pad = boostPadsFolder:FindFirstChild("BoostPad_" .. i) :: BasePart
	pad:SetAttribute("BoostMultiplier", mk.mult)
	pad:SetAttribute("Duration", 1.4)
end

-- =====================================================================
-- 7. RUMBLE CRATES
-- =====================================================================
local crateMarkers = {
	{ cp = 3, off = 10, lat = 0 },
	{ cp = 7, off = -4, lat = -9 },
	{ cp = 9, off = 12, lat = 9 },
	{ cp = 12, off = 14, lat = 0 },
}
for i, mk in ipairs(crateMarkers) do
	local s = cpStart[mk.cp] + mk.off
	local p = smp(s)
	local cf = CFrame.lookAt(p, smp(s + 2))
	local crate = basePart({
		Name = "RumbleCrate_" .. i,
		Size = Vector3.new(5, 5, 5),
		CFrame = cf * CFrame.new(mk.lat, 4.2, 0),
		Material = Enum.Material.Neon,
		Color = Color3.fromRGB(255, 150, 0),
		CanCollide = false,
	})
	crate.Parent = cratesFolder
	local glow = Instance.new("Highlight")
	glow.FillColor = Color3.fromRGB(255, 220, 0)
	glow.OutlineColor = Color3.fromRGB(255, 255, 255)
	glow.Parent = crate
end

-- =====================================================================
-- 8. GLACIER SCENERY: pines + icebergs + snowfield (clear of racing line)
-- =====================================================================
local function pine(x: number, z: number, s: number)
	basePart({ Name = "Pine_Trunk", Size = Vector3.new(3 * s, 8 * s, 3 * s), CFrame = CFrame.new(x, 4 * s, z), Material = Enum.Material.Wood, Color = Color3.fromRGB(90, 62, 44) }).Parent = trackFolder
	for layer = 1, 3 do
		basePart({
			Name = "Pine_Canopy",
			Size = Vector3.new((12 - layer * 3) * s, 6 * s, (12 - layer * 3) * s),
			CFrame = CFrame.new(x, (8 + layer * 5) * s, z),
			Material = Enum.Material.SmoothPlastic,
			Color = Color3.fromRGB(34, 90, 60),
		}).Parent = trackFolder
	end
end

local pineSpots = {
	{ 120, 160, 1.2 }, { -180, 320, 1 }, { 260, 220, 0.9 }, { -320, 220, 1.3 },
	{ 480, 480, 1.1 }, { -480, -80, 1 }, { 220, -200, 0.8 }, { 700, 260, 1.2 },
	{ -560, 260, 1.1 }, { 60, -220, 0.9 },
}
for _, ps in ipairs(pineSpots) do
	pine(ps[1], ps[2], ps[3])
end

local function iceberg(x: number, z: number, s: number)
	basePart({
		Name = "Iceberg",
		Size = Vector3.new(50 * s, 34 * s, 44 * s),
		CFrame = CFrame.new(x, 10 * s, z) * CFrame.Angles(0, math.random() * math.pi, 0.06),
		Material = Enum.Material.Ice,
		Color = Color3.fromRGB(190, 230, 255),
	}).Parent = trackFolder
end

iceberg(760, 60, 1)
iceberg(-600, 400, 1.2)
iceberg(640, 560, 0.9)
iceberg(-200, -260, 1)

basePart({
	Name = "Snowfield",
	Size = Vector3.new(2000, 4, 1600),
	CFrame = CFrame.new(60, -2, 200),
	Material = Enum.Material.Snow,
	Color = Color3.fromRGB(235, 242, 250),
}).Parent = trackFolder

-- Cold morning lighting
Lighting.ClockTime = 10.5
Lighting.Brightness = 2.2
Lighting.OutdoorAmbient = Color3.fromRGB(150, 165, 185)

-- =====================================================================
-- 9. ACTIVATE + REPORT
-- =====================================================================
local activation = activate(ACTIVE)

local mn, mx = Vector3.new(1e9, 1e9, 1e9), Vector3.new(-1e9, -1e9, -1e9)
local function acc(p: Vector3)
	mn = Vector3.new(math.min(mn.X, p.X), math.min(mn.Y, p.Y), math.min(mn.Y, p.Y))
	mx = Vector3.new(math.max(mx.X, p.X), math.max(mx.Y, p.Y), math.max(mx.Z, p.Z))
end
for _, d in ipairs(trackFolder:GetDescendants()) do
	if d:IsA("BasePart") then
		acc(d.Position - d.Size / 2)
		acc(d.Position + d.Size / 2)
	end
end

local cpTriggers = 0
for _, c in ipairs(checkpointsFolder:GetChildren()) do
	if c:IsA("BasePart") and c:GetAttribute("Index") then
		cpTriggers += 1
	end
end

local setsList = {}
for _, s in ipairs(trackSets:GetChildren()) do
	setsList[#setsList + 1] = s.Name
end

return table.concat({
	"TRACK 2 GLACIER GAUNTLET BUILT" .. (archived and (" (archived Track1: " .. tostring(archived) .. " items)") or ""),
	"sets available: " .. table.concat(setsList, ", "),
	activation,
	"road segments: " .. groupCount,
	"checkpoint triggers: " .. cpTriggers .. " (5 expected)",
	"boost pads: " .. #boostPadsFolder:GetChildren() .. " (triple-boost frozen lake)",
	"crates: " .. #cratesFolder:GetChildren(),
	"spawn slots: " .. #spawnFolder:GetChildren(),
	"lap length ~" .. math.floor(N * 5) .. " studs",
	string.format("track bbox: X[%.0f..%.0f] Y[%.0f..%.0f] Z[%.0f..%.0f]", mn.X, mx.X, mn.Y, mx.Y, mn.Z, mx.Z),
}, "\n")
