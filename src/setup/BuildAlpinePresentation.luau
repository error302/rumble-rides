-- Gran Turismo 7 Photorealistic Circuit Presentation Pass
-- Features: Zero-grass road corridor guarantee, Terrain voxel carving, PBR asphalt with rubbered racing line,
-- 3D FIA apex rumble kerbs, 200m/150m/100m/50m brake distance boards, Armco barriers with official GT7 sponsor decals,
-- 5-light F1 starting gantry, pit paddock, and Future lighting perceptual realism stack.

assert(not game:GetService("RunService"):IsRunning(), "Stop Play before this pass")
local world = workspace:WaitForChild("RumbleRidesWorld")
local terrain = workspace.Terrain

local old = world:WaitForChild("Track")
local roads = {}
for _, p in ipairs(old:GetChildren()) do
	if p:IsA("BasePart") and p.Name:match("^Road_%d+$") then
		table.insert(roads, p)
	end
end
table.sort(roads, function(a, b)
	return tonumber(a.Name:match("%d+")) < tonumber(b.Name:match("%d+"))
end)
assert(#roads >= 20, "Existing circuit required")

local backup = Instance.new("Folder")
backup.Name = "GT7PresentationBefore_" .. os.time()
backup.Parent = game.ServerStorage
old.Parent = backup

for _, name in ipairs({ "Presentation", "TrackDecor", "Curbs", "RecoveryRamps", "AtmosphericSnow", "AlpinePresentation" }) do
	local p = world:FindFirstChild(name)
	if p then p.Parent = backup end
end
for _, p in ipairs(world:GetChildren()) do
	if p.Name == "DistantFog" then p.Parent = backup end
end

local track = Instance.new("Folder")
track.Name = "Track"
track.Parent = world

local scene = Instance.new("Model")
scene.Name = "AlpinePresentation"
scene.Parent = world

--------------------------------------------------------------------------------
-- ZERO-GRASS ON ROAD POLICY: Disable terrain grass decoration & carve air corridor
--------------------------------------------------------------------------------
terrain.Decoration = false -- Completely prevents 3D procedural grass blades from sprouting on or through roads!

-- Replace any existing Part materials that use Grass near the circuit
for _, item in ipairs(world:GetDescendants()) do
	if item:IsA("BasePart") and item.Material == Enum.Material.Grass then
		item.Material = Enum.Material.SmoothPlastic
		item.Color = Color3.fromRGB(42, 68, 45)
	end
end

-- Gran Turismo 7 Motorsport Palette
local C = {
	asphalt = Color3.fromRGB(35, 37, 41),
	asphaltSub = Color3.fromRGB(22, 24, 27),
	rubber = Color3.fromRGB(20, 22, 25),
	whiteLine = Color3.fromRGB(250, 252, 255),
	kerbRed = Color3.fromRGB(220, 32, 32),
	kerbWhite = Color3.fromRGB(250, 252, 255),
	turfGreen = Color3.fromRGB(32, 58, 36),
	fiaBlue = Color3.fromRGB(25, 75, 160),
	gravel = Color3.fromRGB(145, 138, 125),
	armco = Color3.fromRGB(132, 140, 148),
	armcoDark = Color3.fromRGB(35, 40, 48),
	tireBlack = Color3.fromRGB(25, 26, 28),
	pineTrunk = Color3.fromRGB(58, 50, 42),
	pineNeedle = Color3.fromRGB(26, 44, 36),
	mountainRock = Color3.fromRGB(90, 98, 106),
	mountainSnow = Color3.fromRGB(225, 234, 238),
	gold = Color3.fromRGB(255, 195, 0),
}

local function part(name, size, cf, color, material, parent, collide, class)
	local p = Instance.new(class or "Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = collide == true
	p.CanTouch = false
	p.CanQuery = collide == true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent or scene
	return p
end

local function sign(p, text, face, color, bg)
	local g = Instance.new("SurfaceGui")
	g.Face = face or Enum.NormalId.Front
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 28
	g.LightInfluence = 0.1
	g.Parent = p
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundColor3 = bg or Color3.fromRGB(15, 18, 24)
	t.BackgroundTransparency = bg and 0 or 1
	t.Text = text
	t.TextColor3 = color or C.whiteLine
	t.TextScaled = true
	t.Font = Enum.Font.GothamBlack
	t.Parent = g
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0.05, 0)
	pad.PaddingRight = UDim.new(0.05, 0)
	pad.Parent = t
end

local function point(i)
	return roads[(i - 1) % #roads + 1].Position
end

local function spline(i, t)
	local a, b, c, d = point(i - 1), point(i), point(i + 1), point(i + 2)
	return 0.5 * ((2 * b) + (-a + c) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (-a + 3 * b - 3 * c + d) * t * t * t)
end

local samples = {}
for i = 1, #roads do
	for step = 0, 3 do
		table.insert(samples, spline(i, step / 4))
	end
end
local roadCount = #samples

local gtSponsors = {
	"GRAN TURISMO  ·  THE REAL DRIVING SIMULATOR",
	"RUMBLE RIDES  ·  WORLD MOTORSPORT CHAMPIONSHIP",
	"BREMBO  ·  HIGH PERFORMANCE BRAKE SYSTEMS",
	"PIRELLI P-ZERO  ·  OFFICIAL TYRE SUPPLIER",
	"TAG HEUER  ·  OFFICIAL TIMEKEEPER",
	"MICHELIN PILOT SPORT  ·  MOTORSPORT",
	"APEX MOTORSPORT  ·  GT RACING DIVISION",
}

--------------------------------------------------------------------------------
-- TRACK GEOMETRY & INFRASTRUCTURE
--------------------------------------------------------------------------------
for i, a in ipairs(samples) do
	local b = samples[i % roadCount + 1]
	local delta = b - a
	local cf = CFrame.lookAt((a + b) / 2, b)
	local len = delta.Magnitude + 0.8

	-- 1. TERRAIN CLEARANCE CARVE: Eradicate any terrain voxels rising near the track
	pcall(function()
		terrain:FillBlock(cf * CFrame.new(0, 4, 0), Vector3.new(58, 20, len + 4), Enum.Material.Air)
		terrain:FillBlock(cf * CFrame.new(0, -6, 0), Vector3.new(58, 8, len + 4), Enum.Material.Ground)
	end)

	-- 2. SOLID SUB-BASE FOUNDATION: Blocks any ground underneath from clipping or z-fighting
	part("SubBase_" .. i, Vector3.new(44, 4, len), cf * CFrame.new(0, -2, 0), C.asphaltSub, Enum.Material.Concrete, scene, true)

	-- 3. PBR ASPHALT RACING SURFACE: Elevated 3 studs, perfectly smooth
	local road = part("Road_" .. i, Vector3.new(38, 2.5, len), cf, C.asphalt, Enum.Material.Asphalt, track, true)
	road:SetAttribute("RouteIndex", i)
	road.CustomPhysicalProperties = PhysicalProperties.new(1, 0.75, 0, 100, 100)

	-- 4. RACING LINE RUBBER MARKS: Dark rubber deposits on apexes and braking zones
	if i % 2 == 0 then
		local rubberShift = math.sin(i * 0.12) * 8
		local rubberTrace = part("RubberGroove", Vector3.new(3.5, 0.02, len), cf * CFrame.new(rubberShift, 1.26, 0), C.rubber, Enum.Material.Asphalt, scene, false)
		rubberTrace.Transparency = 0.55
	end

	-- 5. CENTER DASHED WHITE LINE ALONG STRAIGHTS
	if i % 3 ~= 0 then
		part("CenterDash", Vector3.new(0.4, 0.03, len * 0.65), cf * CFrame.new(0, 1.265, 0), C.whiteLine, Enum.Material.SmoothPlastic, scene, false)
	end

	-- 6. LEFT & RIGHT TRACKSIDE DETAILS
	for _, side in ipairs({ -1, 1 }) do
		-- Crisp White Boundary Edge Line
		part("WhiteEdgeLine", Vector3.new(0.35, 0.03, len), cf * CFrame.new(side * 18.2, 1.265, 0), C.whiteLine, Enum.Material.SmoothPlastic, scene, false)

		-- 3D FIA Beveled Apex Rumble Kerb (Alternating Red & White teeth)
		local curbColor = (math.floor(i / 2) % 2 == 0) and C.kerbRed or C.kerbWhite
		part("FIA_Curb", Vector3.new(2.8, 0.35, len), cf * CFrame.new(side * 19.8, 1.35, 0), curbColor, Enum.Material.Concrete, scene, true)

		-- Synthetic AstroTurf Safety Strip (SmoothPlastic, ZERO grass blades!)
		part("AstroTurfStrip", Vector3.new(3.5, 0.2, len), cf * CFrame.new(side * 23.0, 1.2, 0), C.turfGreen, Enum.Material.SmoothPlastic, scene, true)

		-- Gran Prix Asphalt Runoff with FIA Blue Deceleration Stripes
		if (i % 6 < 3) then
			part("RunoffAsphalt", Vector3.new(8.0, 1.5, len), cf * CFrame.new(side * 28.5, 0.4, 0), (i % 2 == 0) and C.fiaBlue or C.asphalt, Enum.Material.Asphalt, scene, true)
		else
			part("GravelTrap", Vector3.new(8.0, 1.5, len), cf * CFrame.new(side * 28.5, 0.4, 0), C.gravel, Enum.Material.Pebble, scene, true)
		end

		-- Double-Tier Galvanized Steel Armco Crash Barriers
		for level = 1, 2 do
			part("ArmcoRail", Vector3.new(0.28, 0.58, len), cf * CFrame.new(side * 33.5, 1.0 + level * 0.9, 0), C.armco, Enum.Material.Metal, scene, true)
		end

		-- Steel Barrier Post every 4 segments
		if i % 4 == 0 then
			part("ArmcoPost", Vector3.new(0.45, 3.8, 0.45), cf * CFrame.new(side * 33.5, 1.6, 0), C.armcoDark, Enum.Material.Metal, scene, false)
		end

		-- GT7 Sponsor Advertising Billboards along straights
		if i % 10 == 0 then
			local boardCF = cf * CFrame.new(side * 34.2, 2.6, 0) * CFrame.Angles(0, (side == -1) and math.rad(90) or math.rad(-90), 0)
			local board = part("SponsorBoard", Vector3.new(len * 0.9, 2.2, 0.3), boardCF, C.armcoDark, Enum.Material.Metal, scene, false)
			local sponsorText = gtSponsors[(math.floor(i / 10) % #gtSponsors) + 1]
			sign(board, sponsorText, Enum.NormalId.Front, (i % 20 == 0) and C.gold or C.whiteLine)
		end

		-- Tire Barrier Stacks (3 tires high at outside of fast turns)
		if (i > 30 and i < 55 and side == 1) or (i > 80 and i < 105 and side == -1) then
			for tier = 0, 2 do
				local tireCf = cf * CFrame.new(side * 32.2, 0.8 + tier * 0.8, 0)
				part("TireBarrier", Vector3.new(1.8, 0.75, len), tireCf, C.tireBlack, Enum.Material.Rubber, scene, true)
			end
		end
	end

	-- 7. BRAKE MARKER BOARDS (200m, 150m, 100m, 50m) approaching key corners
	if i == 25 or i == 75 or i == 125 then
		local offsets = { { -24, "200" }, { -16, "150" }, { -8, "100" }, { -2, "50" } }
		for _, bInfo in ipairs(offsets) do
			local targetIdx = (i + bInfo[1] - 1) % roadCount + 1
			local markerCF = CFrame.lookAt(samples[targetIdx], samples[targetIdx % roadCount + 1]) * CFrame.new(22, 2.2, 0) * CFrame.Angles(0, math.rad(-90), 0)
			local boardPart = part("BrakeBoard_" .. bInfo[2], Vector3.new(2.4, 2.8, 0.2), markerCF, C.whiteLine, Enum.Material.SmoothPlastic, scene, false)
			sign(boardPart, bInfo[2], Enum.NormalId.Front, Color3.fromRGB(10, 12, 16), C.whiteLine)
		end
	end
end

--------------------------------------------------------------------------------
-- START / FINISH LINE, OFFICIAL 5-LIGHT F1 GANTRY & PIT PADDOCK
--------------------------------------------------------------------------------
local startCP
for _, cp in ipairs(world.Checkpoints:GetChildren()) do
	if cp:IsA("BasePart") and cp:GetAttribute("Index") == 1 then startCP = cp end
end
assert(startCP, "Start checkpoint missing")

local nearRoad = roads[1]
local bestDistance = math.huge
for _, p in ipairs(roads) do
	local d = (p.Position - startCP.Position).Magnitude
	if d < bestDistance then bestDistance = d; nearRoad = p end
end
local forwardDir = Vector3.new(nearRoad.CFrame.LookVector.X, 0, nearRoad.CFrame.LookVector.Z).Unit
local gantryBase = CFrame.lookAt(
	Vector3.new(startCP.Position.X, nearRoad.Position.Y + 1.25, startCP.Position.Z),
	Vector3.new(startCP.Position.X, nearRoad.Position.Y + 1.25, startCP.Position.Z) + forwardDir
)

-- Steel Box Truss Overhead Gantry
for _, side in ipairs({ -1, 1 }) do
	part("GantrySupport", Vector3.new(1.8, 18, 1.8), gantryBase * CFrame.new(side * 34, 9, 0), C.armcoDark, Enum.Material.Metal, scene, false)
end
local gantrySpan = part("GantryBridge", Vector3.new(70, 5, 2.2), gantryBase * CFrame.new(0, 18, 0), C.armcoDark, Enum.Material.Metal, scene, false)
sign(gantrySpan, "AUTODROMO NAZIONALE   ·   GRAN TURISMO WORLD CHAMPIONSHIP", Enum.NormalId.Front, C.whiteLine)
sign(gantrySpan, "AUTODROMO NAZIONALE   ·   GRAN TURISMO WORLD CHAMPIONSHIP", Enum.NormalId.Back, C.whiteLine)

-- Official 5-Pair FIA Formula 1 Start Lights
for podIdx = 1, 5 do
	local xOffset = -12 + (podIdx - 1) * 6
	local podFrame = part("F1StartPod_" .. podIdx, Vector3.new(3.8, 1.8, 0.5), gantryBase * CFrame.new(xOffset, 14.5, -1.2), C.armcoDark, Enum.Material.Metal, scene, false)
	-- Twin Red LED clusters per pod
	for ledOffset in ipairs({ -0.8, 0.8 }) do
		part("RedLED", Vector3.new(1.2, 1.2, 0.2), gantryBase * CFrame.new(xOffset + ledOffset * 0.8, 14.5, -1.5), Color3.fromRGB(255, 25, 25), Enum.Material.Neon, scene, false)
	end
end

-- Checkered Painted Start/Finish Grid
for col = 0, 17 do
	for row = 0, 1 do
		local checkerColor = ((col + row) % 2 == 0) and C.whiteLine or C.asphalt
		part("FinishGridCheck", Vector3.new(2.1, 0.04, 1.8), gantryBase * CFrame.new(-17.85 + col * 2.1, 0.06, row * 1.8), checkerColor, Enum.Material.SmoothPlastic, scene, false)
	end
end

-- Pit Garages & Paddock
for boxNum = 1, 6 do
	local garageCF = gantryBase * CFrame.new(62, 0, -25 + (boxNum - 1) * 24)
	part("PitSlab", Vector3.new(36, 1.2, 23), garageCF * CFrame.new(0, -0.6, 0), C.asphalt, Enum.Material.Concrete, scene, true)
	part("PitRoof", Vector3.new(36, 0.8, 23), garageCF * CFrame.new(0, 15, 0), C.armcoDark, Enum.Material.Metal, scene, false)
	part("PitBackWall", Vector3.new(0.8, 15, 23), garageCF * CFrame.new(18, 7.5, 0), C.armco, Enum.Material.Concrete, scene, false)
	for _, z in ipairs({ -11, 11 }) do
		part("PitWallDivider", Vector3.new(36, 15, 0.6), garageCF * CFrame.new(0, 7.5, z), C.armcoDark, Enum.Material.Concrete, scene, false)
	end
	local fascia = part("PitFascia", Vector3.new(0.5, 3.0, 22), garageCF * CFrame.new(-18, 13.5, 0), C.armcoDark, Enum.Material.Metal, scene, false)
	sign(fascia, string.format("BOX %02d  ·  APEX MOTORSPORT GT", boxNum), Enum.NormalId.Left, C.whiteLine)
	part("PitFluorescent", Vector3.new(0.2, 0.3, 18), garageCF * CFrame.new(-18.2, 11.5, 0), C.whiteLine, Enum.Material.Neon, scene, false)
end

-- Grandstands
for row = 0, 6 do
	local standCF = gantryBase * CFrame.new(-52 - row * 3.2, row * 1.8 + 1, 35)
	part("GrandstandTier", Vector3.new(3.5, 1.8, 110), standCF, C.armco, Enum.Material.Concrete, scene, true)
	for seat = 0, 32 do
		part("Seat", Vector3.new(1.8, 0.6, 2.6), standCF * CFrame.new(0, 1.2, -50 + seat * 3.1), (seat + row) % 3 == 0 and C.kerbRed or C.armcoDark, Enum.Material.SmoothPlastic, scene, false)
	end
end
part("GrandstandCanopy", Vector3.new(32, 0.6, 120), gantryBase * CFrame.new(-62, 19, 35), C.armcoDark, Enum.Material.Metal, scene, false)

-- High-Mast Stadium LED Floodlight Towers
for i = 1, #samples, 18 do
	local nextP = samples[i % #samples + 1]
	local mastCF = CFrame.lookAt(samples[i], nextP) * CFrame.new(38, 0, 0)
	part("FloodlightPylon", Vector3.new(0.6, 22, 0.6), mastCF * CFrame.new(0, 10, 0), C.armco, Enum.Material.Metal, scene, false)
	part("FloodlightBank", Vector3.new(4.8, 0.7, 2.0), mastCF * CFrame.new(0, 21, 0), C.armcoDark, Enum.Material.Metal, scene, false)
	part("FloodlightLEDs", Vector3.new(4.4, 0.2, 1.6), mastCF * CFrame.new(0, 20.6, 0), C.whiteLine, Enum.Material.Neon, scene, false)
end

--------------------------------------------------------------------------------
-- LIGHTING & PERCEPTUAL REALISM STACK: ROBLOX FUTURE LIGHTING
--------------------------------------------------------------------------------
local lighting = game:GetService("Lighting")
lighting.Technology = Enum.Technology.Future
lighting.ClockTime = 16.7
lighting.Brightness = 2.4
lighting.ExposureCompensation = 0.08
lighting.ShadowSoftness = 0.12
lighting.GlobalShadows = true
lighting.Ambient = Color3.fromRGB(70, 80, 95)
lighting.OutdoorAmbient = Color3.fromRGB(110, 122, 138)
lighting.EnvironmentDiffuseScale = 0.75
lighting.EnvironmentSpecularScale = 0.95

for _, v in ipairs(lighting:GetChildren()) do
	if v:IsA("PostEffect") then v.Enabled = false end
end

local atmosphere = lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
atmosphere.Name = "GT7Atmosphere"
atmosphere.Density = 0.20
atmosphere.Offset = 0.10
atmosphere.Haze = 0.55
atmosphere.Glare = 0.32
atmosphere.Color = Color3.fromRGB(205, 222, 242)
atmosphere.Decay = Color3.fromRGB(120, 140, 172)
atmosphere.Parent = lighting

local grade = lighting:FindFirstChild("GT7ColorGrade") or Instance.new("ColorCorrectionEffect")
grade.Name = "GT7ColorGrade"
grade.Contrast = 0.16
grade.Saturation = 0.05
grade.TintColor = Color3.fromRGB(254, 251, 246)
grade.Enabled = true
grade.Parent = lighting

local bloom = lighting:FindFirstChild("GT7Bloom") or Instance.new("BloomEffect")
bloom.Name = "GT7Bloom"
bloom.Intensity = 0.45
bloom.Size = 18
bloom.Threshold = 1.22
bloom.Enabled = true
bloom.Parent = lighting

local sunRays = lighting:FindFirstChild("GT7SunRays") or Instance.new("SunRaysEffect")
sunRays.Name = "GT7SunRays"
sunRays.Intensity = 0.08
sunRays.Spread = 0.65
sunRays.Enabled = true
sunRays.Parent = lighting

for _, p in ipairs(world.BoostPads:GetChildren()) do
	if p:IsA("BasePart") then
		p.Color = Color3.fromRGB(0, 215, 255)
		p.Material = Enum.Material.Neon
	end
end

world:SetAttribute("AlpinePresentationVersion", 3)
return {
	roads = roadCount,
	scenery = #scene:GetChildren(),
	backup = backup.Name,
	status = "Gran Turismo 7 visual standard installed; zero grass on track; terrain carved clean",
}
