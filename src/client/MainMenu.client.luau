--!strict
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local UIS = game:GetService("UserInputService")

local Shared = RS:FindFirstChild("RumbleRides") or RS:WaitForChild("ApexCoast")
local Theme = require(Shared:WaitForChild("ApexTheme"))
local TrackDefs = require(Shared:WaitForChild("TrackDefinitions"))
local WorldRegions = require(Shared:WaitForChild("WorldRegions"))
local CareerRules = require(Shared:WaitForChild("CareerRules"))

local player = Players.LocalPlayer
player:SetAttribute("FrontendOpen", true)
player:SetAttribute("ReducedMotion", false)
player:SetAttribute("ImpactFlash", true)
player:SetAttribute("FrontendReady", false)

-- Hide Roblox's walking joystick while browsing; restore normal controls on join.
task.spawn(function()
    local module = player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")
    local controls = require(module):GetControls()
    local function refresh()
        if player:GetAttribute("FrontendOpen") == false then
            controls:Disable() -- VehicleController owns driving input.
        else
            controls:Disable()
        end
    end
    player:GetAttributeChangedSignal("FrontendOpen"):Connect(refresh)
    refresh()
end)

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset = "ApexMainMenu", false, true
gui.DisplayOrder = 50
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.Parent = player:WaitForChild("PlayerGui")

local shade = Instance.new("Frame")
shade.Name = "Shade"
shade.Size = UDim2.fromScale(1, 1)
shade.BackgroundColor3 = Theme.Surface
shade.BackgroundTransparency = 0.14
shade.BorderSizePixel = 0
shade.Parent = gui
local shadeGradient = Instance.new("UIGradient")
shadeGradient.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0),
    NumberSequenceKeypoint.new(0.58, 0.28),
    NumberSequenceKeypoint.new(1, 0.9)
})
shadeGradient.Parent = shade

local canvasW, canvasH = 1680, 940
local canvas = Instance.new("Frame")
canvas.Name = "Canvas"
canvas.Size = UDim2.fromOffset(canvasW, canvasH)
canvas.AnchorPoint = Vector2.new(0.5, 0.5)
canvas.Position = UDim2.fromScale(0.5, 0.5)
canvas.BackgroundTransparency = 1
canvas.Parent = gui
local scale = Theme.MakeScale(canvas)

local function create(class, parent, props)
    local object = Instance.new(class)
    if object:IsA("GuiObject") and parent:IsA("GuiObject") then object.ZIndex=parent.ZIndex+1 end
    for key, value in pairs(props) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function label(parent, name, text, x, y, w, h, font, size, color)
    return create("TextLabel", parent, {
        Name = name,
        Text = text,
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(w, h),
        BackgroundTransparency = 1,
        Font = font,
        TextSize = size,
        TextColor3 = color,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center
    })
end

local function rule(parent, name, x, y, w)
    return create("Frame", parent, {
        Name = name,
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(w, 1),
        BackgroundColor3 = Theme.Line,
        BorderSizePixel = 0
    })
end

-- Top rail (Ref Board 1: Brand, Currency Wallets, Driver Level & XP, Season Status).
local topLine = rule(canvas, "TopRule", Theme.ContentInset, 56, canvasW - Theme.ContentInset * 2)
local brand = label(canvas, "Brand", "RUMBLE RIDES", Theme.ContentInset, 20, 320, 32, Theme.Brand, 28, Theme.TextPrimary)

-- Driver Profile Badge (MoeKenya Level 12)
local profileBadge = create("Frame", canvas, {
    Name = "ProfileBadge",
    Position = UDim2.fromOffset(Theme.ContentInset + 280, 14),
    Size = UDim2.fromOffset(260, 38),
    BackgroundColor3 = Theme.SurfaceAlt,
    BorderSizePixel = 0
})
Theme.MakeCorner(profileBadge, 6)
Theme.MakeStroke(profileBadge, Theme.Line, 1, Enum.ApplyStrokeMode.Border)
local avatarImg = create("ImageLabel", profileBadge, {
    Name = "Avatar",
    Position = UDim2.fromOffset(4, 4),
    Size = UDim2.fromOffset(30, 30),
    BackgroundColor3 = Theme.Surface,
    Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(player.UserId) .. "&w=150&h=150",
    BorderSizePixel = 0
})
Theme.MakeCorner(avatarImg, 4)
local playerName = label(profileBadge, "Name", player.DisplayName or "Driver", 40, 4, 130, 16, Theme.Brand, 13, Theme.TextPrimary)
local playerLevel = label(profileBadge, "Level", "LVL --", 180, 4, 70, 16, Theme.Code, 12, Theme.Primary)
playerLevel.TextXAlignment = Enum.TextXAlignment.Right
local xpTrack = create("Frame", profileBadge, {
    Name = "XPTrack",
    Position = UDim2.fromOffset(40, 24),
    Size = UDim2.fromOffset(210, 6),
    BackgroundColor3 = Theme.Surface,
    BorderSizePixel = 0
})
Theme.MakeCorner(xpTrack, 3)
local xpFill = create("Frame", xpTrack, {
    Name = "XPFill",
    Size = UDim2.fromScale(0, 1),
    BackgroundColor3 = Theme.Primary,
    BorderSizePixel = 0
})
Theme.MakeCorner(xpFill, 3)

-- Dual Wallets: Credits & Style Tokens + Add shortcut
local walletW = 420
local walletX = canvasW - Theme.ContentInset - walletW
local credits = label(canvas, "Credits", "CR --", walletX, 18, 180, 24, Theme.Code, 18, Theme.Primary)
credits.TextXAlignment = Enum.TextXAlignment.Right
local gems = label(canvas, "Gems", "ST --", walletX + 195, 18, 160, 24, Theme.Code, 18, Theme.Secondary)
gems.TextXAlignment = Enum.TextXAlignment.Right

