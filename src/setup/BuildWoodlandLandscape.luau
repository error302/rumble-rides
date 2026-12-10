-- Authored Woodland GP landscape pass. Edit only; backups retain world, terrain and lighting.
assert(not game:GetService("RunService"):IsRunning(), "Edit mode only")
local w=workspace.RumbleRidesWorld
assert(not w:FindFirstChild("WoodlandLandscape"), "Landscape already exists; inspect before rebuilding")
local terrain=workspace.Terrain
local backup=Instance.new("Folder");backup.Name="WoodlandBeforeLandscape_"..os.time();backup.Parent=game.ServerStorage
w:Clone().Parent=backup
local minimum=Vector3int16.new(800,-8,-210)
local maximum=Vector3int16.new(1220,48,210)
local region=terrain:CopyRegion(Region3int16.new(minimum,maximum));region.Name="TerrainSnapshot";region.Parent=backup
backup:SetAttribute("TerrainCellMin",Vector3.new(minimum.X,minimum.Y,minimum.Z))
local lighting=game:GetService("Lighting")
for _,key in {"ClockTime","Brightness","ExposureCompensation","Ambient","OutdoorAmbient","GlobalShadows"} do backup:SetAttribute(key,lighting[key])end
for _,effect in lighting:GetChildren() do effect:Clone().Parent=backup end
local root=Instance.new("Folder");root.Name="WoodlandLandscape";root.Parent=w
root:SetAttribute("Backup",backup.Name);root:SetAttribute("Status","Building")
local roads=w.Track:GetChildren();table.sort(roads,function(a,b)return a:GetAttribute("RouteIndex")<b:GetAttribute("RouteIndex")end)
local samples={};for i=1,#roads,2 do table.insert(samples,roads[i].Position)end
local function nearest(x,z)
 local best=math.huge;local y=30
 for _,p in samples do local d=(p.X-x)^2+(p.Z-z)^2;if d<best then best=d;y=p.Y end end
 return math.sqrt(best),y
end
local function height(x,z)
 local d,ry=nearest(x,z)
 local noise=math.noise(x/230,z/230,12)*30+math.noise(x/85,z/85,31)*7
 local broad=42+noise+58*math.exp(-((x-4530)/310)^2-((z-500)/320)^2)+35*math.exp(-((x-3450)/280)^2-((z+570)/260)^2)
 local t=math.clamp((d-48)/135,0,1);t=t*t*(3-2*t)
 local h=(ry-2.6)*(1-t)+broad*t
 if x>3510 and x<4480 and z> -457 and z< -329 then h=math.min(h,28)end
 return h,d
end
local function folder(name)local f=Instance.new("Folder");f.Name=name;f.Parent=root;return f end
local function part(name,size,cf,color,material,parent)
 local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=material or Enum.Material.SmoothPlastic
 p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=parent;return p
end
local function label(p,text,face,color)
 local gui=Instance.new("SurfaceGui");gui.Face=face or Enum.NormalId.Front;gui.CanvasSize=Vector2.new(900,160);gui.LightInfluence=.2;gui.Parent=p
 local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(1,1);t.BackgroundTransparency=1;t.Font=Enum.Font.GothamBold;t.Text=text;t.TextScaled=true;t.TextColor3=color or Color3.fromRGB(235,236,226);t.Parent=gui
