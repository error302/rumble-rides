-- Original Patchwork concept, built locally for the front-end showroom only.
-- No imported assets, running scripts, physics, or dependency on the active race.
local Showroom = {}
function Showroom.mount(parent)
    local viewport = Instance.new("ViewportFrame")
    viewport.Name = "Showroom"
    viewport.BackgroundTransparency = 1
    viewport.Ambient = Color3.fromRGB(172, 184, 199)
    viewport.LightColor = Color3.fromRGB(255, 239, 209)
    viewport.LightDirection = Vector3.new(-1, -1, -0.6)
    viewport.Parent = parent
    local world = Instance.new("WorldModel")
    world.Parent = viewport
    local camera = Instance.new("Camera")
    camera.FieldOfView = 34
    camera.Parent = viewport
    viewport.CurrentCamera = camera
    local car = Instance.new("Model")
    car.Name = "PatchworkConcept"
    car.Parent = world
    local yellow = Color3.fromRGB(255, 183, 44)
    local ivory = Color3.fromRGB(225, 230, 212)
    local black = Color3.fromRGB(29, 40, 48)
    local silver = Color3.fromRGB(131, 158, 165)
    local red = Color3.fromRGB(208, 72, 48)
    local function part(name, size, cf, color, shape, target)
        local p = Instance.new("Part")
        p.Name, p.Size, p.CFrame, p.Color = name, size, cf, color
        p.Anchored, p.CanCollide, p.CastShadow = true, false, true
        p.Material = Enum.Material.SmoothPlastic
        p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
        if shape then p.Shape = shape end
        p.Parent = target or car
        return p
    end
    local function bar(name, a, b, radius, color)
        local delta = b - a
        return part(name, Vector3.new(delta.Magnitude, radius, radius), CFrame.lookAt((a+b)/2,b)*CFrame.Angles(0,math.pi/2,0), color, Enum.PartType.Cylinder)
    end
    -- Wide stance, exposed suspension, cut-down cockpit and a forward shovel nose.
    part("Chassis", Vector3.new(4.2,0.55,7.6), CFrame.new(0,1.35,0), black)
    part("LowerBody", Vector3.new(4.1,0.8,6.5), CFrame.new(0,1.9,-0.1), yellow)
    part("Hood", Vector3.new(3.9,0.65,2.6), CFrame.new(0,2.45,-2.4)*CFrame.Angles(math.rad(8),0,0), ivory)
    part("HoodStripe", Vector3.new(0.85,0.025,2.6), CFrame.new(-0.5,2.79,-2.45)*CFrame.Angles(math.rad(8),0,0), yellow)
    part("Nose", Vector3.new(3.7,0.65,0.45), CFrame.new(0,1.95,-3.68), black)
    part("RearDeck", Vector3.new(3.9,0.55,1.7), CFrame.new(0,2.45,2.6), yellow)
    for _, x in ipairs({-2.1,2.1}) do
        part("SideSill",Vector3.new(0.4,0.5,3.4),CFrame.new(x,1.75,0.1),ivory)
        bar("SideRail",Vector3.new(x,2,-1.3),Vector3.new(x,2,1.5),0.2,black)
        for _, z in ipairs({-2.5,2.5}) do
            bar("Wishbone",Vector3.new(x*0.65,1.6,z-0.4),Vector3.new(x*1.36,1.2,z),0.17,silver)
            bar("Spring",Vector3.new(x*0.8,2.25,z),Vector3.new(x*1.3,1.3,z),0.26,red)
        end
    end
    -- Chunky tyres with individual tread blocks, inset hubs and five spokes.
    for _, x in ipairs({-2.8,2.8}) do
        for _, z in ipairs({-2.5,2.5}) do
            local centre = Vector3.new(x,1.45,z)
            part("Tyre",Vector3.new(1.15,2.8,2.8),CFrame.new(centre),black,Enum.PartType.Cylinder)
            local outer = x + (x > 0 and 0.59 or -0.59)
            part("Rim",Vector3.new(0.06,1.72,1.72),CFrame.new(outer,1.45,z),silver,Enum.PartType.Cylinder)
            part("RimInset",Vector3.new(0.085,1.38,1.38),CFrame.new(outer+(x>0 and 0.04 or -0.04),1.45,z),black,Enum.PartType.Cylinder)
            part("Hub",Vector3.new(0.16,0.52,0.52),CFrame.new(outer+(x>0 and 0.09 or -0.09),1.45,z),yellow,Enum.PartType.Cylinder)
            for i=0,4 do
                local a=i*math.pi*2/5
                part("Spoke",Vector3.new(0.11,0.62,0.17),CFrame.new(outer,1.45+math.cos(a)*0.45,z+math.sin(a)*0.45)*CFrame.Angles(a,0,0),ivory)
            end
            for i=0,15 do
                local a=i*math.pi/8
                part("Tread",Vector3.new(1.2,0.16,0.38),CFrame.new(centre+Vector3.new(0,math.cos(a)*1.39,math.sin(a)*1.39))*CFrame.Angles(a,0,0),Color3.fromRGB(39,49,56))
            end
        end
    end
    part("Seat",Vector3.new(1.65,0.4,1.65),CFrame.new(0,2.25,0.25),black)
    part("SeatBack",Vector3.new(1.65,1.5,0.45),CFrame.new(0,2.95,1)*CFrame.Angles(math.rad(-12),0,0),black)
    for _, x in ipairs({-0.43,0.43}) do part("Harness",Vector3.new(0.19,1.25,0.04),CFrame.new(x,3,0.71)*CFrame.Angles(math.rad(-12),0,0),red) end
    for _, x in ipairs({-1.65,1.65}) do
        bar("RollCageFront",Vector3.new(x,2,-1.35),Vector3.new(x,4,-0.55),0.19,yellow)
        bar("RollCageBack",Vector3.new(x,2,1.6),Vector3.new(x,4,0.95),0.19,yellow)
        bar("RollCageRoof",Vector3.new(x,4,-0.55),Vector3.new(x,4,0.95),0.19,yellow)
    end
    bar("RoofBrace",Vector3.new(-1.65,4,0.95),Vector3.new(1.65,4,0.95),0.19,yellow)
    part("Roof",Vector3.new(3.65,0.17,1.9),CFrame.new(0,4.15,0.15),ivory)
    part("RoofStripe",Vector3.new(0.85,0.025,1.9),CFrame.new(-0.5,4.25,0.15),yellow)
    part("Windscreen",Vector3.new(2.9,0.65,0.13),CFrame.new(0,3,-1.12)*CFrame.Angles(math.rad(-24),0,0),Color3.fromRGB(79,149,159))
    bar("Bumper",Vector3.new(-2.1,1.7,-4),Vector3.new(2.1,1.7,-4),0.25,silver)
    for _, x in ipairs({-1.3,1.3}) do
        local lamp=part("Headlight",Vector3.new(0.7,0.7,0.16),CFrame.new(x,2.4,-3.81),Color3.fromRGB(255,246,181))
        lamp.Material=Enum.Material.Neon
        part("WingStrut",Vector3.new(0.18,1.25,0.25),CFrame.new(x,3.1,3.2),black)
        part("WingEnd",Vector3.new(0.17,0.65,1.3),CFrame.new(x*1.8,3.87,3.2),red)
    end
    part("RearWing",Vector3.new(4.8,0.2,1.3),CFrame.new(0,3.65,3.2)*CFrame.Angles(math.rad(-8),0,0),ivory)
    for _, x in ipairs({-1.75,1.75}) do
        bar("Exhaust",Vector3.new(x,2.3,2.7),Vector3.new(x,3.1,3.65),0.36,silver)
        part("BrakeLight",Vector3.new(0.6,0.22,0.08),CFrame.new(x,2.6,3.49),red)
    end
    -- Floating studio plinth keeps the silhouette readable at every viewport size.
    part("Plinth",Vector3.new(0.28,13.5,13.5),CFrame.new(0,-0.15,0)*CFrame.Angles(0,0,math.pi/2),Color3.fromRGB(44,65,74),Enum.PartType.Cylinder,world)
    part("PlinthRim",Vector3.new(0.07,13.65,13.65),CFrame.new(0,-0.32,0)*CFrame.Angles(0,0,math.pi/2),Color3.fromRGB(88,165,166),Enum.PartType.Cylinder,world)
    local angle=0
    local function update(dt, reduced)
        if not reduced then angle += dt * 0.08 end
        camera.CFrame=CFrame.lookAt(Vector3.new(13+math.sin(angle)*1.5,9,-17),Vector3.new(0,1.5,0))
    end
    update(0,true)
    return {frame=viewport, update=update, model=car}
end
return Showroom