local addGemsBtn = create("TextButton", canvas, {
    Name = "AddGems",
    Position = UDim2.fromOffset(canvasW - Theme.ContentInset - 50, 15),
    Size = UDim2.fromOffset(28, 28),
    BackgroundColor3 = Theme.SurfaceAlt,
    TextColor3 = Theme.Secondary,
    Text = "+",
    Font = Theme.Brand,
    TextSize = 20,
    BorderSizePixel = 0,
    AutoButtonColor = false
})
addGemsBtn.Visible = false -- Enable when a real purchase flow exists.
Theme.MakeCorner(addGemsBtn, 6)
Theme.MakeStroke(addGemsBtn, Theme.Secondary, 1, Enum.ApplyStrokeMode.Border)

local carInfo = label(canvas, "CarInfo", "APEX COUPE  ·  DEVELOPMENT BUILD", Theme.ContentInset, 64, 720, 18, Theme.Label, 12, Theme.TextMuted)
local status = label(canvas, "Status", "KISIWA COAST: OPEN FOR ROAM & RACING", canvasW - Theme.ContentInset - 420, 64, 420, 18, Theme.Label, 12, Theme.Secondary)
status.TextXAlignment = Enum.TextXAlignment.Right

local function refreshProfile()
    local balance=player:GetAttribute("Credits")
    local tokens=player:GetAttribute("StyleTokens")
    local level=player:GetAttribute("DriverLevel")
    credits.Text=typeof(balance)=="number" and string.format("CR %d",balance) or "CR --"
    gems.Text=typeof(tokens)=="number" and string.format("ST %d",tokens) or "ST --"
    playerLevel.Text=typeof(level)=="number" and string.format("LVL %d",level) or "LVL --"
    xpFill.Size=UDim2.fromScale(math.clamp(player:GetAttribute("LevelProgress") or 0,0,1),1)
end
for _,attribute in ipairs({"Credits","StyleTokens","DriverLevel","LevelProgress"}) do
    player:GetAttributeChangedSignal(attribute):Connect(refreshProfile)
end
refreshProfile()
-- Headline.
local title1 = label(canvas, "LogoApex", "RUMBLE", Theme.ContentInset - 4, 160, 1100, 118, Theme.Display, Theme.DisplaySize, Theme.TextPrimary)
local title2 = label(canvas, "LogoCoast", "RIDES", Theme.ContentInset - 4, 282, 1100, 118, Theme.Display, Theme.DisplaySize, Theme.Primary)
title1.Rotation, title2.Rotation = -2, -2
local kicker = label(canvas, "Kicker", "DRIVE · EXPLORE · CUSTOMIZE · RACE · BE LEGENDARY", Theme.ContentInset, 442, 850, 26, Theme.Heading, 22, Theme.Primary)
local description = label(canvas, "Description", "Find your line. Build your pace. Make the next lap count.", Theme.ContentInset, 474, 750, 24, Theme.Body, Theme.BodySize, Theme.TextMuted)

-- Version, footer, and season workout — referenced by layout reflow.
local versionTag = label(canvas, "VersionTag", "EARLY ACCESS  ·  v0.2", canvasW - Theme.ContentInset - 260, canvasH - 32, 260, 16, Theme.Code, 11, Theme.TextFaint)
versionTag.TextXAlignment = Enum.TextXAlignment.Right
local footer = label(canvas, "Footer", "© 2026 APEX COAST  ·  ALL ORIGINAL CONTENT", Theme.ContentInset, canvasH - 32, 500, 16, Theme.Code, 11, Theme.TextFaint)
local workout = label(canvas, "SeasonWorkout", "CIRCUIT DEVELOPMENT BUILD", canvasW - Theme.ContentInset - 420, 44, 420, 16, Theme.Label, 11, Theme.Secondary)
workout.TextXAlignment = Enum.TextXAlignment.Right

-- Numbered GT-style rail.
local railY, railH, railW, railGap = 560, 56, 460, 12
local function menuRow(index: number, text: string, x: number, y: number, w: number, primary: boolean)
    local back = create("TextButton", canvas, {
        Name = primary and "PlayRow" or ("MenuRow" .. index),
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(w, railH),
        BackgroundColor3 = primary and Theme.Primary or Theme.SurfaceAlt,
        TextColor3 = primary and Theme.Surface or Theme.TextPrimary,
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
        Selectable = true
    })
    Theme.MakeCorner(back, 8)
    local stroke = Theme.MakeStroke(back, primary and Theme.Primary or Theme.Line, primary and 2 and 2 or 1, Enum.ApplyStrokeMode.Border)
    stroke.Thickness = primary and 2 or 1
    local num = label(back, "Num", string.format("%02d", index), 16, 0, 34, railH, Theme.Code, 18, primary and Theme.Surface or Theme.TextMuted)
    num.TextYAlignment = Enum.TextYAlignment.Center
    local caption = label(back, "Caption", text, 62, 0, w - 80, railH, Theme.Brand, primary and 24 or 20, primary and Theme.Surface or Theme.TextPrimary)
    caption.TextYAlignment = Enum.TextYAlignment.Center
    return back, stroke
end

local play, playStroke = menuRow(1, "RACE  ·  JOIN GRID", Theme.ContentInset, railY, railW, true)
local garage, garageStroke = menuRow(2, "GARAGE  ·  CUSTOMIZE", Theme.ContentInset, railY + railH + railGap, railW, false)
local worldNav, worldNavStroke = menuRow(3, "WORLD  ·  EXPLORE", Theme.ContentInset, railY + (railH + railGap) * 2, railW, false)
local races, racesStroke = menuRow(4, "RACES  ·  CIRCUITS", Theme.ContentInset, railY + (railH + railGap) * 3, railW, false)
local settings, settingsStroke = menuRow(5, "SETTINGS  ·  CONTROLS", Theme.ContentInset, railY + (railH + railGap) * 4, railW, false)
local controls, controlsStroke = menuRow(6, "HOW TO PLAY", Theme.ContentInset, railY + (railH + railGap) * 5, railW, false)