end
-- Terrain tiles preserve smooth voxel occupancy; no stacks of block-shaped hills.
for tx=3200,4879,128 do
 for tz=-840,839,128 do
  local x2=math.min(tx+128,4880);local z2=math.min(tz+128,840)
  local nx=(x2-tx)/4;local nz=(z2-tz)/4;local ny=56
  local materials,occupancy={},{}
  for ix=1,nx do
   materials[ix]={};occupancy[ix]={}
   local heights,distances={},{}
   for iz=1,nz do heights[iz],distances[iz]=height(tx+(ix-.5)*4,tz+(iz-.5)*4)end
   for iy=1,ny do
    materials[ix][iy]={};occupancy[ix][iy]={};local base=-32+(iy-1)*4
    for iz=1,nz do
     local h=heights[iz];local fill=math.clamp((h-base)/4,0,1)
     local mat=Enum.Material.Ground
     local wx=tx+(ix-.5)*4;local wz=tz+(iz-.5)*4
     local paved=distances[iz]<49 or (wx>3500 and wx<4510 and wz>-480 and wz< -329)
     if base>h-8 and not paved then mat=(h>76 and distances[iz]>95) and Enum.Material.Rock or Enum.Material.Grass end
     materials[ix][iy][iz]=fill>0 and mat or Enum.Material.Air;occupancy[ix][iy][iz]=fill
    end
   end
  end
  terrain:WriteVoxels(Region3.new(Vector3.new(tx,-32,tz),Vector3.new(x2,192,z2)),4,materials,occupancy)
 end
 root:SetAttribute("TerrainProgress",math.floor((tx-3200)/1680*100));task.wait()
