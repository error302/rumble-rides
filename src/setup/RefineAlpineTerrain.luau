-- Reversible terrain detail pass, after BuildAlpinePresentation.
assert(not game:GetService('RunService'):IsRunning(),'Edit mode only')
local w=workspace.RumbleRidesWorld
local terrain=workspace.Terrain
if (w:GetAttribute('AlpineTerrainVersion') or 0)>=1 then return 'Terrain already installed' end
local minimum=Vector3int16.new(-360,-75,-290)
local maximum=Vector3int16.new(410,115,405)
local backup=terrain:CopyRegion(Region3int16.new(minimum,maximum))
backup.Name='TerrainBeforeAlpine_'..os.time();backup:SetAttribute('CellMin',Vector3.new(minimum.X,minimum.Y,minimum.Z));backup.Parent=game.ServerStorage
local rng=Random.new(90811)
for i=1,12 do
 local angle=i*math.pi*2/12
 local center=Vector3.new(100+math.cos(angle)*1050,-30,230+math.sin(angle)*880)
 local height=rng:NextNumber(165,265)
 for tier=0,9 do
  local t=tier/9
  local radius=210*(1-t)+22
  local offset=Vector3.new(math.sin(t*3+i)*32,t*height,math.cos(t*2+i)*28)
  terrain:FillBall(center+offset,radius,t>.78 and Enum.Material.Snow or Enum.Material.Rock)
 end
 for side=1,3 do
  local p=center+Vector3.new(rng:NextNumber(-120,120),-10,rng:NextNumber(-100,100))
  terrain:FillBall(p,rng:NextNumber(100,155),Enum.Material.Rock)
 end
end
local retired=Instance.new('Folder');retired.Name='AlpineRidgeBlockout_'..os.time();retired.Parent=game.ServerStorage
for _,p in ipairs(w.AlpinePresentation:GetChildren()) do if p.Name=='Ridge' or p.Name=='SnowCap' then p.Parent=retired end end
w:SetAttribute('AlpineTerrainVersion',1)
return {terrainBackup=backup.Name,retiredParts=#retired:GetChildren()}