local feedback = label(canvas, "JoinFeedback", "", Theme.ContentInset, railY + (railH + railGap) * 4, railW, 56, Theme.Body, Theme.BodySize, Theme.Secondary)
feedback.TextWrapped = true

-- Right column: today's circuit card and your ride rack.
local railX = canvasW - Theme.ContentInset - 480
local card = create("Frame", canvas, {
    Name = "TrackCard",
    Position = UDim2.fromOffset(railX, 560),
    Size = UDim2.fromOffset(480, 150),
    BackgroundColor3 = Theme.SurfaceAlt,
    BorderSizePixel = 0
})
Theme.MakeCorner(card, 10)
create("Frame", card, {Position = UDim2.fromOffset(0, 24), Size = UDim2.fromOffset(4, 80), BackgroundColor3 = Theme.Primary, BorderSizePixel = 0})
local defTrack = TrackDefs.GetDefaultCircuit()
local cardTag = label(card, "TrackTag", "FEATURED CIRCUIT  //  " .. string.upper(defTrack.Biome), 28, 16, 420, 20, Theme.Label, Theme.LabelSize, Theme.Secondary)
local cardTitle = label(card, "TrackTitle", string.upper(defTrack.Name), 28, 42, 420, 36, Theme.Heading, 30, Theme.TextPrimary)
local cardInfo = label(card, "TrackInfo", string.format("%0.1f km  •  %d Turns  •  %d DRS Zones  •  %s", defTrack.DistanceKm, defTrack.Turns, defTrack.DrsZones, defTrack.Region), 28, 92, 420, 20, Theme.Label, 14, Theme.TextMuted)
local cardDesc = label(card, "TrackDesc", defTrack.Description, 28, 114, 420, 28, Theme.Body, 12, Theme.TextFaint)
cardDesc.TextWrapped = true
local function updateActiveCircuit()
    local route=Shared:FindFirstChild("CircuitRoute")
    if not route then return end
    cardTag.Text="ACTIVE CIRCUIT"
    cardTitle.Text=string.upper(route:GetAttribute("DisplayName") or "RUMBLE RIDES CIRCUIT")
    local length=route:GetAttribute("LengthStuds") or 0
    local laps=require(Shared:WaitForChild("Config")).TOTAL_LAPS
    cardInfo.Text=length>0 and string.format("%.2f km  •  %d laps",length*.28/1000,laps) or string.format("%d laps",laps)
    cardDesc.Text="Race the course currently loaded in this server."
end
Shared.ChildAdded:Connect(function(child) if child.Name=="CircuitRoute" then task.defer(updateActiveCircuit) end end)
updateActiveCircuit()


local rack = create("Frame", canvas, {
    Name = "CarRack",
    Position = UDim2.fromOffset(railX, 734),
    Size = UDim2.fromOffset(480, 140),
    BackgroundColor3 = Theme.SurfaceAlt,
    BackgroundTransparency = 0.06,
    BorderSizePixel = 0
})
Theme.MakeCorner(rack, 10)
create("Frame", rack, {Position = UDim2.fromOffset(0, 24), Size = UDim2.fromOffset(4, 80), BackgroundColor3 = Theme.Secondary, BorderSizePixel = 0})
local rackTag = label(rack, "RackTag", "YOUR RIDE", 28, 16, 420, 20, Theme.Label, Theme.LabelSize, Theme.Secondary)
local rackTitle = label(rack, "RackTitle", "APEX COUPE", 28, 44, 420, 44, Theme.Heading, Theme.HeadingBig, Theme.TextPrimary)
local rackInfo = label(rack, "RackInfo", "Original coupe  •  Session paint customization", 28, 100, 420, 22, Theme.Label, Theme.LabelSize, Theme.TextMuted)

-- Modal scrim shared by the controls/settings dialog and the garage.
local scrim = create("TextButton", gui, {
    Name = "ModalScrim",
    Text = "",
    Visible = false,
    AutoButtonColor = false,
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 0.32,
    BorderSizePixel = 0,
    ZIndex = 10
})

-- Garage: GT7-style livery editor with palette, history, favourites, actions.
local Palette = require(Shared:WaitForChild("PaintPalette"))
local selectPaintRemote = Shared:WaitForChild("Remotes"):WaitForChild("SelectPaint") :: RemoteEvent

local paintRequestVersion=0
local function requestPaint(index)
    paintRequestVersion+=1
    local version=paintRequestVersion
    task.delay(.18,function()
        if version==paintRequestVersion then selectPaintRemote:FireServer(index) end
    end)
end
local garagePanel = create("Frame", canvas, {
    Name = "Garage",
    Visible = false,
    Position = UDim2.fromOffset(240, 180),
    Size = UDim2.fromOffset(1200, 600),
    BackgroundColor3 = Theme.Surface,
    BorderSizePixel = 0
})
Theme.MakeCorner(garagePanel, 12)
Theme.MakeStroke(garagePanel, Theme.Line, 1, Enum.ApplyStrokeMode.Border)
garagePanel.ZIndex = 20
local garageScale = Theme.MakeScale(garagePanel)
rule(garagePanel, "GarageRule", 32, 82, 1136)
local garageTitle = label(garagePanel, "Title", "GARAGE // LIVERY", 32, 24, 700, 44, Theme.Heading, 34, Theme.Primary)
local garageSub = label(garagePanel, "Subtitle", "Select paint for your current ride.", 32, 60, 700, 20, Theme.Label, Theme.LabelSize, Theme.TextMuted)

