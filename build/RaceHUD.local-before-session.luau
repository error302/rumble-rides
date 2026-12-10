-- Race instruments: server standings, measured speed, and the actual circuit.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local player=Players.LocalPlayer
local shared=RS:WaitForChild("RumbleRides")
local P=require(shared:WaitForChild("SessionPresentation"))
local remotes=shared:WaitForChild("Remotes")
local white=Color3.fromRGB(240,243,246)
local muted=Color3.fromRGB(165,178,190)
local accent=Color3.fromRGB(99,228,210)
local function make(class,parent,name,props)
 local o=Instance.new(class); o.Name=name
 for k,v in pairs(props) do o[k]=v end
 o.Parent=parent; return o
end
local gui=make("ScreenGui",player:WaitForChild("PlayerGui"),"RumbleRidesHUD",{ResetOnSpawn=false,DisplayOrder=5})
local root=make("Frame",gui,"Instruments",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1})
local function panel(name,w,h)
 return make("Frame",root,name,{Size=UDim2.fromOffset(w,h),BackgroundColor3=Color3.fromRGB(10,16,23),BackgroundTransparency=.32,BorderSizePixel=0})
end
local function label(parent,name,text,size,pos,extent,color)
 return make("TextLabel",parent,name,{Text=text,TextSize=size,Font=Enum.Font.GothamMedium,TextColor3=color or white,BackgroundTransparency=1,Position=pos,Size=extent,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd})
end
local position=panel("Position",190,64)
local rank=label(position,"Rank","—",38,UDim2.fromOffset(12,2),UDim2.fromOffset(65,58))
label(position,"Title","POSITION",11,UDim2.fromOffset(80,10),UDim2.fromOffset(100,18),muted)
local total=label(position,"Total","WAITING",14,UDim2.fromOffset(80,30),UDim2.new(1,-84,0,24))
local standings=panel("Standings",190,160)
local rows={}
for i=1,6 do
 rows[i]=label(standings,"Racer"..i,"",13,UDim2.fromOffset(10,(i-1)*26),UDim2.new(1,-20,0,26))
