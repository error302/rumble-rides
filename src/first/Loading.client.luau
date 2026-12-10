-- Gran Turismo 7 Inspired Loading Screen: Technical circuit dossier, vehicle spec sheet, and telemetry stage verification.
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
player:SetAttribute("BootLoading", true)

local Kit = require(script.Parent:WaitForChild("FrontendKit"))
local CircuitMotion = require(script.Parent:WaitForChild("CircuitMotion"))
local Layout = require(script.Parent:WaitForChild("FrontendLayout"))
local C = Kit.C

local gui = Kit.new("ScreenGui", player:WaitForChild("PlayerGui"), {
	Name = "ApexLoading",
	IgnoreGuiInset = true,
	ScreenInsets = Enum.ScreenInsets.None,
	ClipToDeviceSafeArea = false,
	ResetOnSpawn = false,
	DisplayOrder = 100,
	ZIndexBehavior = Enum.ZIndexBehavior.Global,
})

local root = Kit.new("CanvasGroup", gui, {
	Name = "Backdrop",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(9, 11, 15),
	BorderSizePixel = 0,
})

Kit.new("TextButton", root, {
	Name = "InputShield",
	Size = UDim2.fromScale(1, 1),
	Text = "",
	BackgroundTransparency = 1,
	AutoButtonColor = false,
	Selectable = false,
	Modal = true,
})

ReplicatedFirst:RemoveDefaultLoadingScreen()

-- Background cinematic artwork with luxury dark gradient overlay
local artwork = Kit.new("ImageLabel", root, {
	Name = "CinematicArt",
	Size = UDim2.fromScale(1, 1),
	Image = "rbxassetid://106943182362288",
	BackgroundColor3 = Color3.fromRGB(9, 11, 15),
	BorderSizePixel = 0,
	ScaleType = Enum.ScaleType.Crop,
	ImageTransparency = 0.45,
})

local topVignette = Kit.new("Frame", root, {
	Name = "TopShade",
	Size = UDim2.new(1, 0, 0, 110),
	BackgroundColor3 = Color3.fromRGB(8, 10, 14),
	BorderSizePixel = 0,
})
Kit.new("UIGradient", topVignette, {
	Rotation = 90,
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.1),
		NumberSequenceKeypoint.new(0.6, 0.5),
		NumberSequenceKeypoint.new(1, 1),
	}),
})

local shade = Kit.new("Frame", root, {
	Name = "BottomShade",
	Size = UDim2.fromScale(1, 0.55),
	Position = UDim2.fromScale(0, 0.45),
	BackgroundColor3 = Color3.fromRGB(8, 10, 14),
	BorderSizePixel = 0,
})
Kit.new("UIGradient", shade, {
	Rotation = 90,
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.35, 0.2),
		NumberSequenceKeypoint.new(1, 0),
	}),
})

local canvas, scale = Kit.canvas(root)

-- 3D Track wireframe animation
local circuitMotion = CircuitMotion.mount(canvas, player)

-- Top Gran Turismo Header Banner
local brandBadge = Kit.text(canvas, "BrandBadge", "APEX COAST", 18, Color3.fromRGB(250, 252, 255), Enum.Font.GothamBlack)
local championshipTag = Kit.text(canvas, "Edition", "WORLD MOTORSPORT CHAMPIONSHIP", 11, Color3.fromRGB(235, 45, 45), Enum.Font.GothamBold)
local accent = Kit.line(canvas, "Accent", Color3.fromRGB(235, 45, 45))

local weatherTelemetry = Kit.text(canvas, "Weather", "WEATHER: CLEAR / SUNNY   ·   AIR: 24°C   ·   TRACK: 38°C", 11, Color3.fromRGB(158, 170, 185), Enum.Font.GothamMedium)
weatherTelemetry.TextXAlignment = Enum.TextXAlignment.Right

