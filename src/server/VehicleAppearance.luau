--!strict
-- APEX COAST — Vehicle Appearance & Widebody Supercar Pipeline
-- Direct implementation of Reference Board 1 (Blender-to-Roblox Hero Widebody Supercar)

local ServerStorage = game:GetService("ServerStorage")
local VehicleAppearance = {}

-- Cache for procedural model if no imported FBX/mesh exists
local cachedTemplate: Model? = nil

local function buildProceduralWidebody(): Model
    if cachedTemplate then return cachedTemplate end

    local model = Instance.new("Model")
    model.Name = "AC_Widebody_Supercar"

    -- Base dimensions: Length = 15 studs, Width = 7.6 studs, Height = 3.6 studs
    local function part(name: string, size: Vector3, cf: CFrame, color: Color3, mat: Enum.Material, parent: Instance): Part
        local p = Instance.new("Part")
        p.Name = name
        p.Size = size
        p.CFrame = cf
        p.Color = color
        p.Material = mat
        p.TopSurface = Enum.SurfaceType.Smooth
        p.BottomSurface = Enum.SurfaceType.Smooth
        p.CanCollide = false
        p.CanTouch = false
        p.CanQuery = false
        p.Massless = true
        p.Anchored = false
        p.Parent = parent
        return p
    end

    local function wedge(name: string, size: Vector3, cf: CFrame, color: Color3, mat: Enum.Material, parent: Instance): WedgePart
        local w = Instance.new("WedgePart")
        w.Name = name
        w.Size = size
        w.CFrame = cf
        w.Color = color
        w.Material = mat
        w.TopSurface = Enum.SurfaceType.Smooth
        w.BottomSurface = Enum.SurfaceType.Smooth
        w.CanCollide = false
        w.CanTouch = false
        w.CanQuery = false
        w.Massless = true
        w.Anchored = false
        w.Parent = parent
        return w
    end

    local origin = CFrame.identity
    local bodyColor = Color3.fromRGB(15, 60, 210)       -- Sapphire Blue Metallic
    local carbonColor = Color3.fromRGB(22, 22, 24)      -- Carbon Aero
    local glassColor = Color3.fromRGB(18, 22, 28)       -- Smoked Tint Glass
    local chromeColor = Color3.fromRGB(210, 215, 225)   -- Polished Titanium/Chrome

    -- 1. Main Sculpted Body & Flared Fenders
    local mainBody = part("Body_Center", Vector3.new(6.8, 1.6, 9.5), origin * CFrame.new(0, 0.4, 0), bodyColor, Enum.Material.SmoothPlastic, model)
    model.PrimaryPart = mainBody

    -- Sloping aerodynamic hood
    wedge("Body_Hood_Slope", Vector3.new(6.6, 1.2, 4.0), origin * CFrame.new(0, 0.4, -4.8) * CFrame.Angles(0, math.rad(180), 0), bodyColor, Enum.Material.SmoothPlastic, model)
    -- Nose cone bumper
    part("Body_Nose_Bumper", Vector3.new(6.8, 1.0, 1.8), origin * CFrame.new(0, -0.2, -6.6), bodyColor, Enum.Material.SmoothPlastic, model)

    -- Flared front widebody fenders
    for sign = -1, 1, 2 do
        part("Fender_Front_" .. (sign > 0 and "R" or "L"), Vector3.new(0.9, 1.8, 3.8), origin * CFrame.new(sign * 3.7, 0.3, -4.5), bodyColor, Enum.Material.SmoothPlastic, model)
        part("Fender_Rear_" .. (sign > 0 and "R" or "L"), Vector3.new(1.1, 2.1, 4.4), origin * CFrame.new(sign * 3.8, 0.5, 3.8), bodyColor, Enum.Material.SmoothPlastic, model)
    end

    -- Fastback rear decklid & tail
    wedge("Body_Rear_Fastback", Vector3.new(6.4, 1.3, 3.2), origin * CFrame.new(0, 0.65, 4.2), bodyColor, Enum.Material.SmoothPlastic, model)
    part("Body_Rear_Fascia", Vector3.new(7.2, 1.2, 1.5), origin * CFrame.new(0, 0.2, 6.2), bodyColor, Enum.Material.SmoothPlastic, model)

    -- 2. Greenhouse & Smoked Aerodynamic Glass
    local cabin = part("Cabin_Glass", Vector3.new(5.4, 1.4, 4.8), origin * CFrame.new(0, 1.6, -0.3), glassColor, Enum.Material.Glass, model)
    cabin.Transparency = 0.45
    local windshield = wedge("Windshield", Vector3.new(5.2, 1.4, 2.2), origin * CFrame.new(0, 1.6, -3.2) * CFrame.Angles(0, math.rad(180), 0), glassColor, Enum.Material.Glass, model)
    windshield.Transparency = 0.45
    local rearWindow = wedge("RearWindow", Vector3.new(5.0, 1.4, 2.4), origin * CFrame.new(0, 1.6, 2.7), glassColor, Enum.Material.Glass, model)
    rearWindow.Transparency = 0.45

    -- 3. Carbon Fiber Aero Kit
    -- Front Splitter with winglets
    part("Aero_Splitter", Vector3.new(7.6, 0.2, 3.2), origin * CFrame.new(0, -0.7, -6.8), carbonColor, Enum.Material.Metal, model)
    for sign = -1, 1, 2 do
        part("Splitter_Canard_" .. (sign > 0 and "R" or "L"), Vector3.new(0.2, 0.8, 1.2), origin * CFrame.new(sign * 3.9, -0.3, -6.8), carbonColor, Enum.Material.Metal, model)
    end

    -- Carbon side skirts with vortex fins
    for sign = -1, 1, 2 do
        part("Side_Skirt_" .. (sign > 0 and "R" or "L"), Vector3.new(0.6, 0.2, 7.6), origin * CFrame.new(sign * 3.7, -0.65, 0), carbonColor, Enum.Material.Metal, model)
        part("Skirt_Winglet_" .. (sign > 0 and "R" or "L"), Vector3.new(0.2, 0.7, 0.8), origin * CFrame.new(sign * 4.0, -0.3, 1.8), carbonColor, Enum.Material.Metal, model)
    end

    -- Rear Race Diffuser with 4 vertical strakes
    part("Aero_Diffuser_Base", Vector3.new(7.4, 0.3, 2.6), origin * CFrame.new(0, -0.55, 6.4) * CFrame.Angles(math.rad(12), 0, 0), carbonColor, Enum.Material.Metal, model)
    for _, strakeX in ipairs({ -2.2, -0.75, 0.75, 2.2 }) do
        part("Diffuser_Fin", Vector3.new(0.15, 0.7, 2.2), origin * CFrame.new(strakeX, -0.5, 6.4) * CFrame.Angles(math.rad(12), 0, 0), carbonColor, Enum.Material.Metal, model)
    end

    -- High-Mount GT Wing with twin pylons and endplates
    part("GT_Pylon_L", Vector3.new(0.2, 1.6, 0.6), origin * CFrame.new(-1.8, 1.8, 5.8) * CFrame.Angles(math.rad(-14), 0, 0), carbonColor, Enum.Material.Metal, model)
    part("GT_Pylon_R", Vector3.new(0.2, 1.6, 0.6), origin * CFrame.new(1.8, 1.8, 5.8) * CFrame.Angles(math.rad(-14), 0, 0), carbonColor, Enum.Material.Metal, model)
    part("GT_Wing_Blade", Vector3.new(7.8, 0.2, 1.8), origin * CFrame.new(0, 2.45, 6.1) * CFrame.Angles(math.rad(6), 0, 0), carbonColor, Enum.Material.Metal, model)
    for sign = -1, 1, 2 do
        part("GT_Endplate_" .. (sign > 0 and "R" or "L"), Vector3.new(0.15, 1.1, 2.2), origin * CFrame.new(sign * 4.0, 2.45, 6.1) * CFrame.Angles(math.rad(6), 0, 0), carbonColor, Enum.Material.Metal, model)
    end

    -- 4. Emissive LED Lighting
    -- Front LED Headlight Strips & Projectors
    for sign = -1, 1, 2 do
        local headLight = part("Headlight_LED_" .. (sign > 0 and "R" or "L"), Vector3.new(1.4, 0.35, 0.4), origin * CFrame.new(sign * 2.4, 0.15, -7.2) * CFrame.Angles(0, math.rad(sign * -15), 0), Color3.fromRGB(225, 245, 255), Enum.Material.Neon, model)
        headLight.Transparency = 0.05
    end

    -- Rear continuous full-width taillight bar
    local tailLight = part("Taillight_LED_Bar", Vector3.new(7.0, 0.3, 0.3), origin * CFrame.new(0, 0.55, 6.95), Color3.fromRGB(255, 25, 25), Enum.Material.Neon, model)
    tailLight.Transparency = 0.05

    -- Center F1 rain light on diffuser
    local f1Light = part("F1_Rain_Light", Vector3.new(0.8, 0.6, 0.2), origin * CFrame.new(0, -0.65, 7.1), Color3.fromRGB(255, 30, 30), Enum.Material.Neon, model)
    f1Light.Transparency = 0.05

    -- 5. Quad Titanium Exhaust Tips
    for sign = -1, 1, 2 do
        for _, exOffset in ipairs({ 1.7, 2.3 }) do
            local tip = part("Exhaust_Tip", Vector3.new(0.5, 0.5, 1.2), origin * CFrame.new(sign * exOffset, -0.3, 6.8), chromeColor, Enum.Material.Metal, model)
            tip.Shape = Enum.PartType.Cylinder
            tip.CFrame = origin * CFrame.new(sign * exOffset, -0.3, 6.8) * CFrame.Angles(0, 0, math.rad(90))
        end
    end

    -- 6. Interior Racing Cockpit & Digital Telemetry Screen
    part("Cockpit_Dash", Vector3.new(5.0, 0.8, 1.6), origin * CFrame.new(0, 1.05, -1.8), Color3.fromRGB(30, 30, 34), Enum.Material.SmoothPlastic, model)
    -- Glowing digital cluster display
    local dashScreen = part("Dash_Digital_Screen", Vector3.new(1.8, 0.7, 0.1), origin * CFrame.new(-1.2, 1.25, -1.0) * CFrame.Angles(math.rad(-20), 0, 0), Color3.fromRGB(0, 220, 255), Enum.Material.Neon, model)
    dashScreen.Transparency = 0.1
    -- Racing steering wheel
    local wheelRim = part("Steering_Wheel", Vector3.new(1.1, 1.1, 0.2), origin * CFrame.new(-1.2, 1.2, -0.5) * CFrame.Angles(math.rad(25), 0, 0), Color3.fromRGB(20, 20, 20), Enum.Material.Rubber, model)
    wheelRim.Shape = Enum.PartType.Cylinder

    -- Racing bucket seats
    for sign = -1, 1, 2 do
        part("Seat_Base_" .. (sign > 0 and "R" or "L"), Vector3.new(1.8, 0.6, 2.0), origin * CFrame.new(sign * 1.3, 0.2, 0.2), Color3.fromRGB(25, 25, 30), Enum.Material.SmoothPlastic, model)
        part("Seat_Back_" .. (sign > 0 and "R" or "L"), Vector3.new(1.8, 2.2, 0.5), origin * CFrame.new(sign * 1.3, 1.2, 1.1) * CFrame.Angles(math.rad(-15), 0, 0), Color3.fromRGB(25, 25, 30), Enum.Material.SmoothPlastic, model)
    end

    -- 7. High-Performance Forged Wheels with Drilled Rotors & Red Brembo Calipers
    local wheelData = {
        { Name = "Wheel_FL", Pos = Vector3.new(-3.8, -0.65, -4.5), Left = true },
        { Name = "Wheel_FR", Pos = Vector3.new(3.8, -0.65, -4.5), Left = false },
        { Name = "Wheel_RL", Pos = Vector3.new(-3.95, -0.55, 4.0), Left = true, Wide = true },
        { Name = "Wheel_RR", Pos = Vector3.new(3.95, -0.55, 4.0), Left = false, Wide = true },
    }

    for _, wd in ipairs(wheelData) do
        local wThick = wd.Wide and 1.6 or 1.3
        local wDia = wd.Wide and 3.2 or 3.0

        -- Rubber tire
        local tire = part(wd.Name .. "_Tire", Vector3.new(wThick, wDia, wDia), origin * CFrame.new(wd.Pos) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(20, 20, 22), Enum.Material.Rubber, model)
        tire.Shape = Enum.PartType.Cylinder

        -- Forged Alloy Rim
        local rim = part(wd.Name .. "_Rim", Vector3.new(wThick + 0.05, wDia * 0.72, wDia * 0.72), origin * CFrame.new(wd.Pos) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(45, 48, 55), Enum.Material.Metal, model)
        rim.Shape = Enum.PartType.Cylinder

        -- Cross-drilled steel brake rotor
        local rotor = part(wd.Name .. "_Rotor", Vector3.new(0.2, wDia * 0.60, wDia * 0.60), origin * CFrame.new(wd.Pos.X + (wd.Left and 0.4 or -0.4), wd.Pos.Y, wd.Pos.Z) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(160, 165, 175), Enum.Material.Metal, model)
        rotor.Shape = Enum.PartType.Cylinder

        -- Glossy Brembo-Red Caliper
        part(wd.Name .. "_Caliper", Vector3.new(0.4, 0.75, 0.9), origin * CFrame.new(wd.Pos.X + (wd.Left and 0.4 or -0.4), wd.Pos.Y + wDia * 0.22, wd.Pos.Z - 0.2), Color3.fromRGB(220, 25, 25), Enum.Material.SmoothPlastic, model)
    end

    -- Save to ServerStorage for future fast cloning
    model.Parent = ServerStorage
    cachedTemplate = model
    return model
