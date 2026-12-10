--!strict
-- Project Apex Coast — In-Game Racing & Free-Roam HUD
-- Faithful recreation of Master Reference Board 1 (Clean, perimeter-docked, zero screen clutter)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local ApexFolder = ReplicatedStorage:FindFirstChild("ApexCoast") or ReplicatedStorage:WaitForChild("RumbleRides")
local Theme = require(ApexFolder:FindFirstChild("ApexTheme") or ApexFolder:WaitForChild("RumbleTheme"))
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui") :: PlayerGui

local Remotes = ApexFolder:WaitForChild("Remotes") :: Folder
local countdownRemote = Remotes:WaitForChild("CountdownTick") :: RemoteEvent
local progressRemote = Remotes:WaitForChild("ProgressUpdated") :: RemoteEvent
local raceFinishedRemote = Remotes:WaitForChild("RaceFinished") :: RemoteEvent

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ApexCoastHUD"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = PlayerGui

local rootFrame = Instance.new("Frame")
rootFrame.Name = "Root"
rootFrame.Size = UDim2.fromScale(1, 1)
rootFrame.BackgroundTransparency = 1
rootFrame.Parent = screenGui

local uiScale = Instance.new("UIScale")
uiScale.Parent = rootFrame

local function create<T>(class: string, parent: Instance, props: { [string]: any }): T
    local object = Instance.new(class)
    for key, value in pairs(props) do
        (object :: any)[key] = value
    end
    object.Parent = parent
    return object :: any
end

-- ============================================================================
-- 1. TOP-LEFT: COMPACT TIMING & LAP CLUSTER (Ref Board 1: LAP 1/3 | TIME | BEST)
-- ============================================================================
local timingPill = create("Frame", rootFrame, {
    Name = "TimingCluster",
    Position = UDim2.fromOffset(24, 20),
    Size = UDim2.fromOffset(360, 42),
    BackgroundColor3 = Color3.fromRGB(12, 15, 20),
    BackgroundTransparency = 0.35,
    BorderSizePixel = 0,
})
Theme.MakeCorner(timingPill, 8)
Theme.MakeStroke(timingPill, Theme.Line, 1, Enum.ApplyStrokeMode.Border)

local lapLabel = create("TextLabel", timingPill, {
    Name = "Lap",
    Position = UDim2.fromOffset(14, 0),
    Size = UDim2.fromOffset(80, 42),
    BackgroundTransparency = 1,
    Font = Theme.Heading,
    Text = "LAP 1/3",
    TextSize = 16,
    TextColor3 = Theme.TextPrimary,
    TextXAlignment = Enum.TextXAlignment.Left,
})

create("Frame", timingPill, {
    Name = "Sep1",
    Position = UDim2.fromOffset(98, 10),
    Size = UDim2.fromOffset(1, 22),
    BackgroundColor3 = Theme.Line,
    BorderSizePixel = 0,
})

local timeLabel = create("TextLabel", timingPill, {
    Name = "Time",
    Position = UDim2.fromOffset(110, 0),
    Size = UDim2.fromOffset(125, 42),
    BackgroundTransparency = 1,
    Font = Theme.Code,
    Text = "00:00.000",
    TextSize = 15,
    TextColor3 = Theme.Secondary,
    TextXAlignment = Enum.TextXAlignment.Left,
})

create("Frame", timingPill, {
    Name = "Sep2",
    Position = UDim2.fromOffset(242, 10),
    Size = UDim2.fromOffset(1, 22),
    BackgroundColor3 = Theme.Line,
    BorderSizePixel = 0,
})

local bestLabel = create("TextLabel", timingPill, {
    Name = "Best",
    Position = UDim2.fromOffset(254, 0),
    Size = UDim2.fromOffset(95, 42),
    BackgroundTransparency = 1,
    Font = Theme.Code,
    Text = "BEST --:--",
    TextSize = 13,
    TextColor3 = Theme.TextMuted,
    TextXAlignment = Enum.TextXAlignment.Left,
})

-- ============================================================================
-- 2. TOP-RIGHT: COMPACT LIVE STANDINGS (Ref Board 1: Positions 1-6)
-- ============================================================================
local standingsPill = create("Frame", rootFrame, {
    Name = "StandingsCluster",
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -24, 0, 20),
    Size = UDim2.fromOffset(200, 160),
    BackgroundColor3 = Color3.fromRGB(12, 15, 20),
    BackgroundTransparency = 0.45,
    BorderSizePixel = 0,
})
Theme.MakeCorner(standingsPill, 8)
Theme.MakeStroke(standingsPill, Theme.Line, 1, Enum.ApplyStrokeMode.Border)

