--[[
    RUMBLE RIDES - TRACK 1 "BEDROCK BLITZ" BUILDER
    Run in Studio command bar (View -> Command Bar) or via Studio MCP execute_luau.
    Replaces Track / Checkpoints / BoostPads / RumbleCrates / SpawnPoints content.
    Keeps RumbleRidesWorld.Vehicles untouched.
]]

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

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
local trackFolder = getOrCreate(world, "Track", "Folder")
getOrCreate(world, "Vehicles", "Folder")
local checkpointsFolder = getOrCreate(world, "Checkpoints", "Folder")
local boostPadsFolder = getOrCreate(world, "BoostPads", "Folder")
local cratesFolder = getOrCreate(world, "RumbleCrates", "Folder")
local spawnFolder = getOrCreate(world, "SpawnPoints", "Folder")

trackFolder:ClearAllChildren()
checkpointsFolder:ClearAllChildren()
boostPadsFolder:ClearAllChildren()
cratesFolder:ClearAllChildren()
spawnFolder:ClearAllChildren()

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
-- 1. CIRCUIT CONTROL POINTS (closed loop; list order = direction of travel)
--    Start/finish straight runs along +X through CP[2] = (0, 6, 0)
-- =====================================================================
local CP = {
	Vector3.new(-180, 6, -40),  -- 1  back straight onto start grid
	Vector3.new(0, 6, 0),       -- 2  START/FINISH
	Vector3.new(180, 6, -40),   -- 3  kink right
	Vector3.new(320, 12, 60),   -- 4  Turn 1 entry (climbing)
	Vector3.new(380, 24, 200),  -- 5  Turn 1 exit (high)        -> CP2
	Vector3.new(340, 30, 330),  -- 6  crest
	Vector3.new(200, 32, 400),  -- 7  hilltop sweep             -> CP3
	Vector3.new(40, 24, 380),   -- 8  downhill
	Vector3.new(-60, 14, 300),  -- 9  S-curve right
	Vector3.new(20, 10, 220),   -- 10 chicane dip               -> CP4
	Vector3.new(-80, 8, 180),   -- 11 S exit
	Vector3.new(-300, 8, 220),  -- 12 Turn 3 sweep
	Vector3.new(-420, 8, 140),  -- 13 hairpin apex              -> CP5
	Vector3.new(-300, 6, -20),  -- 14 hairpin exit
	Vector3.new(-260, 6, -60),  -- 15 final corner
}
local n = #CP
local function cpAt(idx: number): Vector3
	return CP[((idx - 1) % n) + 1]
end

-- =====================================================================
-- 2. SAMPLE CLOSED CATMULL-ROM SPLINE (~5 studs between samples)
-- =====================================================================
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

-- =====================================================================
-- 3. ROAD SEGMENTS + BANKED BARRIERS
-- =====================================================================
local ROAD_W = 36
local groupCount = math.floor(N / 6)
local roadColor = Color3.fromRGB(45, 45, 52)
local redC = Color3.fromRGB(230, 60, 60)
local whiteC = Color3.fromRGB(240, 240, 240)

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
	-- banking: roll into corners based on curvature vs next chunk
	local h1 = headingOf(a, b)
	local h2 = headingOf(b, smp(i1 + 3))
	local crossY = h1.Z * h2.X - h1.X * h2.Z
	local roll = math.clamp(crossY * 3, -0.2, 0.2)
	cf = cf * CFrame.Angles(0, 0, roll)

	local len = (b - a).Magnitude + 0.8
	local road = basePart({
		Name = "Road_" .. g,
		Size = Vector3.new(ROAD_W, 2, len),
		CFrame = cf * CFrame.new(0, (g % 2) * 0.03, 0),
		Material = Enum.Material.Concrete,
		Color = roadColor,
	})
	road.Parent = trackFolder

	local barrierColor = (math.floor(g / 4) % 2 == 0) and redC or whiteC
	for _, side in ipairs({ -1, 1 }) do
		local barrier = basePart({
			Name = "Barrier_" .. g .. ((side == -1) and "_L" or "_R"),
			Size = Vector3.new(2, 4.5, len),
			CFrame = cf * CFrame.new(side * (ROAD_W / 2 + 1), 2.25, 0),
			Material = Enum.Material.SmoothPlastic,
			Color = barrierColor,
		})
		barrier.Parent = trackFolder
	end
