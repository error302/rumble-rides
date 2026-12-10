--!strict
-- Rumble Rides: live racing instruments. Server events own race results and timing.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local shared = RS:FindFirstChild("RumbleRides") or RS:WaitForChild("ApexCoast")
local display = require(shared:WaitForChild("RaceDisplayMath"))
local remotes = shared:WaitForChild("Remotes")
local white, muted = Color3.fromRGB(242,246,248), Color3.fromRGB(157,176,187)
local accent, dark = Color3.fromRGB(106,231,224), Color3.fromRGB(10,17,23)
local function make(class, parent, props)
    local obj = Instance.new(class)
    for key,value in pairs(props) do obj[key] = value end
    obj.Parent = parent
    return obj
end
local gui = make("ScreenGui", player:WaitForChild("PlayerGui"), {
    Name="RumbleRidesHUD", ResetOnSpawn=false, ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets,
    ZIndexBehavior=Enum.ZIndexBehavior.Sibling, DisplayOrder=10,
})
local root = make("Frame", gui, {Name="Root", Size=UDim2.fromScale(1,1), BackgroundTransparency=1})
local function panel(name, size, anchor, position)
    local p = make("Frame", root, {Name=name, Size=size, AnchorPoint=anchor, Position=position,
        BackgroundColor3=dark, BackgroundTransparency=.3, BorderSizePixel=0})
    make("UICorner",p,{CornerRadius=UDim.new(0,6)})
    make("UIStroke",p,{Color=muted,Transparency=.8,Thickness=1})
    return p
end
local function label(parent,name,text,position,size,fontSize,color)
    return make("TextLabel",parent,{Name=name,Text=text,Position=position,Size=size,
        BackgroundTransparency=1,Font=Enum.Font.GothamMedium,TextSize=fontSize,
        TextColor3=color or white,TextXAlignment=Enum.TextXAlignment.Left,
        TextTruncate=Enum.TextTruncate.AtEnd})
end
local timing=panel("Timing",UDim2.fromOffset(310,82),Vector2.zero,UDim2.fromOffset(16,12))
local rank=label(timing,"Position","P -- / --",UDim2.fromOffset(12,7),UDim2.fromOffset(130,25),22)
local lap=label(timing,"Lap","LAP -- / --",UDim2.fromOffset(166,7),UDim2.fromOffset(132,25),15,accent)
local timer=label(timing,"RaceTime","00:00.000",UDim2.fromOffset(12,39),UDim2.fromOffset(148,30),23)
timer.Font=Enum.Font.Code
local best=label(timing,"BestLap","BEST  --:--.---",UDim2.fromOffset(166,42),UDim2.fromOffset(135,25),12,muted)
local standings=panel("Standings",UDim2.fromOffset(230,194),Vector2.zero,UDim2.fromOffset(16,106))
label(standings,"Title","RACE ORDER",UDim2.fromOffset(12,6),UDim2.fromOffset(205,22),11,muted)
local rows={}
for i=1,6 do
    rows[i]=label(standings,"Driver"..i,"",UDim2.fromOffset(12,28+(i-1)*26),UDim2.fromOffset(205,24),14)