local standingsHeader = create("TextLabel", standingsPill, {
    Name = "Header",
    Position = UDim2.fromOffset(12, 6),
    Size = UDim2.fromOffset(176, 18),
    BackgroundTransparency = 1,
    Font = Theme.Label,
    Text = "STANDINGS",
    TextSize = 11,
    TextColor3 = Theme.TextMuted,
    TextXAlignment = Enum.TextXAlignment.Left,
})

local rivals = {
    { Pos = "1", Name = "Player 1", Color = Theme.Primary },
    { Pos = "2", Name = "Shadow", Color = Theme.TextPrimary },
    { Pos = "3", Name = "DriftKing", Color = Theme.TextPrimary },
    { Pos = "4", Name = LocalPlayer.DisplayName or "You", Color = Theme.Secondary },
    { Pos = "5", Name = "TurboTrey", Color = Theme.TextMuted },
    { Pos = "6", Name = "Vortex", Color = Theme.TextFaint },
}

local rivalRows = {}
for i, r in ipairs(rivals) do
    local row = create("Frame", standingsPill, {
        Name = "Row_" .. i,
        Position = UDim2.fromOffset(8, 26 + (i - 1) * 21),
        Size = UDim2.fromOffset(184, 19),
        BackgroundColor3 = (r.Pos == "4") and Color3.fromRGB(24, 32, 44) or Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = (r.Pos == "4") and 0.2 or 1,
        BorderSizePixel = 0,
    })
    Theme.MakeCorner(row, 4)

    local pLbl = create("TextLabel", row, {
        Name = "P",
        Position = UDim2.fromOffset(4, 0),
        Size = UDim2.fromOffset(20, 19),
        BackgroundTransparency = 1,
        Font = Theme.Heading,
        Text = r.Pos,
        TextSize = 12,
        TextColor3 = r.Color,
        TextXAlignment = Enum.TextXAlignment.Center,
    })
    local nLbl = create("TextLabel", row, {
        Name = "N",
        Position = UDim2.fromOffset(30, 0),
        Size = UDim2.fromOffset(150, 19),
        BackgroundTransparency = 1,
        Font = Theme.Body,
        Text = r.Name,
        TextSize = 12,
        TextColor3 = r.Color,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    rivalRows[i] = { pos = pLbl, name = nLbl, row = row }
end

-- ============================================================================
-- 3. BOTTOM-RIGHT: RADIAL TACHOMETER & SPEEDOMETER (Ref Board 1: 186 KM/H, G5)
-- ============================================================================
local speedCluster = create("Frame", rootFrame, {
    Name = "SpeedCluster",
    AnchorPoint = Vector2.new(1, 1),
    Position = UDim2.new(1, -24, 1, -20),
    Size = UDim2.fromOffset(180, 140),
    BackgroundColor3 = Color3.fromRGB(10, 13, 18),
    BackgroundTransparency = 0.35,
    BorderSizePixel = 0,
})
Theme.MakeCorner(speedCluster, 70)
Theme.MakeStroke(speedCluster, Theme.Line, 2, Enum.ApplyStrokeMode.Border)

local speedVal = create("TextLabel", speedCluster, {
    Name = "SpeedVal",
    Position = UDim2.fromOffset(10, 32),
    Size = UDim2.fromOffset(160, 48),
    BackgroundTransparency = 1,
    Font = Theme.Display,
    Text = "0",
    TextSize = 44,
    TextColor3 = Theme.TextPrimary,
    TextXAlignment = Enum.TextXAlignment.Center,
})

local speedUnit = create("TextLabel", speedCluster, {
    Name = "Unit",
    Position = UDim2.fromOffset(10, 80),
    Size = UDim2.fromOffset(160, 16),
    BackgroundTransparency = 1,
    Font = Theme.Label,
    Text = "KM / H",
    TextSize = 12,
    TextColor3 = Theme.TextMuted,
    TextXAlignment = Enum.TextXAlignment.Center,
})

local gearBadge = create("Frame", speedCluster, {
    Name = "GearBadge",
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.fromOffset(90, 100),
    Size = UDim2.fromOffset(36, 26),
    BackgroundColor3 = Theme.Primary,
    BorderSizePixel = 0,
})
Theme.MakeCorner(gearBadge, 6)

local gearText = create("TextLabel", gearBadge, {
    Name = "Gear",
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Font = Theme.Heading,
    Text = "1",
    TextSize = 18,
    TextColor3 = Theme.Surface,
    TextXAlignment = Enum.TextXAlignment.Center,
})

-- Subtle RPM Progress Ring Arc (Using semi-circular border fill)
local rpmRing = create("Frame", speedCluster, {
    Name = "RPMBar",
    Position = UDim2.fromOffset(20, 12),
    Size = UDim2.fromOffset(140, 6),
    BackgroundColor3 = Color3.fromRGB(24, 30, 40),
    BorderSizePixel = 0,
})
Theme.MakeCorner(rpmRing, 3)

local rpmFill = create("Frame", rpmRing, {
    Name = "RPMFill",
    Size = UDim2.fromScale(0.1, 1),
    BackgroundColor3 = Theme.Secondary,
    BorderSizePixel = 0,
})
Theme.MakeCorner(rpmFill, 3)

-- ============================================================================
-- 4. BOTTOM-LEFT: MINIMALIST GPS RADAR (Ref Board 1: Circular compass minimap)
-- ============================================================================
local minimapPill = create("Frame", rootFrame, {
    Name = "MinimapCluster",
    AnchorPoint = Vector2.new(0, 1),
    Position = UDim2.new(0, 24, 1, -20),
    Size = UDim2.fromOffset(120, 120),
    BackgroundColor3 = Color3.fromRGB(10, 13, 18),
    BackgroundTransparency = 0.35,
    BorderSizePixel = 0,
})
Theme.MakeCorner(minimapPill, 60)
Theme.MakeStroke(minimapPill, Theme.Line, 2, Enum.ApplyStrokeMode.Border)

local compassNorth = create("TextLabel", minimapPill, {
    Name = "North",
    Position = UDim2.fromOffset(0, 6),
    Size = UDim2.fromOffset(120, 16),
    BackgroundTransparency = 1,
    Font = Theme.Code,
    Text = "N",
    TextSize = 12,
    TextColor3 = Theme.Primary,
    TextXAlignment = Enum.TextXAlignment.Center,
})

local playerArrow = create("ImageLabel", minimapPill, {
    Name = "PlayerBlip",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(16, 16),
    BackgroundTransparency = 1,
    Image = "rbxassetid://13846587425", -- Navigation arrow
    ImageColor3 = Theme.Secondary,
})

-- ============================================================================
-- 5. CENTER NOTIFICATIONS: COUNTDOWN / PODIUM BANNERS (Non-intrusive)
-- ============================================================================
local centerBanner = create("TextLabel", rootFrame, {
    Name = "CenterBanner",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.32),
    Size = UDim2.fromOffset(600, 100),
    BackgroundTransparency = 1,
    Font = Theme.Display,
    TextScaled = true,
    TextColor3 = Theme.Primary,
    Visible = false,
})
Theme.MakeStroke(centerBanner, Color3.fromRGB(0, 0, 0), 4, Enum.ApplyStrokeMode.Border)

-- ============================================================================
-- 6. MOBILE TOUCH BUTTONS: TRANSLUCENT DOCKED CORNERS (Never covering road)
-- ============================================================================
local touchControls = create("Frame", rootFrame, {
    Name = "MobileTouchDock",
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Visible = UserInputService.TouchEnabled,
})

local function makeTouchBtn(name: string, symbol: string, xPos: UDim2, size: number)
    local btn = create("TextButton", touchControls, {
        Name = name,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = xPos,
        Size = UDim2.fromOffset(size, size),
        BackgroundColor3 = Color3.fromRGB(15, 20, 28),
        BackgroundTransparency = 0.5,
        TextColor3 = Color3.fromRGB(240, 245, 255),
        Text = symbol,
        Font = Theme.Heading,
        TextSize = math.floor(size * 0.4),
        AutoButtonColor = false,
    })
    Theme.MakeCorner(btn, math.floor(size / 2))
    Theme.MakeStroke(btn, Color3.fromRGB(80, 100, 125), 1.5, Enum.ApplyStrokeMode.Border)

    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            TweenService:Create(btn, TweenInfo.new(0.1), { BackgroundTransparency = 0.15, TextColor3 = Theme.Primary }):Play()
        end
    end)
    btn.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundTransparency = 0.5, TextColor3 = Color3.fromRGB(240, 245, 255) }):Play()
        end
    end)
    return btn