end

-- =====================================================================
-- 4. CHECKPOINT GATES (5 triggers in Checkpoints folder; visuals in Track)
--    Index 1 = start/finish. RaceManager wires Touched + Index attribute.
-- =====================================================================
local cpMarkers = { { cp = 2, idx = 1 }, { cp = 5, idx = 2 }, { cp = 7, idx = 3 }, { cp = 10, idx = 4 }, { cp = 13, idx = 5 } }
local gateCF1: CFrame? = nil

for _, m in ipairs(cpMarkers) do
	local s = cpStart[m.cp]
	local p = smp(s)
	local pAhead = smp(s + 2)
	local cf = CFrame.lookAt(p, pAhead)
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
	local gateColor = isFinish and Color3.fromRGB(0, 255, 120) or Color3.fromRGB(255, 210, 0)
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
-- 5. START / FINISH: checkerboard line + banner arch + 8-slot spawn grid
-- =====================================================================
local gateCF = gateCF1 :: CFrame
for row = 0, 1 do
	for col = 0, 8 do
		basePart({
			Name = "StartLine_Tile",
			Size = Vector3.new(4, 0.2, 4),
			CFrame = gateCF * CFrame.new(-16 + col * 4, 1.12, row * -4),
			Material = Enum.Material.SmoothPlastic,
			Color = ((col + row) % 2 == 0) and Color3.fromRGB(25, 25, 25) or Color3.fromRGB(245, 245, 245),
		}).Parent = trackFolder
	end
end

local archL = basePart({ Name = "StartArch_Post", Size = Vector3.new(4, 26, 4), CFrame = gateCF * CFrame.new(-23, 13, 0), Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(25, 25, 30) })
archL.Parent = trackFolder
local archR = archL:Clone()
archR.CFrame = gateCF * CFrame.new(23, 13, 0)
archR.Parent = trackFolder
local archTop = basePart({ Name = "StartArch_Banner", Size = Vector3.new(50, 5, 6), CFrame = gateCF * CFrame.new(0, 26, 0), Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(25, 25, 30) })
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
	lbl.Text = "RUMBLE RIDES"
	lbl.TextColor3 = Color3.fromRGB(255, 215, 0)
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
-- 6. BOOST PADS (init.server wires Touched -> TriggerBoost remote)
-- =====================================================================
local padMarkers = { { cp = 2, off = 8 }, { cp = 6, off = 8 }, { cp = 14, off = 6 } }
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
	pad:SetAttribute("BoostMultiplier", 1.7)
	pad:SetAttribute("Duration", 1.4)
end

