-- Run in Edit mode. Preserves the racing line, checkpoint triggers, and archived circuits.
local World = workspace:WaitForChild("RumbleRidesWorld")
local Storage = game:GetService("ServerStorage")
local Lighting = game:GetService("Lighting")
local track = World:WaitForChild("Track")
local archives = World:FindFirstChild("TrackSets")
if archives then archives.Parent = Storage end
local backup = Storage:FindFirstChild("BeforeGlacierPolish")
if not backup then
    backup = Instance.new("Folder")
    backup.Name = "BeforeGlacierPolish"
    track:Clone().Parent = backup
    local lighting = Instance.new("Configuration")
    lighting.Name = "LightingSettings"
    for _, prop in ipairs({"ClockTime", "Brightness", "Ambient", "OutdoorAmbient", "ExposureCompensation"}) do
        lighting:SetAttribute(prop, Lighting[prop])
    end
    lighting.Parent = backup
    backup.Parent = Storage
end
local extras = backup:FindFirstChild("WorkspaceExtras") or Instance.new("Folder")
extras.Name, extras.Parent = "WorkspaceExtras", backup
for _, name in ipairs({"Baseplate", "DEBUG_true_nil", "A-Chassis 6C by Novena"}) do
    local object = workspace:FindFirstChild(name)
    if object then object.Parent = extras end
end
local previous = World:FindFirstChild("Presentation")
if previous then previous:Destroy() end -- Only our generated presentation is replaced.
local scene = Instance.new("Model")
scene.Name = "Presentation"
scene.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
scene.Parent = World
local C = {
    navy = Color3.fromRGB(23, 40, 59), asphalt = Color3.fromRGB(57, 77, 94),
    snow = Color3.fromRGB(237, 246, 249), ice = Color3.fromRGB(110, 211, 231),
    yellow = Color3.fromRGB(255, 204, 52), pine = Color3.fromRGB(24, 86, 93),
}
local function part(name, size, cf, color, material, class)
    local p = Instance.new(class or "Part")
    p.Name, p.Size, p.CFrame = name, size, cf
    p.Color, p.Material = color, material or Enum.Material.SmoothPlastic
    p.Anchored, p.CanCollide, p.CanTouch = true, false, false
    p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
    p.Parent = scene
    return p
end
local function sign(p, text, color, face)
    local ui = Instance.new("SurfaceGui")
    ui.Face = face or Enum.NormalId.Front
    ui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
    ui.PixelsPerStud = 32
    ui.LightInfluence = 0
    ui.Parent = p
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text, label.TextColor3 = text, color or C.snow
    label.Font, label.TextScaled = Enum.Font.FredokaOne, true
    label.Parent = ui
    local pad = Instance.new("UIPadding")
    pad.PaddingLeft, pad.PaddingRight = UDim.new(0.04, 0), UDim.new(0.04, 0)
    pad.Parent = label
end
local roads = {}
for _, p in ipairs(track:GetChildren()) do
    if p:IsA("BasePart") and p.Name:match("^Road_%d+$") then table.insert(roads, p) end