local leftCol = create("Frame", garagePanel, {
    Name = "PaletteColumn",
    Position = UDim2.fromOffset(32, 100),
    Size = UDim2.fromOffset(600, 480),
    BackgroundTransparency = 1
})
local rightCol = create("Frame", garagePanel, {
    Name = "PreviewColumn",
    Position = UDim2.fromOffset(660, 100),
    Size = UDim2.fromOffset(508, 480),
    BackgroundTransparency = 1
})

local curPanel = create("Frame", leftCol, {Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(600, 84), BackgroundColor3 = Theme.SurfaceAlt, BorderSizePixel = 0})
Theme.MakeCorner(curPanel, 8)
label(curPanel, "Tag", "SELECTED COLOUR", 18, 10, 220, 16, Theme.Label, 12, Theme.TextMuted)
local curSwatch = create("Frame", curPanel, {Position = UDim2.fromOffset(18, 30), Size = UDim2.fromOffset(40, 40), BackgroundColor3 = Palette[1].Color, BorderSizePixel = 0})
Theme.MakeCorner(curSwatch, 6)
Theme.MakeStroke(curSwatch, Theme.Line, 1, Enum.ApplyStrokeMode.Border)
local curName = label(curPanel, "Name", "Ocean", 72, 30, 260, 22, Theme.Heading, 22, Theme.TextPrimary)
local curHex = label(curPanel, "Hex", "#2C84B1", 72, 54, 260, 18, Theme.Code, 16, Theme.TextMuted)
label(curPanel, "SwatchCaption", "PaintChip", 340, 40, 140, 20, Theme.Label, 14, Theme.TextMuted)

label(leftCol, "PaletteTag", "STANDARD PALETTE", 0, 108, 300, 18, Theme.Label, 12, Theme.TextMuted)

local gridWrap = create("Frame", leftCol, {Name = "PaletteGrid", Position = UDim2.fromOffset(0, 132), Size = UDim2.fromOffset(600, 132), BackgroundTransparency = 1})

local historyTag = label(leftCol, "HistoryTag", "COLOUR HISTORY", 0, 276, 300, 18, Theme.Label, 12, Theme.TextMuted)
local historyWrap = create("Frame", leftCol, {Name = "HistoryRow", Position = UDim2.fromOffset(0, 300), Size = UDim2.fromOffset(600, 132), BackgroundTransparency = 1})
local favTag = label(leftCol, "FavTag", "FAVOURITES", 0, 348, 300, 18, Theme.Label, 12, Theme.TextMuted)
local favWrap = create("Frame", leftCol, {Name = "FavRow", Position = UDim2.fromOffset(0, 372), Size = UDim2.fromOffset(600, 132), BackgroundTransparency = 1})

local previewPanel = create("Frame", rightCol, {Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(508, 360), BackgroundColor3 = Theme.SurfaceAlt, BorderSizePixel = 0})
Theme.MakeCorner(previewPanel, 10)
Theme.MakeStroke(previewPanel, Theme.Line, 1, Enum.ApplyStrokeMode.Border)
label(previewPanel, "PreviewTag", "CAR PREVIEW", 20, 16, 300, 16, Theme.Label, 12, Theme.TextMuted)
local previewChip = create("Frame", previewPanel, {Position = UDim2.fromOffset(60, 60), Size = UDim2.fromOffset(388, 160), BackgroundColor3 = Palette[1].Color, BorderSizePixel = 0})
Theme.MakeCorner(previewChip, 8)
create("UIGradient", previewChip, {Rotation = 90, Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 0.75)})})
local paintChipName = label(previewChip, "PaintNameChip", "", 16, 120, 356, 28, Theme.Heading, 24, Theme.TextPrimary)
label(previewPanel, "PreviewCaption", "Your ride will roll out wearing this colour.", 20, 232, 468, 20, Theme.Label, 15, Theme.TextMuted)
local paintID = label(previewPanel, "PaintID", "PALETTE ID: 01", 20, 260, 468, 20, Theme.Code, 16, Theme.Secondary)

local upgradeButton=create("TextButton",rightCol,{Name="EngineUpgrade",Position=UDim2.fromOffset(0,370),Size=UDim2.fromOffset(508,44),BackgroundColor3=Theme.SurfaceAlt,TextColor3=Theme.TextPrimary,Font=Theme.Heading,TextSize=18,Text="LOADING CAREER",Selectable=true,BorderSizePixel=0})
Theme.MakeCorner(upgradeButton,8)
local careerStatus=label(rightCol,"CareerStatus","",0,418,508,24,Theme.Label,12,Theme.TextMuted)
careerStatus.TextWrapped=true
local function refreshCareer()
    local level=player:GetAttribute("EngineLevel")
    local balance=player:GetAttribute("Credits")
    local cost=typeof(level)=="number" and CareerRules.EngineCosts[level+1]
    upgradeButton.Text=cost and string.format("ENGINE %d → %d   •   CR %d   /   WALLET %d",level,level+1,cost,balance or 0) or (level==3 and "ENGINE 3 / 3 • FULLY UPGRADED" or "CAREER UNAVAILABLE")
    upgradeButton.Active=cost~=nil
    careerStatus.Text=player:GetAttribute("CareerStatus") or "Loading career…"
end
for _,attribute in ipairs({"EngineLevel","Credits","CareerStatus"}) do player:GetAttributeChangedSignal(attribute):Connect(refreshCareer) end
upgradeButton.Activated:Connect(function()
    local remote=Shared:WaitForChild("Remotes"):FindFirstChild("BuyEngineUpgrade")
    if remote then remote:FireServer(player:GetAttribute("EngineLevel")) end
end)
refreshCareer()

