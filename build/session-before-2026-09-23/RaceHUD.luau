--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui") :: PlayerGui

local RumbleRidesShared = ReplicatedStorage:WaitForChild("RumbleRides")
local Remotes = RumbleRidesShared:WaitForChild("Remotes") :: Folder

local countdownRemote = Remotes:WaitForChild("CountdownTick") :: RemoteEvent
local progressRemote = Remotes:WaitForChild("ProgressUpdated") :: RemoteEvent
local raceFinishedRemote = Remotes:WaitForChild("RaceFinished") :: RemoteEvent
local powerUpAwardedRemote = Remotes:WaitForChild("PowerUpAwarded") :: RemoteEvent
local powerUpEffectRemote = Remotes:FindFirstChild("PowerUpEffect") :: RemoteEvent?
if not powerUpEffectRemote then
	powerUpEffectRemote = Remotes:WaitForChild("PowerUpEffect", 5) :: RemoteEvent
end

local Workspace = game:GetService("Workspace")

-- ─── Theme Constants ───
local THEME = {
	BgDark = Color3.fromRGB(12, 14, 18),
	BgPanel = Color3.fromRGB(18, 20, 26),
	Accent = Color3.fromRGB(0, 163, 255),
	AccentDim = Color3.fromRGB(0, 100, 180),
	Gold = Color3.fromRGB(255, 200, 60),
	White = Color3.fromRGB(240, 242, 248),
	Gray = Color3.fromRGB(140, 145, 155),
	GrayDim = Color3.fromRGB(80, 85, 95),
	Green = Color3.fromRGB(80, 230, 130),
	Red = Color3.fromRGB(255, 70, 70),
	Stroke = Color3.fromRGB(40, 44, 54),
}

-- ─── Helper: create a styled panel ───
local function makePanel(parent: Instance, name: string, size: UDim2, pos: UDim2)
	local f = Instance.new("Frame")
	f.Name = name
	f.Size = size
	f.Position = pos
	f.BackgroundColor3 = THEME.BgPanel
	f.BackgroundTransparency = 0.15
	f.BorderSizePixel = 0
	f.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = f

	local stroke = Instance.new("UIStroke")
	stroke.Color = THEME.Stroke
	stroke.Thickness = 1
	stroke.Transparency = 0.3
	stroke.Parent = f

	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 26, 34)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 16, 22)),
	})
	grad.Rotation = 90
	grad.Parent = f

	return f
end

-- ─── Helper: create a styled label ───
local function makeLabel(parent: Instance, name: string, size: UDim2, pos: UDim2, text: string, color: Color3, font: Enum.Font, textSize: number)
	local l = Instance.new("TextLabel")
	l.Name = name
	l.Size = size
	l.Position = pos
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = color
	l.Font = font
	l.TextSize = textSize
	l.TextXAlignment = Enum.TextXAlignment.Center
	l.TextYAlignment = Enum.TextYAlignment.Center
	l.Parent = parent
	return l
end

-- Track race start time for lap timer
local raceStartTime = 0
local currentLapStartTime = 0
local bestLapTime: number? = nil
local lastLapTime: number? = nil

-- Build ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RumbleRidesHUD"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.IgnoreGuiInset = true
screenGui.Parent = PlayerGui
local function updateVisibility()
	screenGui.Enabled = LocalPlayer:GetAttribute("FrontendOpen") == false
end
LocalPlayer:GetAttributeChangedSignal("FrontendOpen"):Connect(updateVisibility)
updateVisibility()

-- Main HUD Container
local hudFrame = Instance.new("Frame")
hudFrame.Name = "HUDFrame"
hudFrame.Size = UDim2.new(1, 0, 1, 0)
hudFrame.BackgroundTransparency = 1
hudFrame.Parent = screenGui

-- ═══════════════════════════════════════════════════
-- 1. POSITION PANEL (Top Left) — GT-style clean card
-- ═══════════════════════════════════════════════════
local posFrame = makePanel(hudFrame, "PositionFrame", UDim2.new(0, 150, 0, 72), UDim2.new(0, 20, 0, 20))