end

function VehicleAppearance.Apply(car: Model): boolean
    -- 1. Check for imported FBX / Mesh model in ServerStorage
    local template = ServerStorage:FindFirstChild("AC_Widebody_Supercar")
        or ServerStorage:FindFirstChild("Widebody_Supercar")
        or ServerStorage:FindFirstChild("ApexVisual")
        or ServerStorage:FindFirstChild("BoulderMobileVisual")

    -- 2. If no imported mesh in ServerStorage, generate the procedural Widebody GT Supercar
    if not template or not template:IsA("Model") or not template:FindFirstChildWhichIsA("BasePart", true) then
        template = buildProceduralWidebody()
    end

    local chassis = car.PrimaryPart
    if not chassis then return false end

    local visual = template:Clone()
    visual.Name = "AC_Visual_Widebody"

    -- Remove any stray scripts from imported assets
    for _, item in ipairs(visual:GetDescendants()) do
        if item:IsA("BaseScript") then item:Destroy() end
    end

    visual:PivotTo(CFrame.identity)
    local bounds, size = visual:GetBoundingBox()
    if size.Z < 0.01 then visual:Destroy(); return false end

    -- Scale model to match realistic supercar length (15.5 studs / 4.7 meters)
    local targetLength = template:GetAttribute("VisualLength") or 15.5
    if typeof(targetLength) ~= "number" or targetLength <= 0 then targetLength = 15.5 end
    visual:ScaleTo(visual:GetScale() * targetLength / size.Z)

    local scaledBounds, scaledSize = visual:GetBoundingBox()
    local yaw = template:GetAttribute("VisualYawDegrees")
    if typeof(yaw) ~= "number" then yaw = 0 end

    -- Perfect alignment over physical chassis
    local target = chassis.CFrame * CFrame.new(0, -0.4, 0) * CFrame.Angles(0, math.rad(yaw), 0)
    visual:PivotTo(target * scaledBounds:Inverse() * visual:GetPivot())

    -- Hide prototype chassis and cartoon parts
    for _, item in ipairs(car:GetDescendants()) do
        if item:IsA("BasePart") and not item:IsDescendantOf(visual) then
            item.Transparency = 1
        end
    end

    -- Anchor-free, massless, weld to chassis
    for _, item in ipairs(visual:GetDescendants()) do
        if item:IsA("BasePart") then
            item.Anchored = false
            item.Massless = true
            item.CanCollide = false
            item.CanTouch = false
            item.CanQuery = false

            local weld = Instance.new("WeldConstraint")
            weld.Part0 = chassis
            weld.Part1 = item
            weld.Parent = item
        end
    end

    visual.Parent = car
    return template:GetAttribute("HidePlayerAvatar") == true
end

return VehicleAppearance