end
local timing=panel("Timing",220,76)
local lap=label(timing,"Lap","LAP 1 / 3",12,UDim2.fromOffset(12,6),UDim2.new(1,-24,0,18),accent)
local timer=label(timing,"LapTime","0:00.00",25,UDim2.fromOffset(12,23),UDim2.new(1,-24,0,30))
timer.Font=Enum.Font.RobotoMono
local best=label(timing,"Best","BEST  --:--.--",11,UDim2.fromOffset(12,54),UDim2.new(1,-24,0,18),muted)
local map=panel("CircuitMap",174,150)
label(map,"Title","GLACIER GAUNTLET",10,UDim2.fromOffset(10,4),UDim2.fromOffset(154,20),muted)
local mapCanvas=make("Frame",map,"Route",{Position=UDim2.fromOffset(12,30),Size=UDim2.new(1,-24,1,-42),BackgroundTransparency=1,ClipsDescendants=true})
local mapStatus=label(mapCanvas,"Status","Loading circuit…",11,UDim2.new(),UDim2.fromScale(1,1),muted)
local marker=make("TextLabel",mapCanvas,"You",{Text="▲",TextSize=17,TextColor3=accent,BackgroundTransparency=1,Size=UDim2.fromOffset(20,20),AnchorPoint=Vector2.new(.5,.5),ZIndex=4,Visible=false})
local project=nil
task.spawn(function()
 local world=workspace:WaitForChild("RumbleRidesWorld")
 local track=world:WaitForChild("Track")
 local function rebuild()
  local roads={}
  for _,v in ipairs(track:GetDescendants()) do
   if v:IsA("BasePart") and v.Name:match("^Road_%d+$") then table.insert(roads,v) end
  end
  table.sort(roads,function(a,b) return tonumber(a.Name:match("%d+"))<tonumber(b.Name:match("%d+")) end)
  if #roads<3 then return end
  for _,v in ipairs(mapCanvas:GetChildren()) do if v.Name=="Segment" then v:Destroy() end end
  local minX,minZ,maxX,maxZ=math.huge,math.huge,-math.huge,-math.huge
  for _,v in ipairs(roads) do local p=v.Position; minX=math.min(minX,p.X); minZ=math.min(minZ,p.Z); maxX=math.max(maxX,p.X); maxZ=math.max(maxZ,p.Z) end
  local span=math.max(maxX-minX,maxZ-minZ,1)
  project=function(p) return Vector2.new(.5+(p.X-(minX+maxX)/2)/span*.86,.5+(p.Z-(minZ+maxZ)/2)/span*.86) end
  local size=mapCanvas.AbsoluteSize
  for i,v in ipairs(roads) do
   local a=project(v.Position)*size; local b=project(roads[i%#roads+1].Position)*size; local d=b-a
   make("Frame",mapCanvas,"Segment",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset((a.X+b.X)/2,(a.Y+b.Y)/2),Size=UDim2.fromOffset(d.Magnitude+1,2),Rotation=math.deg(math.atan2(d.Y,d.X)),BackgroundColor3=white,BorderSizePixel=0})
  end
  mapStatus.Visible=false
 end
 rebuild(); mapCanvas:GetPropertyChangedSignal("AbsoluteSize"):Connect(rebuild)
 track.DescendantAdded:Connect(function(v) if v:IsA("BasePart") and v.Name:match("^Road_%d+$") then task.defer(rebuild) end end)
end)
local speedPanel=panel("Speedometer",240,104)
speedPanel.AnchorPoint=Vector2.new(.5,1)
local speed=label(speedPanel,"Speed","000",48,UDim2.fromOffset(14,14),UDim2.fromOffset(135,58))
speed.Font=Enum.Font.RobotoMono
label(speedPanel,"Unit","km/h",12,UDim2.fromOffset(20,75),UDim2.fromOffset(70,20),muted)
local direction=label(speedPanel,"Direction","N",34,UDim2.fromOffset(164,23),UDim2.fromOffset(65,42),accent)
local bar=make("Frame",speedPanel,"SpeedBar",{Position=UDim2.fromOffset(14,9),Size=UDim2.fromOffset(0,3),BackgroundColor3=accent,BorderSizePixel=0})
local item=label(root,"Item","ITEM  —",13,UDim2.new(),UDim2.fromOffset(190,24),accent)
local hints=label(root,"Controls","WASD Drive   SPACE Drift   E Item",12,UDim2.new(),UDim2.fromOffset(350,24),muted)
local cameraButton=make("TextButton",root,"CameraButton",{Text="C  /  CHASE",Font=Enum.Font.GothamBold,TextSize=12,TextColor3=white,BackgroundColor3=Color3.fromRGB(16,25,34),BackgroundTransparency=.15,BorderSizePixel=0,Size=UDim2.fromOffset(148,44)})
local modes={"CHASE","WIDE","LOW"}
local function cycleCamera()
 local index=table.find(modes,player:GetAttribute("RaceCameraMode")) or 1
 player:SetAttribute("RaceCameraMode",modes[index%#modes+1])
end
cameraButton.Activated:Connect(cycleCamera)
UIS.InputBegan:Connect(function(input,processed)
 if not processed and gui.Enabled and (input.KeyCode==Enum.KeyCode.C or input.KeyCode==Enum.KeyCode.ButtonY) then cycleCamera() end
end)
local banner=label(root,"RaceMessage","",36,UDim2.new(.15,0,.32,0),UDim2.new(.7,0,0,64))
banner.TextXAlignment=Enum.TextXAlignment.Center; banner.TextWrapped=true; banner.Visible=false
local running=false; local lapStart=0; local lastLap=1; local bestTime=nil; local frozen=0; local bannerVersion=0
local function show(text,duration)
 bannerVersion+=1; local version=bannerVersion
 banner.Text=text; banner.Visible=true
 if duration then task.delay(duration,function() if version==bannerVersion then banner.Visible=false end end) end
end
local function layout()
 local s=root.AbsoluteSize; local portrait=s.X<600; local compact=s.Y<500
 position.Position=UDim2.fromOffset(12,12)
 position.Size=UDim2.fromOffset(portrait and 155 or 190,64)
 standings.Position=UDim2.fromOffset(12,84)
 standings.Visible=not portrait and not compact
 timing.Position=portrait and UDim2.new(1,-172,0,12) or UDim2.new(.5,-110,0,12)
 timing.Size=UDim2.fromOffset(portrait and 160 or 220,76)
 map.Position=portrait and UDim2.new(1,-140,0,102) or UDim2.new(1,-186,0,12)
 map.Size=UDim2.fromOffset(portrait and 128 or 174,portrait and 116 or 150)
 speedPanel.Size=UDim2.fromOffset(portrait and 200 or 240,104)
 direction.Position=UDim2.fromOffset(portrait and 144 or 164,23)
 speedPanel.Position=UDim2.new(.5,0,1,UIS.TouchEnabled and -148 or -40)
 item.Position=UDim2.new(0,12,1,UIS.TouchEnabled and -196 or -64)
 cameraButton.Position=UDim2.new(1,-160,1,UIS.TouchEnabled and -196 or -64)
 hints.Position=UDim2.new(0,12,1,-28); hints.Visible=not UIS.TouchEnabled and not portrait
 if compact then
  position.Size=UDim2.fromOffset(126,54); position.Position=UDim2.fromOffset(8,8)
  rank.TextSize=30; rank.Size=UDim2.fromOffset(48,48)
  position.Title.Position=UDim2.fromOffset(58,6); position.Title.TextSize=9
  total.Position=UDim2.fromOffset(58,25); total.Size=UDim2.fromOffset(58,22)
  timing.Size=UDim2.fromOffset(166,70); timing.Position=UDim2.new(.5,-83,0,8)
  map.Size=UDim2.fromOffset(126,94); map.Position=UDim2.new(1,-134,0,8)
  map.Title.TextSize=8; map.Title.Size=UDim2.new(1,-16,0,18)
  speedPanel.Size=UDim2.fromOffset(160,70); speedPanel.Position=UDim2.new(.5,0,1,-8)
  speed.TextSize=34; speed.Position=UDim2.fromOffset(10,7); speed.Size=UDim2.fromOffset(100,44)
  direction.Position=UDim2.fromOffset(116,10); direction.Size=UDim2.fromOffset(40,40); direction.TextSize=26
  speedPanel.Unit.Position=UDim2.fromOffset(14,48)
  cameraButton.Size=UDim2.fromOffset(126,44); cameraButton.Position=UDim2.new(.5,-63,1,-126)
  item.Position=UDim2.fromOffset(12,70); item.Size=UDim2.fromOffset(130,24)
 else
  rank.TextSize=38; rank.Size=UDim2.fromOffset(65,58)
  position.Title.Position=UDim2.fromOffset(80,10); position.Title.TextSize=11
  total.Position=UDim2.fromOffset(80,30); total.Size=UDim2.new(1,-84,0,24)
  map.Title.TextSize=portrait and 8 or 10; map.Title.Size=UDim2.new(1,-20,0,20)
  speed.TextSize=48; speed.Position=UDim2.fromOffset(14,14); speed.Size=UDim2.fromOffset(135,58)
  direction.Size=UDim2.fromOffset(65,42); direction.TextSize=34
  speedPanel.Unit.Position=UDim2.fromOffset(20,75)
  cameraButton.Size=UDim2.fromOffset(148,44)
  if portrait and UIS.TouchEnabled then cameraButton.Position=UDim2.new(.5,-74,1,-304) end
 end
end
root:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout); layout()
local function visibility() gui.Enabled=player:GetAttribute("FrontendOpen")==false end
player:GetAttributeChangedSignal("FrontendOpen"):Connect(visibility); visibility()
remotes:WaitForChild("RaceStateChanged").OnClientEvent:Connect(function(state)
 if state=="Finished" or state=="Waiting" then
  if running then frozen=os.clock()-lapStart end
  running=false
  if state=="Waiting" then show("WAITING FOR RACERS") end
 elseif state=="Countdown" then
  running=false; frozen=0; lastLap=1; bestTime=nil
 end
end)
remotes.CountdownTick.OnClientEvent:Connect(function(text)
 if text=="RUMBLE!" then running=true; lapStart=os.clock(); lastLap=1; bestTime=nil; frozen=0; show("GO",1.3)
 else running=false; frozen=0; show(tostring(text)) end
end)
remotes.ProgressUpdated.OnClientEvent:Connect(function(data)
 rank.Text=tostring(data.Rank or "—"); total.Text="/ "..tostring(data.TotalRacers or "—")
 if data.Lap then
  local nextLap=math.min(data.Lap,data.TotalLaps or 3)
  if running and nextLap>lastLap then local elapsed=os.clock()-lapStart; bestTime=math.min(bestTime or math.huge,elapsed); lapStart=os.clock() end
  lastLap=nextLap; lap.Text="LAP "..nextLap.." / "..tostring(data.TotalLaps or 3)
 end
 standings.Size=UDim2.fromOffset(190,math.max(1,math.min(6,#(data.Standings or {})))*26)
 for i,row in ipairs(rows) do
  local entry=data.Standings and data.Standings[i]
  row.Text=entry and string.format("%02d   %s%s",entry.Rank,entry.Name,entry.Finished and "  ✓" or "") or ""
  row.TextColor3=entry and entry.IsLocal and accent or white
 end
end)
remotes.PowerUpAwarded.OnClientEvent:Connect(function(id) item.Text="ITEM  "..(id and tostring(id):gsub("_"," ") or "—") end)
remotes.RaceFinished.OnClientEvent:Connect(function(result)
 if result.UserId==player.UserId then
  frozen=running and os.clock()-lapStart or frozen; running=false
  bestTime=math.min(bestTime or math.huge,frozen); show("FINISHED  /  P"..tostring(result.Rank),6)
 elseif result.Rank==1 then show(tostring(result.Winner).." WINS",4) end
end)
-- Optional bridge notices must not block the core race HUD on older servers.
local moment=remotes:FindFirstChild("RumbleMomentChanged")
if moment then moment.OnClientEvent:Connect(function(data)
 if data.Phase=="warning" then show("SHORTCUT OPENING",3) elseif data.Phase=="active" then show("SHORTCUT OPEN",3) end
end) end
Run.RenderStepped:Connect(function()
 if not gui.Enabled then return end
 timer.Text=P.formatTime(running and os.clock()-lapStart or frozen)
 best.Text="BEST  "..P.formatTime(bestTime)
 local humanoid=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 local seat=humanoid and humanoid.SeatPart
 local v=seat and seat.AssemblyLinearVelocity or Vector3.zero
 local horizontal=Vector3.new(v.X,0,v.Z)
 speed.Text=string.format("%03d",P.speedKmh(horizontal.Magnitude))
 direction.Text=not seat and "N" or horizontal.Magnitude<1 and "N" or v:Dot(seat.CFrame.LookVector)<-1 and "R" or "D"
 bar.Size=UDim2.new(math.clamp(horizontal.Magnitude/120,0,1),-28*math.clamp(horizontal.Magnitude/120,0,1),0,3)
 marker.Visible=seat~=nil and project~=nil
 if seat and project then local p=project(seat.Position); marker.Position=UDim2.fromScale(p.X,p.Y); marker.Rotation=math.deg(math.atan2(seat.CFrame.LookVector.X,-seat.CFrame.LookVector.Z)) end
 cameraButton.Text=(UIS.TouchEnabled and "" or UIS.GamepadEnabled and "Y  /  " or "C  /  ")..(player:GetAttribute("RaceCameraMode") or "CHASE")
 if UIS.GamepadEnabled then hints.Text="RT / LT Drive   LS Steer   A Drift   X Item" end
end)