local posPadding = Instance.new("UIPadding")
posPadding.PaddingLeft = UDim.new(0, 14)
posPadding.PaddingRight = UDim.new(0, 14)
posPadding.PaddingTop = UDim.new(0, 8)
posPadding.PaddingBottom = UDim.new(0, 8)
posPadding.Parent = posFrame

local posLayout = Instance.new("UIListLayout")
posLayout.FillDirection = Enum.FillDirection.Horizontal
posLayout.VerticalAlignment = Enum.VerticalAlignment.Center
posLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
posLayout.Padding = UDim.new(0, 10)
posLayout.Parent = posFrame

-- Large position number
local posNumber = Instance.new("TextLabel")
posNumber.Name = "PositionNumber"
posNumber.Size = UDim2.new(0, 50, 1, 0)
posNumber.BackgroundTransparency = 1
posNumber.Text = "1"
posNumber.TextColor3 = THEME.White
posNumber.Font = Enum.Font.GothamBlack
posNumber.TextSize = 42
posNumber.TextXAlignment = Enum.TextXAlignment.Left
posNumber.Parent = posFrame

-- Right side: ordinal + label
local posInfo = Instance.new("Frame")
posInfo.Name = "PosInfo"
posInfo.Size = UDim2.new(1, -60, 1, 0)
posInfo.BackgroundTransparency = 1
posInfo.Parent = posFrame

local posInfoLayout = Instance.new("UIListLayout")
posInfoLayout.VerticalAlignment = Enum.VerticalAlignment.Center
posInfoLayout.Padding = UDim.new(0, 0)
posInfoLayout.Parent = posInfo

local posOrdinal = makeLabel(posInfo, "Ordinal", UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 0, 0), "ST", THEME.Accent, Enum.Font.GothamBold, 14)
posOrdinal.TextXAlignment = Enum.TextXAlignment.Left

local posLabel = makeLabel(posInfo, "Label", UDim2.new(1, 0, 0, 16), UDim2.new(0, 0, 0, 0), "POSITION", THEME.Gray, Enum.Font.GothamMedium, 10)
posLabel.TextXAlignment = Enum.TextXAlignment.Left

-- Total racers sub-label
local totalRacersLabel = makeLabel(posFrame, "TotalRacers", UDim2.new(0, 40, 0, 16), UDim2.new(1, -44, 0, 4), "/8", THEME.GrayDim, Enum.Font.GothamMedium, 10)

-- ═══════════════════════════════════════════════════
-- 2. LAP COUNTER (Top Right) — Minimalist
-- ═══════════════════════════════════════════════════
local lapFrame = makePanel(hudFrame, "LapFrame", UDim2.new(0, 130, 0, 56), UDim2.new(1, -150, 0, 20))

local lapLayout = Instance.new("UIListLayout")
lapLayout.VerticalAlignment = Enum.VerticalAlignment.Center
lapLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
lapLayout.Padding = UDim.new(0, 2)
lapLayout.Parent = lapFrame

local lapHeader = makeLabel(lapFrame, "LapHeader", UDim2.new(1, 0, 0, 14), UDim2.new(0, 0, 0, 0), "LAP", THEME.Gray, Enum.Font.GothamMedium, 10)

local lapLabel = makeLabel(lapFrame, "LapText", UDim2.new(1, 0, 0, 28), UDim2.new(0, 0, 0, 0), "1 / 3", THEME.White, Enum.Font.GothamBlack, 24)

-- ═══════════════════════════════════════════════════
-- 3. LAP TIMER (Top Center) — Professional timing
-- ═══════════════════════════════════════════════════
local timerFrame = makePanel(hudFrame, "TimerFrame", UDim2.new(0, 200, 0, 64), UDim2.new(0.5, -100, 0, 20))

local timerLayout = Instance.new("UIListLayout")
timerLayout.VerticalAlignment = Enum.VerticalAlignment.Center
timerLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
timerLayout.Padding = UDim.new(0, 1)
timerLayout.Parent = timerFrame