-- Action row (GT7 livery editor bottom bar)
local actionsY = 540
local function actionButton(name, text, x, y, w, primary)
    local b = create("TextButton", garagePanel, {
        Name = name,
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(w, 54),
        BackgroundColor3 = primary and Theme.Primary or Theme.SurfaceAlt,
        TextColor3 = primary and Theme.Surface or Theme.TextPrimary,
        Text = text,
        AutoButtonColor = false,
        BorderSizePixel = 0,
        Font = Theme.Brand,
        TextSize = 20,
        Selectable = true
    })
    Theme.MakeCorner(b, 8)
    local s = Theme.MakeStroke(b, primary and Theme.Primary or Theme.Line, primary and 2 or 1, Enum.ApplyStrokeMode.Border)
    return b, s
end
local selectBtn, selectStroke = actionButton("SelectColour", "SELECT COLOUR", 32, actionsY, 240, false)
local favBtn, favStroke = actionButton("FavToggle", "★ FAVOURITE", 284, actionsY, 220, false)
local resetBtn, resetStroke = actionButton("Restore", "RESTORE ORIGINAL COLOUR", 516, actionsY, 340, false)
local okBtn, okStroke = actionButton("Ok", "OK", 900, actionsY, 268, true)

local paintHistory, favourites = {}, {}
local selectedIndex = player:GetAttribute("CarPaintIndex") or 1
local originalIndex = selectedIndex

local setGarageColour

local function paletteInfo(index)
    return Palette[index] or Palette[1]
end

local renderMiniRow
renderMiniRow = function(wrap, list, isHistory)
    for _, child in ipairs(wrap:GetChildren()) do child:Destroy() end
    local shown = 0
    for _, idx in ipairs(list) do
        shown += 1
        if shown > 8 then break end
        local p = paletteInfo(idx)
        local cell = create("TextButton", wrap, {
            Name = "Mini" .. shown,
            Position = UDim2.fromOffset((shown - 1) * 72, 0),
            Size = UDim2.fromOffset(64, 48),
            BackgroundColor3 = p.Color,
            Text = "",
            AutoButtonColor = false,
            BorderSizePixel = 0,
            Selectable = true
        })
        Theme.MakeCorner(cell, 6)
        Theme.MakeStroke(cell, shown == 1 and Theme.Primary or Theme.Line, 1, Enum.ApplyStrokeMode.Border)
        cell.Activated:Connect(function()
            requestPaint(idx)
            setGarageColour(idx, true)
        end)
    end
    if shown == 0 then
        label(wrap, "Empty", isHistory and "No picks yet" or "No favourites yet", 0, 0, 220, 48, Theme.Label, 13, Theme.TextFaint)
    end
end

local function favouriteList()
    local list = {}
    for idx, on in pairs(favourites) do
        if on then table.insert(list, idx) end
    end
    table.sort(list)
    return list
end

function setGarageColour(index, pushHistory)
    selectedIndex = index
    local p = paletteInfo(index)
    curSwatch.BackgroundColor3 = p.Color
    previewChip.BackgroundColor3 = p.Color
    curName.Text = p.Name
    curHex.Text = string.format("#%02X%02X%02X", math.floor(p.Color.R * 255 + 0.5), math.floor(p.Color.G * 255 + 0.5), math.floor(p.Color.B * 255 + 0.5))
    paintChipName.Text = string.upper(p.Name)
    paintID.Text = "PALETTE ID: " .. string.format("%02d", index)
    if pushHistory then
        for i, v in ipairs(paintHistory) do
            if v == index then table.remove(paintHistory, i); break end
        end
        table.insert(paintHistory, 1, index)
        while #paintHistory > 8 do table.remove(paintHistory) end
        renderMiniRow(historyWrap, paintHistory, true)
    end
    -- Selected preview is local; only the server owns confirmed paint attributes.
    favBtn.Text = favourites[index] and "★ FAVOURITED" or "★ FAVOURITE"
    carInfo.Text = "APEX COUPE  ·  SELECTED PAINT: " .. string.upper(p.Name)
end

local function refreshGarageGrid()
    if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(gridWrap) then GuiService.SelectedObject=nil end
    for _, child in ipairs(gridWrap:GetChildren()) do child:Destroy() end
    for i, p in ipairs(Palette) do
        local cx, cy = ((i - 1) % 4) * 146, math.floor((i - 1) / 4) * 66
        local cell = create("TextButton", gridWrap, {
            Name = "Swatch" .. i,
            Position = UDim2.fromOffset(cx, cy),
            Size = UDim2.fromOffset(136, 56),
            BackgroundColor3 = p.Color,
            Text = "",
            AutoButtonColor = false,
            BorderSizePixel = 0,
            Selectable = true
        })
        Theme.MakeCorner(cell, 6)
        local s = Theme.MakeStroke(cell, Theme.Surface, 2, Enum.ApplyStrokeMode.Border)
        s.Transparency = (i == selectedIndex) and 0 or 1
        cell.Activated:Connect(function()
            requestPaint(i)
            setGarageColour(i, true)
            refreshGarageGrid()
            if UIS.GamepadEnabled then GuiService.SelectedObject=gridWrap:FindFirstChild("Swatch"..i) end
        end)
        cell.MouseEnter:Connect(function()
            TweenService:Create(s, TweenInfo.new(0.1), {Transparency = 0, Color = Theme.TextMuted}):Play()
        end)
        cell.MouseLeave:Connect(function()
            TweenService:Create(s, TweenInfo.new(0.1), {Transparency = (i == selectedIndex) and 0 or 1, Color = Theme.Surface}):Play()
        end)
    end
end

selectBtn.Activated:Connect(function()
    requestPaint(selectedIndex)
end)
favBtn.Activated:Connect(function()
    favourites[selectedIndex] = not favourites[selectedIndex] or nil
    favBtn.Text = favourites[selectedIndex] and "★ FAVOURITED" or "★ FAVOURITE"
    renderMiniRow(favWrap, favouriteList(), false)
end)
resetBtn.Activated:Connect(function()
    selectedIndex = originalIndex
    requestPaint(originalIndex)
    setGarageColour(originalIndex, true)
end)
okBtn.Activated:Connect(function()
    garagePanel.Visible, scrim.Visible = false, false
    GuiService.SelectedObject = garage
end)

