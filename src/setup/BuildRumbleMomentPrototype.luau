-- Creates an isolated bridge-choice blockout 1,000 studs away from the live circuit.
-- Run in Studio Edit mode. This does not alter RumbleRidesWorld or its active track.

local Workspace = game:GetService("Workspace")
local name = "ChaosCupBridgePrototype"
assert(not Workspace:FindFirstChild(name), "prototype already exists; inspect it before rebuilding")

local root = Instance.new("Folder")
root.Name = name
root.Parent = Workspace
local origin = Vector3.new(1000, 12, 1000)

local function part(label: string, a: Vector3, b: Vector3, width: number, color: Color3, material: Enum.Material): Part
    local center = origin + (a + b) / 2
    local segment = Instance.new("Part")
    segment.Name = label
    segment.Anchored = true
    segment.TopSurface = Enum.SurfaceType.Smooth
    segment.BottomSurface = Enum.SurfaceType.Smooth
    segment.Size = Vector3.new(width, 2, (b - a).Magnitude + 2)
    segment.CFrame = CFrame.lookAt(center, origin + b)
    segment.Color = color
    segment.Material = material
    segment.Parent = root
    return segment
end

local road = Color3.fromRGB(49, 58, 68)
part("Approach", Vector3.new(0, 0, -90), Vector3.new(0, 0, 0), 26, road, Enum.Material.Asphalt)
part("SafeRouteA", Vector3.new(0, 0, 0), Vector3.new(42, 0, 28), 26, road, Enum.Material.Asphalt)
part("SafeRouteB", Vector3.new(42, 0, 28), Vector3.new(42, 0, 72), 26, road, Enum.Material.Asphalt)
part("SafeRouteC", Vector3.new(42, 0, 72), Vector3.new(0, 0, 100), 26, road, Enum.Material.Asphalt)
part("Exit", Vector3.new(0, 0, 100), Vector3.new(0, 0, 190), 26, road, Enum.Material.Asphalt)

local bridge = Instance.new("Model")
bridge.Name = "RumbleBridge"
bridge:SetAttribute("Phase", "idle")
bridge.Parent = root
local shortcut = part("ShortcutSurface", Vector3.new(0, 0, 0), Vector3.new(0, 0, 100), 20, Color3.fromRGB(255, 177, 54), Enum.Material.Metal)
shortcut.Parent = bridge
shortcut.CanCollide = true
shortcut.Transparency = 0

local gate = Instance.new("Part")
gate.Name = "EntryGate"
gate.Anchored = true
gate.Size = Vector3.new(20, 7, 2)
gate.CFrame = CFrame.new(origin + Vector3.new(0, 4.5, 16))
gate.Material = Enum.Material.Metal
gate.Color = Color3.fromRGB(255, 177, 54)
gate.Parent = bridge

for _, z in ipairs({4, 96}) do
    local beacon = Instance.new("Part")
    beacon.Name = "WarningBeacon"
    beacon.Anchored = true
    beacon.CanCollide = false
    beacon.Material = Enum.Material.Neon
    beacon.Color = Color3.fromRGB(255, 202, 63)
    beacon.Size = Vector3.new(25, 2, 2)
    beacon.CFrame = CFrame.new(origin + Vector3.new(0, 4, z))
    beacon.Parent = bridge
end

local backdrop = Instance.new("Part")
backdrop.Name = "GapMarker"
backdrop.Anchored = true
backdrop.CanCollide = false
backdrop.Size = Vector3.new(32, 1, 104)
backdrop.CFrame = CFrame.new(origin + Vector3.new(0, -16, 50))
backdrop.Color = Color3.fromRGB(38, 65, 81)
backdrop.Material = Enum.Material.SmoothPlastic
backdrop.Parent = root

return {folder = root.Name, safeSegments = 3, bridgeLength = shortcut.Size.Z}