local timerLabel = makeLabel(timerFrame, "TimerText", UDim2.new(1, 0, 0, 32), UDim2.new(0, 0, 0, 0), "0:00.0", THEME.White, Enum.Font.RobotoMono, 26)

local bestLapLabel = makeLabel(timerFrame, "BestLapText", UDim2.new(1, 0, 0, 16), UDim2.new(0, 0, 0, 0), "BEST --:--", THEME.Gold, Enum.Font.GothamMedium, 11)

-- ═══════════════════════════════════════════════════
-- 4. POWER-UP SLOT (Bottom Left) — Glowing card
-- ═══════════════════════════════════════════════════
local itemBox = Instance.new("Frame")
itemBox.Name = "ItemBox"
itemBox.Size = UDim2.new(0, 110, 0, 110)
itemBox.Position = UDim2.new(0, 20, 1, -134)
itemBox.BackgroundColor3 = THEME.BgPanel
itemBox.BackgroundTransparency = 0.1
itemBox.BorderSizePixel = 0
itemBox.Parent = hudFrame

local itemCorner = Instance.new("UICorner")
itemCorner.CornerRadius = UDim.new(0, 8)
itemCorner.Parent = itemBox

local itemGrad = Instance.new("UIGradient")
itemGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 30, 38)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 18, 24)),
})
itemGrad.Rotation = 90
itemGrad.Parent = itemBox

local itemStroke = Instance.new("UIStroke")
itemStroke.Name = "GlowStroke"
itemStroke.Color = THEME.GrayDim
itemStroke.Thickness = 2
itemStroke.Transparency = 0.5
itemStroke.Parent = itemBox

-- Item icon area
local itemIcon = Instance.new("TextLabel")
itemIcon.Name = "ItemIcon"
itemIcon.Size = UDim2.new(1, 0, 0, 50)
itemIcon.Position = UDim2.new(0, 0, 0, 12)
itemIcon.BackgroundTransparency = 1
itemIcon.Text = ""
itemIcon.TextColor3 = THEME.White
itemIcon.Font = Enum.Font.GothamBlack
itemIcon.TextSize = 28
itemIcon.Parent = itemBox

-- Item name
local itemLabel = Instance.new("TextLabel")
itemLabel.Name = "ItemName"
itemLabel.Size = UDim2.new(1, -10, 0, 20)
itemLabel.Position = UDim2.new(0, 5, 0, 62)
itemLabel.BackgroundTransparency = 1
itemLabel.Text = "EMPTY"
itemLabel.TextColor3 = THEME.Gray
itemLabel.Font = Enum.Font.GothamBold
itemLabel.TextSize = 12
itemLabel.Parent = itemBox

-- Prompt below box
local itemPrompt = Instance.new("TextLabel")
itemPrompt.Name = "PromptText"
itemPrompt.Size = UDim2.new(1, 0, 0, 20)
itemPrompt.Position = UDim2.new(0, 0, 1, 6)
itemPrompt.BackgroundTransparency = 1
itemPrompt.Text = "PRESS  E"
itemPrompt.TextColor3 = THEME.Accent
itemPrompt.Font = Enum.Font.GothamBold
itemPrompt.TextSize = 11
itemPrompt.Visible = false
itemPrompt.Parent = itemBox

-- ═══════════════════════════════════════════════════
-- 5. SPEEDOMETER (Bottom Right) — GT-style gauge
-- ═══════════════════════════════════════════════════
local speedContainer = Instance.new("Frame")
speedContainer.Name = "SpeedContainer"
speedContainer.Size = UDim2.new(0, 180, 0, 120)
speedContainer.Position = UDim2.new(1, -200, 1, -140)
speedContainer.BackgroundTransparency = 1
speedContainer.Parent = hudFrame

-- Background panel
local speedPanel = makePanel(speedContainer, "SpeedPanel", UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0))

-- Speed gauge arc (using a frame with clip)
local gaugeHolder = Instance.new("Frame")
gaugeHolder.Name = "GaugeHolder"
gaugeHolder.Size = UDim2.new(0, 140, 0, 70)
gaugeHolder.Position = UDim2.new(0.5, -70, 0, 8)
gaugeHolder.BackgroundTransparency = 1
gaugeHolder.Parent = speedPanel