end
terrain:SetMaterialColor(Enum.Material.Grass,Color3.fromRGB(76,99,62))
terrain:SetMaterialColor(Enum.Material.Ground,Color3.fromRGB(99,84,65))
terrain:SetMaterialColor(Enum.Material.Rock,Color3.fromRGB(109,112,109))
local flat=w.Trackside:FindFirstChild("Infield");if flat then flat.Parent=backup end
root:SetAttribute("Status","Dressing circuit")
local details=folder("RoadFurniture");local forest=folder("Forest");local paddock=folder("Paddock")
local asphalt=Color3.fromRGB(57,59,60);local white=Color3.fromRGB(224,224,213);local red=Color3.fromRGB(169,47,38)
for _,r in roads do r.Material=Enum.Material.Asphalt;r.Color=asphalt end
-- Existing runoff blends into the landscape, with gravel retained at tight bends.
for _,p in w.Trackside:GetChildren() do
 if p.Name=="Runoff" then
  local _,y=nearest(p.Position.X,p.Position.Z)
  local tight=false;local best=math.huge;local index=1
  for i=1,#roads,3 do local d=(roads[i].Position-p.Position).Magnitude;if d<best then best=d;index=i end end
  local previous=roads[(index-7)%#roads+1];local nextRoad=roads[(index+5)%#roads+1]
  tight=previous.CFrame.LookVector:Dot(nextRoad.CFrame.LookVector)<.9
  p.Material=tight and Enum.Material.Pebble or Enum.Material.SmoothPlastic;p.Color=tight and Color3.fromRGB(151,140,116) or Color3.fromRGB(42,68,45)
 elseif p.Name=="Armco" then p.Color=Color3.fromRGB(116,126,128);p.Reflectance=.1
 elseif p.Name=="Curb" then p.Color=p.Color.G>.5 and white or red end
end
for i,r in roads do
 if i%5==0 then for _,side in {-1,1}do
  -- Guardrail posts and recessed concrete bases.
  part("RailPost",Vector3.new(.35,3.4,.5),r.CFrame*CFrame.new(side*39,.7,0),Color3.fromRGB(90,100,101),Enum.Material.Metal,details)
  if i%10==0 then
   part("FencePost",Vector3.new(.22,8,.22),r.CFrame*CFrame.new(side*43,3.1,0),Color3.fromRGB(105,113,111),Enum.Material.Metal,details)
   for tier=0,2 do part("FenceCable",Vector3.new(.055,.055,38),r.CFrame*CFrame.new(side*43,2+tier*2.3,0),Color3.fromRGB(86,93,89),Enum.Material.Metal,details)end
  end
 end end
 -- Muted rubber traces near braking zones, not heavy black stripes everywhere.
 if (i>110 and i<138) or (i>232 and i<250) or (i>368 and i<391) then
  for _,side in {-1,1}do local p=part("RubberTrace",Vector3.new(.23,.014,r.Size.Z*.85),r.CFrame*CFrame.new(side*2.8,1.021,0),Color3.fromRGB(29,31,31),Enum.Material.Asphalt,details);p.Transparency=.58 end
 end
end
-- Distance boards before five important corners.
for _,corner in {142,202,255,315,392}do
 for k=1,3 do
  local r=roads[(corner-1-k*6)%#roads+1]
  local board=part("BrakingMarker",Vector3.new(3.4,4.3,.25),r.CFrame*CFrame.new(-35,4.4,0),white,Enum.Material.SmoothPlastic,details)
  label(board,tostring(k*50),Enum.NormalId.Front,Color3.fromRGB(22,29,32))
  part("MarkerPost",Vector3.new(.2,3,.2),board.CFrame*CFrame.new(0,-3,0),Color3.fromRGB(100,106,99),Enum.Material.Metal,details)
 end
end
-- Start/finish architecture and start grid paint.
local start=roads[30].CFrame
for _,side in {-1,1}do
 part("TimingTower",Vector3.new(1.2,14,1.2),start*CFrame.new(side*26,7,0),Color3.fromRGB(57,64,65),Enum.Material.Metal,paddock)
end
local bridge=part("TimingGantry",Vector3.new(53,3.4,1.4),start*CFrame.new(0,14,0),Color3.fromRGB(24,36,43),Enum.Material.Metal,paddock)
label(bridge,"RUMBLE RIDES   /   WOODLAND GP",Enum.NormalId.Front);label(bridge,"WOODLAND GP",Enum.NormalId.Back)
for x=-19,19,2 do for row=0,1 do
 part("FinishChecker",Vector3.new(2,.018,1.3),start*CFrame.new(x,1.035,row*1.3),((x+19)/2+row)%2==0 and white or Color3.fromRGB(30,32,33),Enum.Material.SmoothPlastic,paddock)
end end
for _,grid in w.SpawnPoints:GetChildren() do
 for _,side in {-1,1}do part("GridBox",Vector3.new(.18,.018,8),grid.CFrame*CFrame.new(side*5,-.46,0),white,Enum.Material.SmoothPlastic,paddock)end
 part("GridStop",Vector3.new(10,.018,.18),grid.CFrame*CFrame.new(0,-.46,-4),white,Enum.Material.SmoothPlastic,paddock)
end
-- Modular garages, glazed hospitality level, roof overhang and service apron.
part("PitApron",Vector3.new(540,.2,62),CFrame.new(4020,30.86,-400),Color3.fromRGB(93,94,91),Enum.Material.Concrete,paddock)
part("GarageBlock",Vector3.new(480,15,29),CFrame.new(4010,38,-425),Color3.fromRGB(178,181,171),Enum.Material.Concrete,paddock)
part("HospitalityFloor",Vector3.new(484,1,32),CFrame.new(4010,46,-424),Color3.fromRGB(79,88,91),Enum.Material.Metal,paddock)
part("HospitalityGlazing",Vector3.new(468,8,1),CFrame.new(4010,51,-408.5),Color3.fromRGB(58,95,111),Enum.Material.Glass,paddock)
part("Roof",Vector3.new(494,1,40),CFrame.new(4010,55.7,-421),Color3.fromRGB(59,66,66),Enum.Material.Metal,paddock)
for bay=1,16 do
 local x=3769+bay*28
 part("GarageDoor",Vector3.new(23,10,.25),CFrame.new(x,36.3,-410.35),Color3.fromRGB(64,73,78),Enum.Material.Metal,paddock)
 for line=1,5 do part("DoorSlat",Vector3.new(23,.08,.06),CFrame.new(x,32+line*1.65,-410.15),Color3.fromRGB(113,122,125),Enum.Material.Metal,paddock)end
 local plaque=part("BayNumber",Vector3.new(6,2,.25),CFrame.new(x,43,-410),red,Enum.Material.SmoothPlastic,paddock);label(plaque,string.format("%02d",bay),Enum.NormalId.Back)
 part("WindowMullion",Vector3.new(.35,8,.4),CFrame.new(x,51,-408),Color3.fromRGB(131,141,141),Enum.Material.Metal,paddock)
 part("PitBox",Vector3.new(22,.018,.2),CFrame.new(x,31,-383),white,Enum.Material.SmoothPlastic,paddock)
 part("ToolCabinet",Vector3.new(3,3,1.5),CFrame.new(x+9,32.5,-405),red,Enum.Material.Metal,paddock)
end
local banner=part("PitBrand",Vector3.new(95,4,.2),CFrame.new(4000,55,-407),Color3.fromRGB(26,38,44),Enum.Material.Metal,paddock);label(banner,"WOODLAND MOTORSPORT PARK",Enum.NormalId.Back)
-- A restrained spectator stand opposite the pits, beyond the guardrail.
for tier=0,5 do
 part("GrandstandTerrace",Vector3.new(160,.5,5),CFrame.new(3970,31+tier*1.8,-229+tier*5),Color3.fromRGB(138,143,137),Enum.Material.Concrete,paddock)
 for seat=0,31 do part("SpectatorSeat",Vector3.new(3.2,.35,2.5),CFrame.new(3892+seat*5,32+tier*1.8,-229+tier*5),tier%2==0 and Color3.fromRGB(75,102,112) or red,Enum.Material.SmoothPlastic,paddock)end
end
part("GrandstandRoof",Vector3.new(171,.65,37),CFrame.new(3970,51,-214),Color3.fromRGB(65,75,74),Enum.Material.Metal,paddock)
for _,x in {3890,3970,4050}do part("GrandstandColumn",Vector3.new(.55,20,.55),CFrame.new(x,41,-199),Color3.fromRGB(77,85,84),Enum.Material.Metal,paddock)end
-- Reuse the mesh foliage already present in this project; no new asset dependency.
local template=assert(game.ServerStorage:FindFirstChild("PineVisualCandidate"),"Pine template missing")
local rng=Random.new(240926);local trees=0
for x=3250,4800,42 do for z=-730,720,42 do
 local px=x+rng:NextNumber(-15,15);local pz=z+rng:NextNumber(-15,15);local h,d=height(px,pz)
 local pit=px>3500 and px<4510 and pz>-480 and pz< -330
 local stand=px>3860 and px<4080 and pz>-256 and pz< -182
 local chance=d<140 and .83 or .55
 if d>64 and not pit and not stand and rng:NextNumber()<chance then
  local tree=template:Clone();tree.Name="Pine_"..trees;tree:ScaleTo(rng:NextNumber(.33,.65))
  for _,o in tree:GetDescendants() do
   if o:IsA("LuaSourceContainer")then o:Destroy()
   elseif o:IsA("BasePart")then o.Anchored=true;o.CanCollide=false;o.CanTouch=false;o.CanQuery=false end
  end
  tree:PivotTo(CFrame.new(px,h,pz)*CFrame.Angles(0,rng:NextNumber(0,math.pi*2),0))
  local cf,size=tree:GetBoundingBox();tree:PivotTo(tree:GetPivot()+Vector3.new(0,h-.4-(cf.Y-size.Y/2),0));tree.Parent=forest;trees+=1
 end
end end
lighting.ClockTime=15.2;lighting.Brightness=2.7;lighting.ExposureCompensation=.05;lighting.GlobalShadows=true
lighting.Ambient=Color3.fromRGB(88,99,113);lighting.OutdoorAmbient=Color3.fromRGB(128,141,155)
local atmosphere=lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
atmosphere.Name="WoodlandAtmosphere";atmosphere.Density=.22;atmosphere.Offset=.15;atmosphere.Color=Color3.fromRGB(208,225,232);atmosphere.Decay=Color3.fromRGB(148,161,155);atmosphere.Glare=.12;atmosphere.Haze=1.3;atmosphere.Parent=lighting
root:SetAttribute("TreeCount",trees);root:SetAttribute("Status","Built; verification required")
return {backup=backup.Name,trees=trees,detailParts=#root:GetDescendants(),status=root:GetAttribute("Status")}