local function openGarage()
    originalIndex = selectedIndex
    setGarageColour(selectedIndex, false)
    refreshGarageGrid()
    renderMiniRow(historyWrap, paintHistory, true)
    renderMiniRow(favWrap, favouriteList(), false)
    garagePanel.Visible, scrim.Visible = true, true
end

garage.Activated:Connect(openGarage)

local drivingFooter = label(canvas, "DrivingFooter", "Find your line. Chase the lead.", Theme.ContentInset, canvasH - 40, 900, 22, Theme.Body, Theme.LabelSize, Theme.TextMuted)

-- Shared dialog (controls / settings).
local modal = create("Frame", canvas, {
    Name = "Dialog",
    ZIndex = 20,
    Visible = false,
    Position = UDim2.fromOffset(360, 200),
    Size = UDim2.fromOffset(720, 480),
    BackgroundColor3 = Theme.SurfaceAlt,
    BorderSizePixel = 0
})
Theme.MakeCorner(modal, 12)
local modalRule = rule(modal, "ModalRule", 36, 78, 648)
local modalTitle = label(modal, "Title", "HOW TO PLAY", 36, 24, 500, 46, Theme.Heading, 34, Theme.Primary)
local modalBody = label(modal, "Body", "", 36, 100, 648, 320, Theme.Body, Theme.BodySize, Theme.TextPrimary)
modalBody.TextWrapped, modalBody.TextYAlignment = true, Enum.TextYAlignment.Top
local close = create("TextButton", modal, {
    Name = "CloseButton",
    Text = "BACK",
    Position = UDim2.fromOffset(560, 414),
    Size = UDim2.fromOffset(124, 48),
    BackgroundColor3 = Theme.Surface,
    TextColor3 = Theme.Primary,
    BorderSizePixel = 0,
    Font = Theme.Brand,
    TextSize = 20,
    Selectable = true
})
Theme.MakeCorner(close, 8)
local closeStroke = Theme.MakeStroke(close, Theme.Line, 1, Enum.ApplyStrokeMode.Border)

local motion = create("TextButton", modal, {
    Name = "MotionToggle",
    Text = "Camera motion: On",
    Position = UDim2.fromOffset(36, 130),
    Size = UDim2.fromOffset(312, 52),
    BackgroundColor3 = Theme.Surface,
    TextColor3 = Theme.TextPrimary,
    BorderSizePixel = 0,
    Font = Theme.Body,
    TextSize = Theme.BodySize,
    Selectable = true
})
Theme.MakeCorner(motion, 8)
local motionStroke = Theme.MakeStroke(motion, Theme.Line, 1, Enum.ApplyStrokeMode.Border)

local flash = create("TextButton", modal, {
    Name = "FlashToggle",
    Text = "Impact flash: On",
    Position = UDim2.fromOffset(36, 196),
    Size = UDim2.fromOffset(312, 52),
    BackgroundColor3 = Theme.Surface,
    TextColor3 = Theme.TextPrimary,
    BorderSizePixel = 0,
    Font = Theme.Body,
    TextSize = Theme.BodySize,
    Selectable = true
})
Theme.MakeCorner(flash, 8)
local flashStroke = Theme.MakeStroke(flash, Theme.Line, 1, Enum.ApplyStrokeMode.Border)

local function fitDialogBody()
    local options=motion.Visible
    local y=options and 240 or 88
    modalBody.Position=UDim2.fromOffset(24,y)
    modalBody.Size=UDim2.fromOffset(modal.Size.X.Offset-48,math.max(48,modal.Size.Y.Offset-y-80))
end
local function navigationFocus()
    local enabled=not modal.Visible and not garagePanel.Visible
    for _,button in ipairs({play,garage,worldNav,races,settings,controls}) do button.Selectable=enabled end
end
modal:GetPropertyChangedSignal("Visible"):Connect(navigationFocus)
garagePanel:GetPropertyChangedSignal("Visible"):Connect(navigationFocus)
local function closeModal()
    modal.Visible, scrim.Visible = false, false
    garagePanel.Visible = false
    if UIS.GamepadEnabled then GuiService.SelectedObject = play end
end
close.Activated:Connect(closeModal)
scrim.Activated:Connect(closeModal)

controls.Activated:Connect(function()
    modalTitle.Text = "HOW TO PLAY"
    modalBody.Visible = true
    motion.Visible, flash.Visible = false, false
    modalBody.Position, modalBody.Size = UDim2.fromOffset(36, 96), UDim2.fromOffset(648, 300)
    modalBody.Text = "DRIVE   W A S D or arrow keys\nDRIFT   Hold Space while turning\nCAMERA  C to change view\n\nController: R2 / L2 to drive, left stick to steer, A to drift, Y to change camera.\nTouch: use the driving buttons and CAM to change view."
    fitDialogBody()
    modal.Visible, scrim.Visible = true, true
    GuiService.SelectedObject = close
end)
settings.Activated:Connect(function()
    modalTitle.Text = "MAKE IT YOUR RIDE"
    modalBody.Visible = true
    motion.Visible, flash.Visible = true, true
    modalBody.Position, modalBody.Size = UDim2.fromOffset(36, 268), UDim2.fromOffset(648, 120)
    modalBody.Text = "Preferences apply for this session."
    fitDialogBody()
    modal.Visible, scrim.Visible = true, true
    GuiService.SelectedObject = motion
end)
motion.Activated:Connect(function()
    local reduced = not player:GetAttribute("ReducedMotion")
    player:SetAttribute("ReducedMotion", reduced)
    motion.Text = reduced and "Camera motion: Reduced" or "Camera motion: On"
end)
flash.Activated:Connect(function()
    local enabled = not player:GetAttribute("ImpactFlash")
    player:SetAttribute("ImpactFlash", enabled)
    flash.Text = enabled and "Impact flash: On" or "Impact flash: Off"
end)