-- Background arc (full)
local arcBg = Instance.new("Frame")
arcBg.Name = "ArcBg"
arcBg.Size = UDim2.new(1, 0, 1, 0)
arcBg.BackgroundTransparency = 1
arcBg.Parent = gaugeHolder

-- Draw arc using multiple thin frames (tick marks)
local tickCount = 21
local tickParent = Instance.new("Frame")
tickParent.Name = "Ticks"
tickParent.Size = UDim2.new(1, 0, 1, 0)
tickParent.BackgroundTransparency = 1
tickParent.Parent = gaugeHolder

local tickMarks = {}
for i = 0, tickCount - 1 do
	local angle = math.rad(180 + (i / (tickCount - 1)) * 180)
	local radius = 58
	local cx, cy = 70, 60
	local x = cx + math.cos(angle) * radius
	local y = cy + math.sin(angle) * radius

	local tick = Instance.new("Frame")
	tick.Name = "Tick" .. tostring(i)
	tick.Size = UDim2.new(0, 2, 0, i % 5 == 0 and 12 or 7)
	tick.Position = UDim2.new(0, x - 1, 0, y - (i % 5 == 0 and 6 or 3.5))
	tick.BackgroundColor3 = i % 5 == 0 and THEME.Gray or THEME.GrayDim
	tick.BorderSizePixel = 0
	tick.Parent = tickParent

	-- Rotate tick to point outward
	tick.Rotation = math.deg(angle) + 90

	table.insert(tickMarks, tick)
end

-- Active arc fill (colored ticks that light up based on speed)
local activeTickParent = Instance.new("Frame")
activeTickParent.Name = "ActiveTicks"
activeTickParent.Size = UDim2.new(1, 0, 1, 0)
activeTickParent.BackgroundTransparency = 1
activeTickParent.Parent = gaugeHolder

local activeTicks = {}
for i = 0, tickCount - 1 do
	local angle = math.rad(180 + (i / (tickCount - 1)) * 180)
	local radius = 58
	local cx, cy = 70, 60
	local x = cx + math.cos(angle) * radius
	local y = cy + math.sin(angle) * radius

	local tick = Instance.new("Frame")
	tick.Name = "ActiveTick" .. tostring(i)
	tick.Size = UDim2.new(0, 2, 0, i % 5 == 0 and 12 or 7)
	tick.Position = UDim2.new(0, x - 1, 0, y - (i % 5 == 0 and 6 or 3.5))
	tick.BackgroundColor3 = THEME.Accent
	tick.BorderSizePixel = 0
	tick.Parent = activeTickParent
	tick.Rotation = math.deg(angle) + 90
	tick.Visible = false

	table.insert(activeTicks, tick)
end

-- Speed number
local speedLabel = Instance.new("TextLabel")
speedLabel.Name = "SpeedText"
speedLabel.Size = UDim2.new(1, 0, 0, 36)
speedLabel.Position = UDim2.new(0, 0, 0, 38)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "0"
speedLabel.TextColor3 = THEME.White
speedLabel.Font = Enum.Font.GothamBlack
speedLabel.TextSize = 32
speedLabel.Parent = speedPanel

-- Speed unit
local speedUnitLabel = Instance.new("TextLabel")
speedUnitLabel.Name = "SpeedUnit"
speedUnitLabel.Size = UDim2.new(1, 0, 0, 14)
speedUnitLabel.Position = UDim2.new(0, 0, 0, 76)
speedUnitLabel.BackgroundTransparency = 1
speedUnitLabel.Text = "SPS"
speedUnitLabel.TextColor3 = THEME.Gray
speedUnitLabel.Font = Enum.Font.GothamMedium
speedUnitLabel.TextSize = 10
speedUnitLabel.Parent = speedPanel

