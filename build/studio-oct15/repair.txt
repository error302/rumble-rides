-- Reversible cleanup of runoff/curb sections that cross another road at tight bends.
assert(not game:GetService('RunService'):IsRunning(), 'Edit mode only')
local world=assert(workspace:FindFirstChild('RumbleRidesWorld'))
assert(world:GetAttribute('TrackName')=='Woodland GP','Inspect the active course before repair')
local backup=Instance.new('Folder');backup.Name='WoodlandCorridorBeforeRepair_'..os.time();backup.Parent=game.ServerStorage
local surface=RaycastParams.new();surface.FilterType=Enum.RaycastFilterType.Include;surface.FilterDescendantsInstances={world.Track};surface.RespectCanCollide=true
local detail=RaycastParams.new();detail.FilterType=Enum.RaycastFilterType.Include;detail.FilterDescendantsInstances={world.Trackside};detail.RespectCanCollide=true
local count=0
for pass=1,6 do
 local offenders={}
 for _,road in world.Track:GetChildren() do
  if road:IsA('BasePart') then
   for _,x in {-.4,0,.4} do for _,z in {-.49,0,.49} do
    local p=road.CFrame:PointToWorldSpace(Vector3.new(x*road.Size.X,road.Size.Y/2,z*road.Size.Z))
    local floor=workspace:Raycast(p+Vector3.new(0,3,0),Vector3.new(0,-6,0),surface)
    if floor then
     local hit=workspace:Raycast(floor.Position+Vector3.new(0,8,0),Vector3.new(0,-7.7,0),detail)
     if hit and (hit.Instance.Name=='Runoff' or hit.Instance.Name=='Curb') and hit.Instance.Parent==world.Trackside then offenders[hit.Instance]=true end
    end
   end end
  end
 end
 local changed=0
 for part in offenders do part:SetAttribute('OriginalParent',world.Trackside:GetFullName());part.Parent=backup;count+=1;changed+=1 end
 if changed==0 then break end
end
backup:SetAttribute('RemovedOverlappingSections',count)
return game.HttpService:JSONEncode({archivedSections=count,backup=backup:GetFullName()})