end

-- Docked Steering controls (Bottom-Left corner, away from car)
local steerL = makeTouchBtn("TouchLeft", "◀", UDim2.new(0, 50, 1, -65), 58)
local steerR = makeTouchBtn("TouchRight", "▶", UDim2.new(0, 125, 1, -65), 58)
local driftB = makeTouchBtn("TouchDrift", "DRIFT", UDim2.new(0, 88, 1, -135), 52)
driftB.TextSize = 11

-- Docked Throttle/Brake controls (Bottom-Right corner, away from car)
local brakeB = makeTouchBtn("TouchBrake", "BRAKE", UDim2.new(1, -125, 1, -65), 58)
brakeB.TextSize = 11
local gasB = makeTouchBtn("TouchGas", "GO", UDim2.new(1, -50, 1, -65), 58)
gasB.TextSize = 14
local itemB = makeTouchBtn("TouchItem", "DRS", UDim2.new(1, -88, 1, -135), 52)
itemB.TextSize = 11
itemB.Visible = false

-- ============================================================================
-- 7. REAL-TIME DATA TELEMETRY & RESPONSIVE SCALING LOOP
-- ============================================================================
local raceStartTick = os.clock()
local currentLap = 1
local totalLaps = 3

progressRemote.OnClientEvent:Connect(function(data)
    if data.Lap and data.TotalLaps then
        currentLap = data.Lap
        totalLaps = data.TotalLaps
        lapLabel.Text = string.format("LAP %d/%d", data.Lap, data.TotalLaps)
    end
    if data.Rank then
        for i, row in ipairs(rivalRows) do
            if row.name.Text == (LocalPlayer.DisplayName or "You") then
                row.pos.Text = tostring(data.Rank)
                break
            end
        end
    end
end)