-- ═══════════════════════════════════════════════════
-- 6. COUNTDOWN BANNER (Center) — Cinematic
-- ═══════════════════════════════════════════════════
local bannerLabel = Instance.new("TextLabel")
bannerLabel.Name = "CountdownBanner"
bannerLabel.Size = UDim2.new(0, 600, 0, 150)
bannerLabel.Position = UDim2.new(0.5, -300, 0.35, -75)
bannerLabel.BackgroundTransparency = 1
bannerLabel.Text = ""
bannerLabel.TextColor3 = THEME.White
bannerLabel.TextScaled = true
bannerLabel.Font = Enum.Font.GothamBlack
bannerLabel.Visible = false
bannerLabel.Parent = hudFrame

local bannerStroke = Instance.new("UIStroke")
bannerStroke.Color = Color3.fromRGB(0, 0, 0)
bannerStroke.Thickness = 4
bannerStroke.Transparency = 0.3
bannerStroke.Parent = bannerLabel

-- Banner subtitle (for race finish)
local bannerSub = Instance.new("TextLabel")
bannerSub.Name = "BannerSub"
bannerSub.Size = UDim2.new(0, 400, 0, 30)
bannerSub.Position = UDim2.new(0.5, -200, 0, 160)
bannerSub.BackgroundTransparency = 1
bannerSub.Text = ""
bannerSub.TextColor3 = THEME.Gray
bannerSub.Font = Enum.Font.GothamMedium
bannerSub.TextSize = 16
bannerSub.Visible = false
bannerSub.Parent = hudFrame

-- ═══════════════════════════════════════════════════
-- 7. POSITION BAR (Top Center, below timer) — GT-style standings
-- ═══════════════════════════════════════════════════
local standingsFrame = Instance.new("Frame")
standingsFrame.Name = "StandingsBar"
standingsFrame.Size = UDim2.new(0, 260, 0, 0)
standingsFrame.Position = UDim2.new(0.5, -130, 0, 90)
standingsFrame.BackgroundTransparency = 1
standingsFrame.Parent = hudFrame

local standingsList = Instance.new("UIListLayout")
standingsList.SortOrder = Enum.SortOrder.LayoutOrder
standingsList.Padding = UDim.new(0, 2)
standingsList.Parent = standingsFrame