end
local map=panel("CircuitMap",UDim2.fromOffset(240,166),Vector2.new(1,0),UDim2.new(1,-16,0,12))
local mapTitle=label(map,"Circuit","CIRCUIT",UDim2.fromOffset(12,6),UDim2.fromOffset(216,20),11,muted)
local routeCanvas=make("Frame",map,{Name="Route",Position=UDim2.fromOffset(10,30),Size=UDim2.fromOffset(220,126),BackgroundTransparency=1,ClipsDescendants=true})
local blip=label(routeCanvas,"Car","▲",UDim2.fromOffset(0,0),UDim2.fromOffset(18,18),18,accent)
blip.AnchorPoint=Vector2.new(.5,.5);blip.TextXAlignment=Enum.TextXAlignment.Center;blip.ZIndex=4;blip.Visible=false
local mapBounds=nil
local function buildMap()
    local route=shared:FindFirstChild("CircuitRoute")
    if not route then return end
    local points=route:GetChildren()
    table.sort(points,function(a,b) return (tonumber(a.Name) or 0)<(tonumber(b.Name) or 0) end)
    if #points<3 then return end
    for _,child in ipairs(routeCanvas:GetChildren()) do if child.Name=="Segment" then child:Destroy() end end
    local minX,minZ,maxX,maxZ=math.huge,math.huge,-math.huge,-math.huge
    for _,point in ipairs(points) do
        local v=point.Value
        minX,minZ,maxX,maxZ=math.min(minX,v.X),math.min(minZ,v.Z),math.max(maxX,v.X),math.max(maxZ,v.Z)
    end
    mapBounds={minX,minZ,maxX,maxZ}
    mapTitle.Text=route:GetAttribute("DisplayName") or "CIRCUIT"
    for i,point in ipairs(points) do
        local v,w=point.Value,points[i%#points+1].Value
        local x,y=display.project(v.X,v.Z,minX,minZ,maxX,maxZ,220,126,12)
        local u,z=display.project(w.X,w.Z,minX,minZ,maxX,maxZ,220,126,12)
        local dx,dy=u-x,z-y
        make("Frame",routeCanvas,{Name="Segment",AnchorPoint=Vector2.new(.5,.5),
            Position=UDim2.fromOffset((x+u)/2,(y+z)/2),Size=UDim2.fromOffset(math.sqrt(dx*dx+dy*dy)+1,3),
            Rotation=math.deg(math.atan2(dy,dx)),BackgroundColor3=i==1 and accent or white,BorderSizePixel=0})
    end
end
local mapUpdatePending=false
local function requestMap()
    if mapUpdatePending then return end
    mapUpdatePending=true
    task.delay(.15,function() mapUpdatePending=false;buildMap() end)
end
shared.DescendantAdded:Connect(function(child)
    if child.Name=="CircuitRoute" or (child.Parent and child.Parent.Name=="CircuitRoute") then requestMap() end
end)
buildMap()
local gauge=panel("SpeedCluster",UDim2.fromOffset(270,200),Vector2.new(.5,1),UDim2.new(.5,0,1,-12))
gauge.BackgroundTransparency=.55
local ticks={}
for i=0,48 do
    local angle=math.rad(140+i/48*260)
    local x,y=135+math.cos(angle)*105,112+math.sin(angle)*89
    ticks[i+1]=make("Frame",gauge,{Name="SpeedTick",AnchorPoint=Vector2.new(.5,.5),
        Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(i%8==0 and 3 or 2,i%8==0 and 15 or 8),
        Rotation=math.deg(angle)+90,BorderSizePixel=0,BackgroundColor3=muted,BackgroundTransparency=.6})
    if i%8==0 then
        local n=label(gauge,"Scale",tostring(i*5),UDim2.fromOffset(135+math.cos(angle)*83,112+math.sin(angle)*67),UDim2.fromOffset(30,16),10,muted)
        n.AnchorPoint=Vector2.new(.5,.5);n.TextXAlignment=Enum.TextXAlignment.Center
    end
end
local speed=label(gauge,"Speed","0",UDim2.fromOffset(45,66),UDim2.fromOffset(180,64),54)
speed.TextXAlignment=Enum.TextXAlignment.Center
local unit=label(gauge,"Unit","KM/H",UDim2.fromOffset(90,127),UDim2.fromOffset(90,20),12,muted)
unit.TextXAlignment=Enum.TextXAlignment.Center
local drive=label(gauge,"Drive","N",UDim2.fromOffset(115,151),UDim2.fromOffset(40,30),23,accent)
drive.TextXAlignment=Enum.TextXAlignment.Center
local cameraHint=label(root,"CameraHint","C  CAMERA",UDim2.new(1,-190,1,-34),UDim2.fromOffset(172,22),12,muted)
local banner=label(root,"Banner","",UDim2.fromScale(.5,.3),UDim2.fromScale(.65,.14),44)
banner.AnchorPoint=Vector2.new(.5,.5);banner.TextXAlignment=Enum.TextXAlignment.Center;banner.TextScaled=true;banner.Visible=false
make("UITextSizeConstraint",banner,{MaxTextSize=58,MinTextSize=16})
local dock=make("Frame",root,{Name="MobileTouchDock",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=UIS.TouchEnabled})
local function button(name,text,pos)
    local b=make("TextButton",dock,{Name=name,Text=text,Position=pos,AnchorPoint=Vector2.new(.5,.5),
        Size=UDim2.fromOffset(58,58),Font=Enum.Font.GothamBold,TextSize=13,TextColor3=white,
        BackgroundColor3=dark,BackgroundTransparency=.25,BorderSizePixel=0,Selectable=false})
    make("UICorner",b,{CornerRadius=UDim.new(.5,0)})
    make("UIStroke",b,{Color=muted,Transparency=.35})
    return b
end
button("TouchLeft","◀",UDim2.new(0,46,1,-50))
button("TouchRight","▶",UDim2.new(0,116,1,-50))
button("TouchDrift","DRIFT",UDim2.new(0,81,1,-119))
button("TouchBrake","BRAKE",UDim2.new(1,-116,1,-50))
button("TouchGas","GO",UDim2.new(1,-46,1,-50))
local item=button("TouchItem","ITEM",UDim2.new(1,-151,1,-119));item.Visible=false
button("TouchCamera","CAM",UDim2.new(1,-81,1,-119))
local scales={}
for _,p in ipairs({timing,standings,map,gauge}) do scales[p]=make("UIScale",p,{Scale=1}) end
local function layout()
    local v=root.AbsoluteSize
    if v.X<=0 then return end
    local compact=v.X<900 or v.Y<550
    local s=math.clamp(math.min(v.X/900,v.Y/650),.7,1.15)
    for _,scale in pairs(scales) do scale.Scale=s end
    standings.Visible=not compact
    map.Visible=v.X>=600
    gauge.Position=UDim2.new(.5,0,1,-8)
    if UIS.TouchEnabled and v.X<600 then scales[gauge].Scale=.65 end
    cameraHint.Visible=not UIS.TouchEnabled and v.X>=700
end
root:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout);layout()
UIS.LastInputTypeChanged:Connect(function(input)
    cameraHint.Text=input.Name:find("Gamepad") and "Y  CAMERA" or "C  CAMERA"
end)
local running=false
local elapsed,received=0,os.clock()
local ownFinished=false
local bannerVersion=0
local function announce(text,duration)
    bannerVersion+=1;local version=bannerVersion
    banner.Text=text;banner.Visible=true
    if duration then task.delay(duration,function() if version==bannerVersion then banner.Visible=false end end) end