UIS.InputBegan:Connect(function(input, processed)
    if (modal.Visible or garagePanel.Visible) and input.KeyCode == Enum.KeyCode.ButtonB then closeModal() end
end)

-- Hover / focus stroke highlights.
local function bindHover(button, stroke, primary)
    local function focus(active)
        local goal = active and (primary and Theme.TextPrimary or Theme.Primary) or Theme.Line
        TweenService:Create(stroke, TweenInfo.new(0.12), {Color = goal, Thickness = active and 2 or 1}):Play()
    end
    button.MouseEnter:Connect(function() focus(true) end)
    button.MouseLeave:Connect(function() focus(false) end)
    button.SelectionGained:Connect(function() focus(true) end)
    button.SelectionLost:Connect(function() focus(false) end)
end
bindHover(play, playStroke, true)
bindHover(garage, garageStroke, false)
bindHover(worldNav, worldNavStroke, false)
bindHover(races, racesStroke, false)
bindHover(settings, settingsStroke, false)
bindHover(controls, controlsStroke, false)

worldNav.Activated:Connect(function()
    modalTitle.Text = "EXPLORE DISTRICTS"
    modalBody.Visible = true
    motion.Visible, flash.Visible = false, false
    modalBody.Position, modalBody.Size = UDim2.fromOffset(36, 96), UDim2.fromOffset(648, 300)
    modalBody.Text = [[PLANNED WORLD DISTRICTS:

• SOLARA COAST — Ocean boulevard, cliff overlooks & beach marina
• ALPINES — High mountain switchbacks, snow pass & summit observatory
• NEON METROPOLIS — Multi-tier skyways & illuminated night boulevards
• KARU DESERT — Canyons, dust speedways & salt flat speed traps
• JADE FOREST — Ancient temple river crossings & narrow forest corridors

These districts are in development. Fast travel is not available in this build.]]
    fitDialogBody()
    modal.Visible, scrim.Visible = true, true
    GuiService.SelectedObject = close
end)

races.Activated:Connect(function()
    modalTitle.Text = "CIRCUIT DEVELOPMENT ROSTER"
    modalBody.Visible = true
    motion.Visible, flash.Visible = false, false
    modalBody.Position, modalBody.Size = UDim2.fromOffset(36, 96), UDim2.fromOffset(648, 300)
    local circuitList = ""
    for idx, cId in ipairs(TrackDefs.OrderedIds) do
        local c = TrackDefs.GetCircuit(cId)
        if c then
            circuitList ..= string.format("%d. %s (%0.1f km, %d Turns, %s)\n", idx, c.Name, c.DistanceKm, c.Turns, c.Region)
        end
    end
    modalBody.Text = "PLANNED CIRCUITS (not all playable yet):\n\n" .. circuitList
    fitDialogBody()
    modal.Visible, scrim.Visible = true, true
    GuiService.SelectedObject = close
end)
bindHover(close, closeStroke, true)
bindHover(motion, motionStroke, false)
bindHover(flash, flashStroke, false)
bindHover(selectBtn, selectStroke, false)
bindHover(favBtn, favStroke, false)
bindHover(resetBtn, resetStroke, false)
bindHover(okBtn, okStroke, true)

-- Join flow.
local remotes = Shared:WaitForChild("Remotes")
local join = remotes:WaitForChild("JoinRace") :: RemoteEvent
local joinStatus = remotes:WaitForChild("JoinStatus") :: RemoteEvent

local pending, requestVersion = false, 0
play.Activated:Connect(function()
    if pending or modal.Visible or garagePanel.Visible then return end
    pending = true
    requestVersion += 1
    local version = requestVersion
    play.Caption.Text, feedback.Text = "JOINING THE GRID...", ""
    join:FireServer()
    task.delay(12, function()
        if pending and version == requestVersion then
            pending = false
            play.Caption.Text, feedback.Text = "TRY AGAIN", "The server is taking longer than expected. Tap to retry."
        end
    end)
end)

joinStatus.OnClientEvent:Connect(function(success, message)
    pending = false
    requestVersion += 1
    if not success then
        play.Caption.Text, feedback.Text = "TRY AGAIN", message or "Your car is not ready yet."
        return
    end
    player:SetAttribute("FrontendOpen", false)
    gui.Enabled = false
    GuiService.SelectedObject = nil
    local camera = workspace.CurrentCamera
    if camera then camera.CameraType = Enum.CameraType.Custom end
end)

remotes:WaitForChild("ReturnToGarageStatus").OnClientEvent:Connect(function(success,result)
    if not success then return end
    pending=false;requestVersion+=1
    player:SetAttribute("FrontendOpen",true)
    gui.Enabled=true
    modal.Visible,garagePanel.Visible,scrim.Visible=false,false,false
    play.Caption.Text="RACE  ·  JOIN GRID"
    local clock=require(Shared:WaitForChild("RaceDisplayMath"))
    feedback.Text=typeof(result)=="table" and string.format("P%d finish  ·  %s",result.Rank,clock.time(result.Time)) or "Back in the paddock. Choose your next race."
    if UIS.GamepadEnabled then GuiService.SelectedObject=play end
end)

-- Responsive reflow for narrow screens instead of shrinking buttons below touch size.
local elapsed = 0
local layoutMode = ""
local defaults = {}
for _, object in ipairs(canvas:GetDescendants()) do
    if object:IsA("GuiObject") then
        defaults[object] = {object.Position, object.Size, object:IsA("TextLabel") and object.TextSize or nil}
    end
end

local function box(object, x, y, w, h, size)
    object.Position, object.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
    if size then object.TextSize = size end
end