-- Function to create/update standings rows
local standingsRows = {}
local function updateStandings(standingsData)
	if not standingsData then return end
	-- Clear old rows
	for _, row in ipairs(standingsRows) do
		row:Destroy()
	end
	table.clear(standingsRows)

	for _, entry in ipairs(standingsData) do
		local row = Instance.new("Frame")
		row.Name = "Racer" .. tostring(entry.Rank)
		row.Size = UDim2.new(1, 0, 0, 22)
		row.BackgroundColor3 = entry.IsLocal and THEME.Accent or THEME.BgPanel
		row.BackgroundTransparency = entry.IsLocal and 0.7 or 0.85
		row.BorderSizePixel = 0
		row.LayoutOrder = entry.Rank
		row.Parent = standingsFrame

		local rowCorner = Instance.new("UICorner")
		rowCorner.CornerRadius = UDim.new(0, 4)
		rowCorner.Parent = row

		-- Rank number
		local rankLabel = Instance.new("TextLabel")
		rankLabel.Size = UDim2.new(0, 24, 1, 0)
		rankLabel.BackgroundTransparency = 1
		rankLabel.Text = tostring(entry.Rank)
		rankLabel.TextColor3 = entry.IsLocal and THEME.White or THEME.Gray
		rankLabel.Font = Enum.Font.GothamBold
		rankLabel.TextSize = 12
		rankLabel.Parent = row

		-- Name
		local nameLabel = Instance.new("TextLabel")
		nameLabel.Size = UDim2.new(1, -50, 1, 0)
		nameLabel.Position = UDim2.new(0, 28, 0, 0)
		nameLabel.BackgroundTransparency = 1
		nameLabel.Text = entry.Name
		nameLabel.TextColor3 = entry.IsLocal and THEME.White or THEME.Gray
		nameLabel.Font = Enum.Font.GothamMedium
		nameLabel.TextSize = 11
		nameLabel.TextXAlignment = Enum.TextXAlignment.Left
		nameLabel.Parent = row

		-- Finished indicator
		if entry.Finished then
			local finishIcon = Instance.new("TextLabel")
			finishIcon.Size = UDim2.new(0, 20, 1, 0)
			finishIcon.Position = UDim2.new(1, -24, 0, 0)
			finishIcon.BackgroundTransparency = 1
			finishIcon.Text = "✓"
			finishIcon.TextColor3 = THEME.Green
			finishIcon.Font = Enum.Font.GothamBold
			finishIcon.TextSize = 12
			finishIcon.Parent = row
		end

		table.insert(standingsRows, row)
	end

	-- Resize standings frame to fit
	standingsFrame.Size = UDim2.new(0, 260, 0, #standingsData * 24)
end

-- ─── Remote Listeners ───
local ordinalSuffixes = {"ST", "ND", "RD", "TH", "TH", "TH", "TH", "TH"}

progressRemote.OnClientEvent:Connect(function(data)
	if data.Rank then
		local suffix = ordinalSuffixes[data.Rank] or "TH"
		posNumber.Text = tostring(data.Rank)
		posOrdinal.Text = suffix
		totalRacersLabel.Text = "/" .. tostring(data.TotalRacers or 8)
	end
	if data.Lap and data.TotalLaps then
		lapLabel.Text = tostring(data.Lap) .. " / " .. tostring(data.TotalLaps)
		-- Reset lap timer on new lap
		if data.Lap > 1 then
			if currentLapStartTime > 0 then
				lastLapTime = os.clock() - currentLapStartTime
				if not bestLapTime or lastLapTime < bestLapTime then
					bestLapTime = lastLapTime
				end
			end
			currentLapStartTime = os.clock()
		end
	end
	if data.Standings then
		updateStandings(data.Standings)
	end
end)

-- Format time as M:SS.t
local function formatTime(seconds: number): string
	local minutes = math.floor(seconds / 60)
	local secs = seconds % 60
	return string.format("%d:%05.1f", minutes, secs)
end

-- Max speed for gauge normalization
local MAX_SPEED = 120

-- Update timer and speedometer every frame
RunService.RenderStepped:Connect(function()
	-- Update lap timer
	if LocalPlayer:GetAttribute("FrontendOpen") == false and raceStartTime > 0 then
		local elapsed = os.clock() - raceStartTime
		timerLabel.Text = formatTime(elapsed)
		if bestLapTime then
			bestLapLabel.Text = "BEST  " .. formatTime(bestLapTime)
		end
	end

	-- Update speedometer
	if LocalPlayer:GetAttribute("FrontendOpen") == false then
		local char = LocalPlayer.Character
		if char then
			local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
			if root then
				local vel = root.AssemblyLinearVelocity
				local speed = Vector3.new(vel.X, 0, vel.Z).Magnitude
				-- Also check vehicle root
				local world = Workspace:FindFirstChild("RumbleRidesWorld")
				if world then
					local vehicles = world:FindFirstChild("Vehicles")
					if vehicles then
						for _, v in ipairs(vehicles:GetChildren()) do
							if v:IsA("Model") and v:GetAttribute("DriverUserId") == LocalPlayer.UserId then
								local vRoot = v.PrimaryPart or v:FindFirstChild("Chassis") :: BasePart?
								if vRoot then
									local vVel = vRoot.AssemblyLinearVelocity
									speed = Vector3.new(vVel.X, 0, vVel.Z).Magnitude
								end
								break
							end
						end
					end
				end
				speedLabel.Text = tostring(math.floor(speed))

				-- Update gauge ticks
				local ratio = math.clamp(speed / MAX_SPEED, 0, 1)
				local activeCount = math.floor(ratio * #activeTicks)
				for i, tick in ipairs(activeTicks) do
					if i <= activeCount then
						tick.Visible = true
						-- Color gradient: blue -> gold -> red at high speed
						local tickRatio = i / #activeTicks
						if tickRatio > 0.85 then
							tick.BackgroundColor3 = THEME.Red
						elseif tickRatio > 0.65 then
							tick.BackgroundColor3 = THEME.Gold
						else
							tick.BackgroundColor3 = THEME.Accent
						end
					else
						tick.Visible = false
					end
				end
			end
		end
	end
end)

countdownRemote.OnClientEvent:Connect(function(text: string)
	bannerLabel.Visible = true
	bannerLabel.Text = text
	bannerLabel.TextTransparency = 0
	bannerLabel.Size = UDim2.new(0, 300, 0, 80)
	bannerLabel.Position = UDim2.new(0.5, -150, 0.35, -40)
	bannerSub.Visible = false

	if text == "RUMBLE!" then
		bannerLabel.TextColor3 = THEME.Red
		raceStartTime = os.clock()
		currentLapStartTime = os.clock()
	else
		bannerLabel.TextColor3 = THEME.White
	end

	local tweenInfo = TweenInfo.new(0.6, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local tween = TweenService:Create(bannerLabel, tweenInfo, {
		Size = UDim2.new(0, 500, 0, 130),
		Position = UDim2.new(0.5, -250, 0.35, -65),
		TextTransparency = (text == "RUMBLE!") and 0 or 0.2,
	})
	tween:Play()

	if text == "RUMBLE!" then
		task.delay(1.5, function()
			local fadeTween = TweenService:Create(bannerLabel, TweenInfo.new(0.4), {
				TextTransparency = 1,
			})
			fadeTween:Play()
			fadeTween.Completed:Connect(function()
				bannerLabel.Visible = false
			end)
		end)
	end
end)

local powerUpDisplayInfo = {
	RUMBLE_ROCKET = { Icon = "▲", Text = "ROCKET", Color = Color3.fromRGB(255, 80, 80) },
	SPEED_BOOST = { Icon = "⚡", Text = "TURBO", Color = Color3.fromRGB(255, 200, 0) },
	SHIELD = { Icon = "◆", Text = "SHIELD", Color = Color3.fromRGB(100, 200, 255) },
	OIL_SLICK = { Icon = "●", Text = "OIL", Color = Color3.fromRGB(180, 180, 190) },
}

powerUpAwardedRemote.OnClientEvent:Connect(function(itemId: string?)
	if itemId then
		local info = powerUpDisplayInfo[itemId]
		if info then
			itemIcon.Text = info.Icon
			itemIcon.TextColor3 = info.Color
			itemLabel.Text = info.Text
			itemLabel.TextColor3 = info.Color
			itemStroke.Color = info.Color
			itemStroke.Transparency = 0.2
		else
			itemIcon.Text = "?"
			itemIcon.TextColor3 = THEME.White
			itemLabel.Text = itemId
			itemLabel.TextColor3 = THEME.White
			itemStroke.Color = THEME.Accent
			itemStroke.Transparency = 0.2
		end
		itemPrompt.Visible = true
	else
		itemIcon.Text = ""
		itemLabel.Text = "EMPTY"
		itemLabel.TextColor3 = THEME.Gray
		itemStroke.Color = THEME.GrayDim
		itemStroke.Transparency = 0.5
		itemPrompt.Visible = false
	end
end)

raceFinishedRemote.OnClientEvent:Connect(function(results)
	if results.Rank ~= 1 and results.UserId ~= LocalPlayer.UserId then return end
	bannerLabel.Visible = true
	bannerLabel.TextTransparency = 0
	bannerLabel.Size = UDim2.new(0, 500, 0, 130)
	bannerLabel.Position = UDim2.new(0.5, -250, 0.35, -65)
	bannerSub.Visible = true
	if results.Rank == 1 then
		bannerLabel.TextColor3 = THEME.Green
		bannerLabel.Text = results.Winner .. " WINS!"
		bannerSub.Text = "1ST PLACE"
		bannerSub.TextColor3 = THEME.Gold
	else
		bannerLabel.TextColor3 = THEME.White
		bannerLabel.Text = "FINISHED"
		bannerSub.Text = tostring(results.Rank) .. (ordinalSuffixes[results.Rank] or "TH") .. " PLACE"
		bannerSub.TextColor3 = THEME.Gray
	end
end)

print("🏁 Rumble Rides Race HUD active!")

