local RunService=game:GetService("RunService")
local RS=game:GetService("ReplicatedStorage")
local Showroom={}
function Showroom.mount(backdrop,player)
    local viewport=Instance.new("ViewportFrame")
    viewport.Name="ApexShowroom";viewport.Size=UDim2.fromScale(1,1)
    viewport.BackgroundColor3=Color3.fromRGB(17,24,31)
    viewport.Ambient=Color3.fromRGB(150,162,182)
    viewport.LightColor=Color3.fromRGB(255,239,218)
    viewport.LightDirection=Vector3.new(-1,-1,-1)
    viewport.Parent=backdrop
    local camera=Instance.new("Camera");camera.FieldOfView=38;camera.Parent=viewport;viewport.CurrentCamera=camera
    local stage=Instance.new("WorldModel");stage.Parent=viewport
    local floor=Instance.new("Part");floor.Name="ShowroomFloor";floor.Size=Vector3.new(80,.1,80)
    floor.Position=Vector3.new(0,-2.65,0);floor.Color=Color3.fromRGB(30,37,45);floor.Anchored=true;floor.Parent=stage
    local running=true;local model;local angle=0
    local connection=RunService.RenderStepped:Connect(function(dt)
        local gui=viewport:FindFirstAncestorOfClass("ScreenGui")
        if not gui or not gui.Enabled then return end
        if not player:GetAttribute("ReducedMotion") then angle+=dt*.06 end
        local a=.65+math.sin(angle)*.2
        local size=viewport.AbsoluteSize
        local distance=size.X<size.Y and 34 or 25
        camera.CFrame=CFrame.lookAt(Vector3.new(math.sin(a)*distance,7,-math.cos(a)*distance),Vector3.new(0,-.1,0))
    end)
    local paintConnection=player:GetAttributeChangedSignal("CarPaint"):Connect(function()
        local shared = RS:FindFirstChild("ApexCoast") or RS:FindFirstChild("RumbleRides")
        if model and shared then require(shared.ApexVisual).Paint(model,player:GetAttribute("CarPaint")) end
    end)
    viewport.Destroying:Once(function() running=false;connection:Disconnect();paintConnection:Disconnect() end)
    task.spawn(function()
        local shared=RS:FindFirstChild("ApexCoast") or RS:WaitForChild("RumbleRides")
        local visual=require(shared:WaitForChild("ApexVisual"))
        local car,err=visual.Create()
        if not running then if car then car:Destroy() end;return end
        if not car then viewport:SetAttribute("LoadError",tostring(err));return end
        model=car;visual.Paint(car,player:GetAttribute("CarPaint") or Color3.fromRGB(44,132,177))
        car.Parent=stage;viewport:SetAttribute("Ready",true)
    end)
    return viewport
end
return Showroom