local function layout(viewport)
    local mode = viewport.X < viewport.Y and "portrait" or (viewport.Y < 600 and "compact" or "desktop")
    local width, height = canvasW, canvasH
    if mode == "portrait" then
        width, height = 480, 1120
    elseif mode == "compact" then
        width, height = 900, 450
    end
    canvas.Size = UDim2.fromOffset(width, height)
    scale.Scale = math.min(viewport.X / width, viewport.Y / height)
    if mode ~= layoutMode then
        layoutMode = mode
        for object, saved in pairs(defaults) do
            object.Position, object.Size = saved[1], saved[2]
            if saved[3] then object.TextSize = saved[3] end
        end
        if mode == "portrait" then
            box(topLine, 24, 44, 432, 1)
            box(brand, 24, 22, 320, 22, 20)
            versionTag.Visible, footer.Visible, rack.Visible, description.Visible = false, false, false, false
            status.Visible = false
            credits.Visible, workout.Visible, carInfo.Visible = false, false, false
            garageScale.Scale = 0.36
            box(title1, 20, 110, 440, 84, 72)
            box(title2, 20, 192, 440, 84, 72)
            box(kicker, 24, 296, 432, 24, 20)
            box(play, 24, 340, 432, 58)
            box(controls, 24, 410, 210, 52)
            box(settings, 246, 410, 210, 52)
            box(garage, 24, 474, 432, 52)
            box(worldNav,24,540,210,52)
            box(races,246,540,210,52)
            box(feedback,24,596,432,30)
            profileBadge.Visible,gems.Visible,drivingFooter.Visible=false,false,false
            box(card, 24, 644, 432, 150)
            box(cardTitle, 28, 42, 376, 40, 30)
            box(cardInfo, 28, 94, 376, 20, 14)
            box(garagePanel, 24, 760, 1200, 600)
            box(modal, 24, 150, 432, 520)
            box(modalTitle, 24, 16, 360, 40, 28)
            box(modalRule, 24, 66, 384, 1)
            box(modalBody, 24, 82, 384, 340)
            box(close, 284, 456, 124, 48)
            box(motion, 24, 120, 384, 52)
            box(flash, 24, 186, 384, 52)
        elseif mode == "compact" then
            versionTag.Visible, footer.Visible, drivingFooter.Visible = false, false, false
            carInfo.Visible, workout.Visible, description.Visible, profileBadge.Visible = false, false, false, false
            credits.Visible, gems.Visible, status.Visible = false, false, false
            rack.Visible=false
            box(topLine,24,40,852,1)
            box(brand,24,12,320,24,20)
            box(title1,24,62,600,60,52)
            box(title2,24,120,600,60,52)
            box(kicker,24,182,852,24,16)
            local buttons={play,garage,worldNav,races,settings,controls}
            for i,button in ipairs(buttons) do
                box(button,24+((i-1)%2)*260,220+math.floor((i-1)/2)*62,248,52)
                button.Caption.TextSize=16
                button.Caption.Size=UDim2.new(1,-68,1,0)
                button.Num.Size=UDim2.new(0,34,1,0)
            end
            box(feedback,24,408,510,30,14)
            box(card,560,220,316,164)
            box(cardTitle,20,42,276,38,23)
            box(cardInfo,20,88,276,40,12)
            cardInfo.TextWrapped=true
            box(cardDesc,20,130,276,26,11)
            garageScale.Scale=.7
            box(garagePanel,30,12,1200,600)
            box(modal,90,14,720,420)
            box(modalTitle,24,14,640,40,26)
            box(modalRule,24,62,672,1)
            box(modalBody,24,80,672,260,16)
            box(close,566,356,124,52)
            box(motion,24,92,320,52)
            box(flash,24,154,320,52)
        else
            versionTag.Visible, footer.Visible, description.Visible = true, true, true
            status.Visible, rack.Visible = true, true
            credits.Visible, workout.Visible, carInfo.Visible = true, true, true
            profileBadge.Visible,gems.Visible,drivingFooter.Visible=true,true,true
            local buttons={play,garage,worldNav,races,settings,controls}
            for i,button in ipairs(buttons) do
                box(button,48+((i-1)%2)*310,560+math.floor((i-1)/2)*72,296,60)
                button.Caption.TextSize=18
                button.Caption.Size=UDim2.new(1,-72,1,0)
                button.Num.Size=UDim2.new(0,34,1,0)
            end
            box(feedback,48,786,606,46)
            garageScale.Scale = 1
            box(garagePanel, 240, 180, 1200, 600)
        end
    end
end

RunService:BindToRenderStep("ApexMenuCamera", Enum.RenderPriority.Camera.Value + 2, function(dt)
    if not gui.Enabled then return end
    local camera = workspace.CurrentCamera
    if not camera then return end
    layout(shade.AbsoluteSize)
    elapsed += dt
    local world = workspace:FindFirstChild("RumbleRidesWorld") or workspace:FindFirstChild("ApexCoastWorld")
    local focus = world and world:GetAttribute("MenuFocusPoint") or Vector3.new(0, 15, 0)
    local eye = world and world:GetAttribute("MenuCameraPosition") or Vector3.new(80, 60, 100)
    if not player:GetAttribute("ReducedMotion") then
        eye += Vector3.new(math.sin(elapsed * 0.09) * 12, math.sin(elapsed * 0.12) * 2, 0)
    end
    camera.CameraType, camera.FieldOfView = Enum.CameraType.Scriptable, 60
    camera.CFrame = CFrame.lookAt(eye, focus)
end)

status.Text = "GRID STATUS: READY"
UIS.LastInputTypeChanged:Connect(function(input)
    if gui.Enabled and input.Name:find("Gamepad") then
        if garagePanel.Visible then GuiService.SelectedObject=okBtn
        elseif modal.Visible then GuiService.SelectedObject=close
        else GuiService.SelectedObject=play end
    end
end)
if UIS.GamepadEnabled then GuiService.SelectedObject = play end
player:SetAttribute("FrontendReady", true)