countdownRemote.OnClientEvent:Connect(function(msg: string)
    centerBanner.Visible = true
    centerBanner.Text = msg
    centerBanner.TextColor3 = (msg == "GO!" or msg == "RUMBLE!") and Theme.Primary or Theme.TextPrimary
    centerBanner.Size = UDim2.fromOffset(500, 80)
    TweenService:Create(centerBanner, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.fromOffset(650, 120),
    }):Play()
    if msg == "GO!" or msg == "RUMBLE!" then
        raceStartTick = os.clock()
        task.delay(1.2, function()
            centerBanner.Visible = false
        end)
    end
end)

raceFinishedRemote.OnClientEvent:Connect(function(results)
    if results.Rank == 1 then
        centerBanner.Text = "VICTORY! 1ST PLACE"
        centerBanner.TextColor3 = Theme.Primary
    else
        centerBanner.Text = string.format("P%d FINISH", results.Rank)
        centerBanner.TextColor3 = Theme.TextPrimary
    end
    centerBanner.Visible = true
end)

-- Responsive reflow: Scale HUD smoothly for mobile vs desktop displays
local lastViewport = Vector2.zero
local function updateLayout()
    local vp = rootFrame.AbsoluteSize
    if vp == lastViewport or vp.X < 1 or vp.Y < 1 then return end
    lastViewport = vp

    -- Compute scale: on compact mobile screens, scale gracefully so UI never crowds center
    local targetScale = 1.0
    if vp.X < 900 then
        targetScale = math.clamp(vp.X / 1000, 0.75, 0.95)
    end
    uiScale.Scale = targetScale

    -- Hide vertical standings on very narrow phone screens to maximize driving visibility
    standingsPill.Visible = (vp.X >= 750)
end

RunService.RenderStepped:Connect(function()
    updateLayout()

    -- Real-time elapsed time calculation
    local elapsed = math.max(0, os.clock() - raceStartTick)
    local mins = math.floor(elapsed / 60)
    local secs = math.floor(elapsed % 60)
    local ms = math.floor((elapsed * 1000) % 1000)
    timeLabel.Text = string.format("%02d:%02d.%03d", mins, secs, ms)

    -- Dynamic speed, gear and RPM calculation
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
    if root then
        local spdStuds = root.AssemblyLinearVelocity.Magnitude
        local spdKmh = math.floor(spdStuds * 0.28 * 3.6 + 0.5)
        speedVal.Text = tostring(spdKmh)

        local gear = 1
        if spdKmh > 190 then gear = 6
        elseif spdKmh > 150 then gear = 5
        elseif spdKmh > 110 then gear = 4
        elseif spdKmh > 75 then gear = 3
        elseif spdKmh > 35 then gear = 2
        else gear = 1 end
        gearText.Text = tostring(gear)

        local rpmRatio = math.clamp(spdKmh / 260, 0.08, 1.0)
        rpmFill.Size = UDim2.new(rpmRatio, 0, 1, 0)
        rpmFill.BackgroundColor3 = (rpmRatio > 0.88) and Color3.fromRGB(255, 50, 50) or Theme.Secondary

        -- Rotate player navigation blip to match vehicle heading
        local look = root.CFrame.LookVector
        local angle = math.atan2(-look.X, -look.Z)
        playerArrow.Rotation = math.deg(angle)
    end
end)

local function updateVisibility()
    screenGui.Enabled = LocalPlayer:GetAttribute("FrontendOpen") == false
end
LocalPlayer:GetAttributeChangedSignal("FrontendOpen"):Connect(updateVisibility)
updateVisibility()

print("🏎️ [Apex Coast] Minimalist Reference HUD Loaded (Clean perimeter docked).")