-- Technical Circuit Dossier Card (Left / Center)
local circuitCard = Kit.new("Frame", canvas, {
	Name = "CircuitDossier",
	BackgroundColor3 = Color3.fromRGB(16, 20, 26),
	BackgroundTransparency = 0.4,
	BorderSizePixel = 0,
})
Kit.new("UICorner", circuitCard, { CornerRadius = UDim.new(0, 4) })
Kit.new("UIStroke", circuitCard, { Color = Color3.fromRGB(48, 56, 68), Thickness = 1, Transparency = 0.4 })

local circuitCat = Kit.text(circuitCard, "Category", "GRAND PRIX CIRCUIT DOSSIER", 10, Color3.fromRGB(235, 45, 45), Enum.Font.GothamBold)
local title = Kit.text(circuitCard, "Title", "AUTODROMO NAZIONALE MONZA", 24, Color3.fromRGB(250, 252, 255), Enum.Font.GothamBlack)
local subtitle = Kit.text(circuitCard, "Subtitle", "5.793 km  ·  11 Turns  ·  Longest Straight 1,120 m", 12, Color3.fromRGB(158, 170, 185))

local trackData = Kit.text(circuitCard, "TrackData", "ELEVATION DELTA: +18.5 m   ·   ALL-TIME RECORD: 1:18.887 (Gr.3)", 11, Color3.fromRGB(0, 215, 255), Enum.Font.RobotoMono)

-- Vehicle Specification Card (Right / Compact)
local carCard = Kit.new("Frame", canvas, {
	Name = "VehicleCard",
	BackgroundColor3 = Color3.fromRGB(16, 20, 26),
	BackgroundTransparency = 0.4,
	BorderSizePixel = 0,
})
Kit.new("UICorner", carCard, { CornerRadius = UDim.new(0, 4) })
Kit.new("UIStroke", carCard, { Color = Color3.fromRGB(48, 56, 68), Thickness = 1, Transparency = 0.4 })

local carCat = Kit.text(carCard, "CarCategory", "ENTRY VEHICLE SPECIFICATIONS", 10, Color3.fromRGB(255, 195, 0), Enum.Font.GothamBold)
local carName = Kit.text(carCard, "CarName", "KISIWA K1", 20, Color3.fromRGB(250, 252, 255), Enum.Font.GothamBlack)
local carSpecs = Kit.text(carCard, "CarSpecs", "208 HP / 7,200 RPM  ·  FF FWD  ·  1,240 kg  ·  0-100: 5.6s", 11, Color3.fromRGB(158, 170, 185), Enum.Font.RobotoMono)

-- Bottom Loading Telemetry & Progress
local status = Kit.text(canvas, "Status", "SYNCHRONIZING CIRCUIT TELEMETRY...", 13, Color3.fromRGB(250, 252, 255), Enum.Font.GothamBold)
local stage = Kit.text(canvas, "Stage", "0 / 4 STAGES READY  [ 0% ]", 12, Color3.fromRGB(158, 170, 185), Enum.Font.RobotoMono)
stage.TextXAlignment = Enum.TextXAlignment.Right

local track = Kit.line(canvas, "ProgressTrack", Color3.fromRGB(36, 42, 52))
local fill = Kit.line(track, "Progress", Color3.fromRGB(235, 45, 45))
fill.Size = UDim2.fromScale(0, 1)

local proTips = {
	"PRO TIP: Different cars handle differently. Try tuning your suspension for better control.",
	"PRO TIP: Feather the throttle through sharp hairpins to maintain tire grip.",
	"PRO TIP: Drafting directly behind opponents builds DRS slipstream for high-speed overtaking.",
	"PRO TIP: Visit the garage to configure custom liveries and performance tunes.",
	"PRO TIP: Explore the mountain pass and coastal cliffs to discover hidden drift zones.",
}
local tip = Kit.text(canvas, "Tip", proTips[1], 12, Color3.fromRGB(240, 245, 250), Enum.Font.GothamMedium)
tip.Visible = true