end
table.sort(roads, function(a, b) return tonumber(a.Name:match("%d+")) < tonumber(b.Name:match("%d+")) end)
assert(#roads > 20, "Expected existing Glacier Gauntlet road segments")
for i, road in ipairs(roads) do
    local original = road:GetAttribute("PrePolishSize") or road.Size
    road:SetAttribute("PrePolishSize", original)
    road.Size = Vector3.new(original.X, original.Y, original.Z + 6.5)
    road.Color = i >= 21 and i <= 37 and Color3.fromRGB(75, 130, 151) or C.asphalt
    road.Material = Enum.Material.Asphalt
    road.CustomPhysicalProperties = PhysicalProperties.new(1, 0.35, 0, 100, 100)
    for _, side in ipairs({-1, 1}) do
        part("EdgeLine_" .. i, Vector3.new(0.55, 0.06, road.Size.Z), road.CFrame * CFrame.new(side * 16.4, 1.05, 0), C.snow)
        part("Curb_" .. i, Vector3.new(1.4, 0.12, road.Size.Z), road.CFrame * CFrame.new(side * 17.4, 1.08, 0), i % 2 == 0 and C.ice or C.snow)
    end
    part("LaneDash_" .. i, Vector3.new(0.45, 0.07, 8), road.CFrame * CFrame.new(0, 1.08, 0), C.yellow)
    if i % 5 == 0 then
        local cf = road.CFrame * CFrame.new(23, 0, 0)
        part("MarkerPole", Vector3.new(0.7, 8, 0.7), cf * CFrame.new(0, 4, 0), C.navy)
        part("MarkerFlag", Vector3.new(4.5, 3, 0.2), cf * CFrame.new(1.8, 7.2, 0), i % 10 == 0 and C.yellow or C.ice)
    end
end
local oldVisuals = backup:FindFirstChild("OldGateVisuals") or Instance.new("Folder")
oldVisuals.Name, oldVisuals.Parent = "OldGateVisuals", backup
for _, p in ipairs(track:GetChildren()) do
    if p:IsA("BasePart") and p.Name:match("^CPGate") then p.Parent = oldVisuals end
    if p:IsA("BasePart") and p.Name:match("^Barrier_") then
        p.Color = p.Name:find("_L") and C.ice or C.snow
        p.Material = Enum.Material.SmoothPlastic
        local original = p:GetAttribute("PrePolishSize") or p.Size
        p:SetAttribute("PrePolishSize", original)
        p.Size = Vector3.new(original.X, original.Y, original.Z + 5.5)
    end
end
local checkpoints = World:WaitForChild("Checkpoints")
local start
for _, gate in ipairs(checkpoints:GetChildren()) do
    if gate:IsA("BasePart") then
        local index = gate:GetAttribute("Index")
        local base = gate.CFrame * CFrame.new(0, -8, 0)
        if index == 1 then start = base end
        local isStart = index == 1
        for _, side in ipairs({-1, 1}) do
            part("GateTower_" .. tostring(index), Vector3.new(4, 25, 5), base * CFrame.new(side * 26, 12.5, 0), C.navy)
            part("TowerAccent", Vector3.new(4.15, 1.1, 5.15), base * CFrame.new(side * 26, 7, 0), C.yellow)
            part("TowerLight", Vector3.new(0.8, 16, 5.1), base * CFrame.new(side * 26, 15, 0), C.ice, Enum.Material.Neon)
        end
        local board = part("GateBanner_" .. tostring(index), Vector3.new(57, isStart and 8 or 4.5, 4), base * CFrame.new(0, 25, 0), isStart and C.yellow or C.navy)
        local title = isStart and "RUMBLE RIDES" or ("CHECKPOINT  " .. tostring(index))
        sign(board, title, isStart and C.navy or C.snow)
        sign(board, title, isStart and C.navy or C.snow, Enum.NormalId.Back)
        if isStart then
            local sub = part("CircuitName", Vector3.new(42, 3, 1), base * CFrame.new(0, 19.5, 0), C.navy)
            sign(sub, "GLACIER GAUNTLET", C.ice)
            for n = -4, 4 do
                part("GantryCheck", Vector3.new(5.5, 0.65, 4.1), base * CFrame.new(n * 5.5, 29.5, 0), n % 2 == 0 and C.navy or C.snow)
            end
        end
    end
end
assert(start, "Start checkpoint required")
World:SetAttribute("TrackName", "Glacier Gauntlet")
World:SetAttribute("MenuFocusPoint", (start * CFrame.new(0, 8, -20)).Position)
World:SetAttribute("MenuCameraPosition", (start * CFrame.new(90, 54, 100)).Position)
World:SetAttribute("PresentationVersion", 1)
for _, p in ipairs(World.BoostPads:GetChildren()) do
    if p:IsA("BasePart") then
        p.Color = C.ice
        p.Material = Enum.Material.Neon
        local uiPart = part("BoostArrow", Vector3.new(p.Size.X * 0.8, 0.1, p.Size.Z * 0.8), p.CFrame * CFrame.new(0, p.Size.Y / 2 + 0.1, 0), C.ice)
        sign(uiPart, ">>>", C.navy, Enum.NormalId.Top)
    end
end
-- Scenery stays clear of the road, using the actual road bounds for placement.
local function clearOfRoad(position, radius)
    for _, road in ipairs(roads) do
        local localPoint = road.CFrame:PointToObjectSpace(position)
        if math.abs(localPoint.X) < road.Size.X / 2 + radius and math.abs(localPoint.Z) < road.Size.Z / 2 + radius then return false end
    end
    return true
end
local rng = Random.new(7142)
for i = 1, 95 do
    local pos = Vector3.new(rng:NextNumber(-540, 720), 0, rng:NextNumber(-180, 660))
    if clearOfRoad(pos, 30) then
        local height = rng:NextNumber(16, 30)
        part("PineTrunk", Vector3.new(2.2, height * 0.65, 2.2), CFrame.new(pos + Vector3.new(0, height * 0.3, 0)), C.navy, Enum.Material.Wood)
        for tier = 0, 2 do
            local width = height * (0.5 - tier * 0.1)
            local p = part("AlpinePine", Vector3.new(width, height * 0.55, width), CFrame.new(pos + Vector3.new(0, height * (0.45 + tier * 0.19), 0)), tier == 2 and C.snow or C.pine)
            local mesh = Instance.new("SpecialMesh")
            mesh.MeshType = Enum.MeshType.Sphere
            mesh.Scale = Vector3.new(1, 1.15, 1)
            mesh.Parent = p
        end
    end
end
for i = 1, 17 do
    local angle = i * math.pi * 2 / 17
    local pos = Vector3.new(90 + math.cos(angle) * 1010, 0, 240 + math.sin(angle) * 820)
    local height = rng:NextNumber(130, 250)
    for tier = 0, 2 do
        local scale = 1 - tier * 0.24
        part("GlacierPeak", Vector3.new(230 * scale, height * scale, 180 * scale), CFrame.new(pos + Vector3.new(0, height * 0.35 + tier * height * 0.19, 0)) * CFrame.Angles(0, angle, 0), tier == 2 and C.snow or Color3.fromRGB(144, 186, 207), Enum.Material.Slate, "WedgePart")
    end
end
for _, index in ipairs({26, 36, 56, 73, 77}) do
    local road = roads[index]
    local board = part("TurnChevrons", Vector3.new(14, 5, 1), road.CFrame * CFrame.new(26, 5, -6), C.navy)
    sign(board, "> > >", C.yellow)
end
local snowfield = track:FindFirstChild("Snowfield")
if snowfield and snowfield:IsA("BasePart") then snowfield.Color = C.snow; snowfield.Size = Vector3.new(2600, 4, 2400) end
Lighting.ClockTime, Lighting.Brightness = 14.6, 2.5
Lighting.Ambient = Color3.fromRGB(107, 125, 144)
Lighting.OutdoorAmbient = Color3.fromRGB(163, 186, 204)
Lighting.ExposureCompensation = 0.05
local atmosphere = Lighting:FindFirstChild("RumbleAtmosphere") or Instance.new("Atmosphere")
atmosphere.Name, atmosphere.Density, atmosphere.Haze = "RumbleAtmosphere", 0.23, 1
atmosphere.Color, atmosphere.Decay = Color3.fromRGB(190, 221, 238), Color3.fromRGB(143, 173, 204)
atmosphere.Parent = Lighting
return {roads = #roads, presentationParts = #scene:GetChildren(), checkpoints = #checkpoints:GetChildren(), name = "Glacier Gauntlet"}
