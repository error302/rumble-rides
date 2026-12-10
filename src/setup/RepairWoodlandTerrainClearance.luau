-- Finish the Woodland voxel road bed without changing the drivable road mesh.
assert(not game:GetService('RunService'):IsRunning(),'Edit mode only')
local world=assert(workspace:FindFirstChild('RumbleRidesWorld'))
assert(world:GetAttribute('TrackName')=='Woodland GP','Woodland-specific terrain bounds')
local backup=Instance.new('Folder');backup.Name='TerrainVergeRepair_'..os.time();backup.Parent=game.ServerStorage
local snapshot=workspace.Terrain:CopyRegion(Region3int16.new(Vector3int16.new(800,-8,-210),Vector3int16.new(1220,48,210)))
snapshot.Name='TerrainBeforeVergeRepair';snapshot.Parent=backup
local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={workspace.Terrain}
local fixed={}
for pass=1,3 do
 local bad={}
 for _,road in world.Track:GetChildren() do
  if road:IsA('BasePart') then for _,x in {-.4,0,.4} do for _,z in {-.49,0,.49} do
   local p=road.CFrame:PointToWorldSpace(Vector3.new(x*road.Size.X,road.Size.Y/2,z*road.Size.Z))
   local hit=workspace:Raycast(p+Vector3.new(0,200,0),Vector3.new(0,-240,0),params)
   if hit and hit.Position.Y>p.Y-.2 then bad[road]=true end
  end end end
 end
 if next(bad)==nil then break end
 for road in bad do
  workspace.Terrain:FillBlock(road.CFrame*CFrame.new(0,road.Size.Y/2+3,0),Vector3.new(road.Size.X+6,12,road.Size.Z+4),Enum.Material.Air)
  fixed[road.Name]=true
 end
end
local count=0;for _ in fixed do count+=1 end
backup:SetAttribute('RepairedRoadSections',count)
return game.HttpService:JSONEncode({sections=count,backup=backup:GetFullName()})
