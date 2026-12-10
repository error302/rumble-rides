local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):FindFirstChild("RumbleRides") or game:GetService("ReplicatedStorage"):WaitForChild("ApexCoast")
local Visual = require(Shared:WaitForChild("ApexVisual"))
local world = workspace:FindFirstChild("RumbleRidesWorld") or workspace:WaitForChild("ApexCoastWorld")
local vehicles = world:WaitForChild("Vehicles")
local attached = {}
local function attach(car)
    if not car:IsA("Model") or attached[car] then return end
    attached[car] = true
    local chassis = car:WaitForChild("Chassis",10)
    if not chassis or not car.Parent then attached[car]=nil; return end
    local model,err = Visual.Create()
    if not model then warn("Apex visual unavailable; retained prototype: "..tostring(err)); attached[car]=nil; return end
    if not car.Parent then model:Destroy();attached[car]=nil;return end
    local owner = Players:GetPlayerByUserId(car:GetAttribute("DriverUserId") or 0)
    local function paint() Visual.Paint(model, owner and owner:GetAttribute("CarPaint") or Color3.fromRGB(44,132,177)) end
    paint()
    for _,part in ipairs(car:GetDescendants()) do
        if part:IsA("BasePart") then part.LocalTransparencyModifier=1 end
        if part:IsA("ParticleEmitter") then part.Enabled=false end
    end
    local wheelWelds = {}
    for _,part in ipairs(model:GetChildren()) do
        part.CFrame=chassis.CFrame * part.CFrame;part.Anchored=false
        local weld=Instance.new("Weld");weld.Part0=chassis;weld.Part1=part;weld.Parent=part
        local wheel=part:GetAttribute("WheelAssembly")
        if wheel and wheel~="" and not string.find(part.Name,"Vermilion") then
            local left=string.find(wheel,"Left")~=nil
            local front=string.find(wheel,"Front")~=nil
            table.insert(wheelWelds,{weld=weld,pivot=Vector3.new(left and -2.94 or 2.94,-1.405,front and -4.2 or 4.29)})
        end
    end
    model.Name="ApexVisual";model.Parent=car
    local paintConnection=owner and owner:GetAttributeChangedSignal("CarPaint"):Connect(paint)
    local seat=car:FindFirstChild("DriverSeat")
    local hidden={}
    local function hideDriver()
        for part,value in pairs(hidden) do if part.Parent then part.Transparency=value end end
        table.clear(hidden)
        local humanoid=seat and seat.Occupant
        if humanoid then for _,part in ipairs(humanoid.Parent:GetDescendants()) do
            if part:IsA("BasePart") then hidden[part]=part.Transparency;part.Transparency=1 end
        end end
    end
    local seatConnection=seat and seat:GetPropertyChangedSignal("Occupant"):Connect(hideDriver)
    hideDriver()
    local rotation=0
    local animation=RunService.RenderStepped:Connect(function(dt)
        if not chassis.Parent then return end
        rotation=(rotation-chassis.AssemblyLinearVelocity:Dot(chassis.CFrame.LookVector)*math.min(dt,.1)/1.092)%(math.pi*2)
        for _,wheel in ipairs(wheelWelds) do
            wheel.weld.C0=CFrame.new(wheel.pivot)*CFrame.Angles(rotation,0,0)*CFrame.new(-wheel.pivot)
        end
    end)
    car.Destroying:Once(function()
        animation:Disconnect()
        if paintConnection then paintConnection:Disconnect() end
        if seatConnection then seatConnection:Disconnect() end
        for part,value in pairs(hidden) do if part.Parent then part.Transparency=value end end
        attached[car]=nil
    end)
end
vehicles.ChildAdded:Connect(function(car) task.spawn(attach,car) end)
for _,car in ipairs(vehicles:GetChildren()) do task.spawn(attach,car) end