-- =====================================================================
-- 7. RUMBLE CRATES (wired to PowerUpService.HandleCrateTouch by CrateWiring)
-- =====================================================================
local crateMarkers = {
	{ cp = 5, off = 10, lat = 0 },
	{ cp = 10, off = -4, lat = -9 },
	{ cp = 14, off = 12, lat = 9 },
	{ cp = 2, off = 14, lat = 0 },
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
-- 8. DESERT SCENERY: mesas + cacti (kept clear of the racing line)
-- =====================================================================
local function mesa(x: number, z: number, s: number, rot: number)
	local layers = {
		{ w = 110, h = 36, c = Color3.fromRGB(168, 90, 52) },
		{ w = 84, h = 28, c = Color3.fromRGB(190, 110, 64) },
		{ w = 56, h = 24, c = Color3.fromRGB(205, 130, 80) },
		{ w = 30, h = 14, c = Color3.fromRGB(216, 150, 96) },
	}
	local y = 0
	for li, L in ipairs(layers) do
		basePart({
			Name = "Mesa_" .. li,
			Size = Vector3.new(L.w * s, L.h, L.w * s),
			CFrame = CFrame.new(x + (li - 1) * math.sin(rot) * 4, y + L.h / 2, z + (li - 1) * math.cos(rot) * 4) * CFrame.Angles(0, rot + li * 0.08, 0),
			Material = Enum.Material.Slate,
			Color = L.c,
		}).Parent = trackFolder
		y += L.h
	end
end

local mesaSpots = { { 560, 160, 1 }, { -560, 60, 0.9 }, { -540, 380, 1.15 }, { 140, 620, 0.85 }, { 480, 540, 1 }, { -200, -240, 1.05 }, { 360, -260, 0.9 }, { 620, 420, 0.8 }, { -640, 220, 1 }, { -80, -220, 0.75 } }
for i, m in ipairs(mesaSpots) do
	mesa(m[1], m[2], m[3], i * 0.7)
end

local function cactus(x: number, z: number, rot: number)
	local green = Color3.fromRGB(60, 140, 60)
	local trunk = basePart({ Name = "Cactus_Trunk", Size = Vector3.new(4, 14, 4), CFrame = CFrame.new(x, 7, z) * CFrame.Angles(0, rot, 0), Material = Enum.Material.SmoothPlastic, Color = green })
	trunk.Parent = trackFolder
	for _, side in ipairs({ -1, 1 }) do
		basePart({
			Name = "Cactus_Arm",
			Size = Vector3.new(3, 6, 3),
			CFrame = CFrame.new(x + side * 3.5, 9 + (side == 1 and -1 or 1), z) * CFrame.Angles(0, rot, 0),
			Material = Enum.Material.SmoothPlastic,
			Color = green,
		}).Parent = trackFolder
	end
end

local cactusSpots = { { 60, 140, 0.4 }, { -140, 260, 2.1 }, { 180, 260, 1.2 }, { -60, 100, 3.3 }, { 100, 320, 0.9 }, { 420, -80, 1.7 }, { -460, -60, 2.6 }, { 520, 300, 0.5 }, { -500, 300, 1.9 } }
for i, c in ipairs(cactusSpots) do
	cactus(c[1], c[2], c[3])
end

-- Ground plane only if the place has no Baseplate
if not Workspace:FindFirstChild("Baseplate") then
	basePart({
		Name = "DesertGround",
		Size = Vector3.new(1800, 4, 1400),
		CFrame = CFrame.new(0, -2, 150),
		Material = Enum.Material.Sand,
		Color = Color3.fromRGB(216, 190, 138),
	}).Parent = trackFolder
end

-- Bright cartoon lighting
Lighting.ClockTime = 14.5
Lighting.Brightness = 2.5
Lighting.OutdoorAmbient = Color3.fromRGB(140, 140, 150)

-- =====================================================================
-- 9. REPORT
-- =====================================================================
local mn, mx = Vector3.new(1e9, 1e9, 1e9), Vector3.new(-1e9, -1e9, -1e9)
local function acc(p: Vector3)
	mn = Vector3.new(math.min(mn.X, p.X), math.min(mn.Y, p.Y), math.min(mn.Z, p.Z))
	mx = Vector3.new(math.max(mx.X, p.X), math.max(mx.Y, p.Y), math.max(mx.Z, p.Z))
end
for _, d in ipairs(world:GetDescendants()) do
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

return table.concat({
	"TRACK 1 BEDROCK BLITZ BUILT",
	"road segments: " .. groupCount,
	"checkpoint triggers: " .. cpTriggers .. " (5 expected)",
	"boost pads: " .. #boostPadsFolder:GetChildren(),
	"crates: " .. #cratesFolder:GetChildren(),
	"spawn slots: " .. #spawnFolder:GetChildren(),
	"lap length ~" .. math.floor(N * 5) .. " studs",
	string.format("world bbox: X[%.0f..%.0f] Y[%.0f..%.0f] Z[%.0f..%.0f]", mn.X, mx.X, mn.Y, mx.Y, mn.Z, mx.Z),
}, "\n")