task.spawn(function()
	local tipIndex = 1
	while true do
		task.wait(4.5)
		if leaving then break end
		tipIndex = (tipIndex % #proTips) + 1
		local fadeOut = TweenService:Create(tip, TweenInfo.new(0.3), { TextTransparency = 1 })
		fadeOut:Play()
		fadeOut.Completed:Wait()
		tip.Text = proTips[tipIndex]
		local fadeIn = TweenService:Create(tip, TweenInfo.new(0.3), { TextTransparency = 0 })
		fadeIn:Play()
	end
end)

local action = Kit.button(canvas, "ContinueButton", "ENTER CIRCUIT  →", true)
action.Visible = false

local ready, running, leaving = false, false, false
local lastViewport = Vector2.zero

local function layout(viewport)
	local w, h = Kit.safeCanvas(canvas, scale, gui)
	if w < 1 or h < 1 then return end
	local l = Layout.calculate(w, h)
	canvas.Size = UDim2.fromOffset(w, h)
	scale.Scale = 1
	artwork.ScaleType = (l.mode == "portrait") and Enum.ScaleType.Fit or Enum.ScaleType.Crop

	local x = l.pad
	local portrait = l.mode == "portrait"
	local compact = l.mode == "compact"

	-- Top Header
	Kit.box(brandBadge, x, 18, 160, 22)
	Kit.box(championshipTag, x + 165, 23, 240, 16)
	championshipTag.Visible = not portrait
	Kit.box(accent, x, 44, 42, 2)
	weatherTelemetry.Visible = not portrait and not compact
	Kit.box(weatherTelemetry, w - x - 380, 20, 380, 20)

	-- 3D Wireframe Sculpture
	local motionW = portrait and 140 or (compact and 160 or 220)
	local motionH = portrait and 80 or (compact and 90 or 120)
	Kit.box(circuitMotion, w - x - motionW, portrait and 56 or 64, motionW, motionH)

	-- Cards Layout
	if portrait then
		circuitCard.Visible = true
		carCard.Visible = false
		Kit.box(circuitCard, x, h - 290, w - x * 2, 110)
		Kit.box(circuitCat, 12, 8, w - x * 2 - 24, 14)
		Kit.box(title, 12, 24, w - x * 2 - 24, 30)
		title.TextSize = 18
		Kit.box(subtitle, 12, 56, w - x * 2 - 24, 18)
		Kit.box(trackData, 12, 78, w - x * 2 - 24, 18)
		trackData.TextSize = 9
	elseif compact then
		circuitCard.Visible = true
		carCard.Visible = false
		Kit.box(circuitCard, x, h - 210, w - x * 2, 88)
		Kit.box(circuitCat, 12, 8, w - x * 2 - 24, 14)
		Kit.box(title, 12, 24, w - x * 2 - 24, 28)
		title.TextSize = 20
		Kit.box(subtitle, 12, 54, w - x * 2 - 24, 16)
		trackData.Visible = false
	else
		circuitCard.Visible = true
		carCard.Visible = true
		local cardWidth = math.floor((w - x * 2 - 20) / 2)
		Kit.box(circuitCard, x, h - 230, cardWidth, 102)
		Kit.box(circuitCat, 14, 8, cardWidth - 28, 14)
		Kit.box(title, 14, 24, cardWidth - 28, 30)
		title.TextSize = 22
		Kit.box(subtitle, 14, 56, cardWidth - 28, 18)
		Kit.box(trackData, 14, 76, cardWidth - 28, 18)
		trackData.Visible = true

		Kit.box(carCard, x + cardWidth + 20, h - 230, cardWidth, 102)
		Kit.box(carCat, 14, 8, cardWidth - 28, 14)
		Kit.box(carName, 14, 24, cardWidth - 28, 30)
		Kit.box(carSpecs, 14, 58, cardWidth - 28, 22)
	end

	-- Bottom Telemetry & Progress
	Kit.box(tip, x, h - (portrait and 175 or 134), w - x * 2, 20)
	tip.TextSize = portrait and 10 or 12

	Kit.box(status, x, h - (portrait and 150 or 108), w - x * 2, 20)
	status.TextSize = portrait and 11 or 12

	stage.Visible = not portrait
	Kit.box(stage, w - x - 220, h - 108, 220, 20)

	Kit.box(track, table.unpack(l.progress))
	Kit.box(action, table.unpack(l.continue))
	action.TextSize = 16

	gui:SetAttribute("Layout", l.mode)
end

local render = RunService.RenderStepped:Connect(function()
	local world = workspace:FindFirstChild("ApexCoastWorld") or workspace:FindFirstChild("RumbleRidesWorld")
	if world then
		local trackAttr = world:GetAttribute("TrackName")
		if trackAttr then
			title.Text = string.upper(trackAttr)
		end
	end
	local size = root.AbsoluteSize
	if size ~= lastViewport then
		lastViewport = size
		layout(size)
	end
end)

local function selectAction()
	if UIS.GamepadEnabled and action.Visible then
		GuiService.SelectedObject = action
	end
end
local inputConnection = UIS.LastInputTypeChanged:Connect(function(kind)
	if tostring(kind):find("Gamepad") then selectAction() end
end)

local function finish()
	if not ready or leaving then return end
	leaving = true
	action.Interactable = false
	GuiService.SelectedObject = nil
	local fade = TweenService:Create(root, TweenInfo.new(player:GetAttribute("ReducedMotion") and 0 or 0.25), { GroupTransparency = 1 })
	fade:Play()
	fade.Completed:Wait()
	render:Disconnect()
	inputConnection:Disconnect()
	gui:Destroy()
	player:SetAttribute("BootLoading", false)
end

local function awaitCondition(predicate, seconds)
	local deadline = os.clock() + seconds
	repeat
		if predicate() then return true end
		task.wait(0.05)
	until os.clock() >= deadline
	return false
end

local function load()
	if running or leaving then return end
	running = true
	ready = false
	action.Visible = false
	fill.Size = UDim2.fromScale(0, 1)

	local steps = {
		{ "[01/04] SYNCHRONIZING REAL-TIME CIRCUIT TELEMETRY", function() return game:IsLoaded() end },
		{ "[02/04] PREPARING STARTING GRID & PADDOCK SENSORS", function() return (workspace:FindFirstChild("ApexCoastWorld") or workspace:FindFirstChild("RumbleRidesWorld")) ~= nil end },
		{ "[03/04] CONNECTING HIGH-SPEED TIMING TRANSPONDERS", function()
			local s = RS:FindFirstChild("ApexCoast") or RS:FindFirstChild("RumbleRides")
			local remotes = s and s:FindFirstChild("Remotes")
			return remotes and remotes:FindFirstChild("JoinRace") and remotes:FindFirstChild("JoinStatus")
		end },
		{ "[04/04] FINALIZING VEHICLE TELEMETRY & GARAGE", function() return player:GetAttribute("FrontendReady") == true end },
	}

	for i, step in ipairs(steps) do
		status.Text = step[1]
		local pct = math.floor(((i - 1) / #steps) * 100)
		stage.Text = string.format("LOADING WORLD... %d%%", pct)
		gui:SetAttribute("Stage", i)

		if not awaitCondition(step[2], 20) then
			status.Text = "CIRCUIT TELEMETRY DELAYED. RETRYING..."
			action.Text = "RETRY"
			action.Visible = true
			gui:SetAttribute("State", "timeout")
			running = false
			selectAction()
			return
		end

		fill.Size = UDim2.fromScale(i / #steps, 1)
	end

	ready = true
	running = false
	status.Text = "CIRCUIT & TELEMETRY READY. ALL SYSTEMS GO."
	stage.Text = "LOADING WORLD... 100%"
	action.Text = "ENTER CIRCUIT  →"
	action.Visible = true
	gui:SetAttribute("State", "ready")
	selectAction()
end

action.Activated:Connect(function()
	if ready then finish() else task.spawn(load) end
end)
task.spawn(load)