end
remotes.RaceStateChanged.OnClientEvent:Connect(function(state)
    if state=="Countdown" then
        running=false;ownFinished=false;elapsed=0;timer.Text="00:00.000";best.Text="BEST  --:--.---"
        rank.Text="P -- / --";lap.Text="LAP -- / --"
        for _,row in ipairs(rows) do row.Text="" end
    elseif state=="Racing" then
        running=true;received=os.clock()
    else
        if running then elapsed+=os.clock()-received end
        running=false
        if state=="Finished" and not ownFinished then announce("SESSION COMPLETE",4) end
    end
end)
remotes.CountdownTick.OnClientEvent:Connect(function(message)
    if player:GetAttribute("RaceReady")~=true then return end
    announce(tostring(message),(message=="GO!" or message=="RUMBLE!") and 1.2 or nil)
end)
remotes.ProgressUpdated.OnClientEvent:Connect(function(data)
    if typeof(data)~="table" then return end
    if data.Rank then rank.Text=string.format("P %02d / %02d",data.Rank,data.TotalRacers or 1) end
    if data.Lap then lap.Text=string.format("LAP %d / %d",data.Lap,data.TotalLaps or 3) end
    if data.BestLap then best.Text="BEST  "..display.time(data.BestLap) end
    if data.Elapsed and not ownFinished then
        elapsed=data.Elapsed;received=os.clock();running=shared:GetAttribute("RaceState")=="Racing"
    end
    if data.Standings then
        local first=math.max(1,(data.Rank or 1)-3)
        first=math.min(first,math.max(1,#data.Standings-5))
        for i,row in ipairs(rows) do
            local entry=data.Standings[first+i-1]
            row.Text=entry and string.format("%02d   %s%s",entry.Rank,entry.Name,entry.Finished and "  ✓" or "") or ""
            row.TextColor3=entry and entry.UserId==player.UserId and accent or white
        end
    end
end)
remotes.RaceFinished.OnClientEvent:Connect(function(result)
    if typeof(result)~="table" or result.UserId~=player.UserId then return end
    ownFinished=true;running=false;elapsed=result.Time;timer.Text=display.time(elapsed)
    if result.BestLap then best.Text="BEST  "..display.time(result.BestLap) end
    announce(string.format("P%d  •  FINISH",result.Rank),5)
end)
local function visibility() gui.Enabled=player:GetAttribute("FrontendOpen")==false end
player:GetAttributeChangedSignal("FrontendOpen"):Connect(visibility);visibility()
local returnButton=make("TextButton",root,{
    Name="ReturnGarage",Text="LEAVE RACE",AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,12),
    Size=UDim2.fromOffset(124,40),BackgroundColor3=dark,BackgroundTransparency=.2,
    TextColor3=white,Font=Enum.Font.GothamMedium,TextSize=12,BorderSizePixel=0,Selectable=true,
})
make("UICorner",returnButton,{CornerRadius=UDim.new(0,6)})
local returnPending=false
local returnVersion=0
local function returnToGarage()
    if not gui.Enabled or returnPending then return end
    returnPending=true;returnVersion+=1
    local version=returnVersion
    returnButton.Text="RETURNING..."
    remotes.ReturnToGarage:FireServer()
    task.delay(8,function()
        if returnPending and version==returnVersion then returnPending=false;returnButton.Text="RETRY RETURN" end
    end)
end
returnButton.Activated:Connect(returnToGarage)
local CAS=game:GetService("ContextActionService")
CAS:BindAction("ReturnGarage",function(_,state)
    if not gui.Enabled or UIS:GetFocusedTextBox() then return Enum.ContextActionResult.Pass end
    if state==Enum.UserInputState.Begin then returnToGarage() end
    return Enum.ContextActionResult.Sink
end,false,Enum.KeyCode.M,Enum.KeyCode.ButtonB)
remotes.ReturnToGarageStatus.OnClientEvent:Connect(function(success,message)
    returnPending=false;returnVersion+=1;returnButton.Text="LEAVE RACE"
    if not success then announce(typeof(message)=="string" and message or "RETURN FAILED",3) end
end)
remotes.RaceStateChanged.OnClientEvent:Connect(function(state)
    if not returnPending then returnButton.Text=state=="Finished" and "GARAGE  •  B / M" or "LEAVE RACE" end
end)
local accumulator=0
RunService.RenderStepped:Connect(function(dt)
    if not gui.Enabled then return end
    accumulator+=dt
    if accumulator<1/30 then return end
    accumulator=0
    timer.Text=display.time(elapsed+(running and os.clock()-received or 0))
    local humanoid=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    local seat=humanoid and humanoid.SeatPart
    local car=seat and seat:FindFirstAncestorOfClass("Model")
    local chassis=car and car:FindFirstChild("Chassis")
    local kmh=0
    if chassis and chassis:IsA("BasePart") then
        kmh=display.kmh(chassis.AssemblyLinearVelocity.Magnitude)
        local signed=chassis.AssemblyLinearVelocity:Dot(chassis.CFrame.LookVector)
        drive.Text=kmh<1 and "N" or (signed<0 and "R" or "D")
        if mapBounds then
            local v=chassis.Position
            local x,y=display.project(v.X,v.Z,mapBounds[1],mapBounds[2],mapBounds[3],mapBounds[4],220,126,12)
            blip.Position=UDim2.fromOffset(x,y);blip.Visible=true
            local look=chassis.CFrame.LookVector
            blip.Rotation=math.deg(math.atan2(look.X,-look.Z))
        end
    else drive.Text="N";blip.Visible=false end
    speed.Text=tostring(math.floor(kmh+.5))
    for i,tick in ipairs(ticks) do
        tick.BackgroundTransparency=(i-1)*5<=kmh and 0 or .65
        tick.BackgroundColor3=(i-1)*5<=kmh and accent or muted
    end
end)
