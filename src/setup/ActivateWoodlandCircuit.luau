-- Edit-only reversible race integration. Preserves Glacier in ServerStorage.
assert(not game:GetService('RunService'):IsRunning(),'Edit mode only')
local old=workspace.RumbleRidesWorld
if old:GetAttribute('TrackName')=='Woodland GP' then return 'Already active' end
local draft=assert(workspace:FindFirstChild('WoodlandCircuitDraft'),'Build draft first')
local w=draft:Clone();w.Name='WoodlandIntegrationPending';w.Parent=workspace
local roads=w.Track:GetChildren();table.sort(roads,function(a,b)return a:GetAttribute('RouteIndex')<b:GetAttribute('RouteIndex')end)
local startIndex=30
local cp=w.CheckpointDrafts;cp.Name='Checkpoints'
for _,p in cp:GetChildren()do
 local k=p:GetAttribute('Index');local r=roads[(startIndex-1+math.floor((k-1)*#roads/5))%#roads+1]
 p.Name='Checkpoint_'..k;p.Size=Vector3.new(42,18,8);p.CFrame=r.CFrame*CFrame.new(0,8,0)
 p.Transparency=1;p.CanTouch=true;p.CanQuery=false;p.CanCollide=false
 p:SetAttribute('RouteIndex',r:GetAttribute('RouteIndex'))
end
local spawn=Instance.new('Folder');spawn.Name='SpawnPoints';spawn.Parent=w
local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={w.Track}
for i=1,8 do
 local r=roads[startIndex-3-math.floor((i-1)/2)*3]
 local pos=r.CFrame:PointToWorldSpace(Vector3.new(i%2==1 and -8 or 8,12,0))
 local hit=assert(workspace:Raycast(pos,Vector3.new(0,-30,0),params),'Grid misses road')
 local p=Instance.new('Part');p.Name='GridSlot_'..i;p.Size=Vector3.new(1,1,1);p.Anchored=true;p.Transparency=1;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false
 local center=Vector3.new(pos.X,hit.Position.Y+.5,pos.Z);p.CFrame=CFrame.lookAt(center,center+r.CFrame.LookVector);p.Parent=spawn
end
local vehicles=Instance.new('Folder');vehicles.Name='Vehicles';vehicles.Parent=w
-- Keep menu-stage characters on solid ground at the new circuit. Without an
-- enabled spawn they can appear at the old origin and lose their root in void.
local paddock=Instance.new('SpawnLocation');paddock.Name='PaddockSpawn'
paddock.Size=Vector3.new(20,1,20);paddock.CFrame=CFrame.new(3750,31.5,-359)
paddock.Anchored=true;paddock.Neutral=true;paddock.Duration=0
paddock.Material=Enum.Material.Asphalt;paddock.Color=Color3.fromRGB(65,66,68);paddock.Parent=w
for _,name in {'BoostPads','RumbleCrates'}do
 local folder=old[name]:Clone();folder.Parent=w
 local list=folder:GetChildren();table.sort(list,function(a,b)return a.Name<b.Name end)
 for i,p in list do if p:IsA('BasePart')then
  local r=roads[(startIndex+math.floor(i*#roads/(#list+1)))%#roads+1]
  p.CFrame=r.CFrame*CFrame.new(0,1+p.Size.Y/2,0)
 end end
end
-- Open both pit connectors through the outer curbs/rails, retain removed pieces
-- in the integration backup so rollback is complete.
local backup=Instance.new('Folder');backup.Name='GlacierBeforeWoodland_'..os.time();backup.Parent=game.ServerStorage
local removed=Instance.new('Folder');removed.Name='PitOpeningPieces';removed.Parent=backup
local connectors={};for _,p in w.Trackside:GetChildren()do if p.Name=='PitEntryExit'then table.insert(connectors,p)end end
for _,p in w.Trackside:GetChildren()do
 if p.Name=='Armco' or p.Name=='Curb'then for _,c in connectors do
  local q=c.CFrame:PointToObjectSpace(p.Position)
  if math.abs(q.X)<c.Size.X/2+7 and math.abs(q.Z)<c.Size.Z/2+7 then p.Parent=removed;break end
 end end
end
w:SetAttribute('TrackName','Woodland GP');w:SetAttribute('Status','Active test circuit; art unfinished')
w:SetAttribute('MenuCameraPosition',roads[startIndex].Position+Vector3.new(35,20,40))
w:SetAttribute('MenuFocusPoint',roads[startIndex].Position)
old.Name='GlacierWorld';old.Parent=backup
draft.Parent=backup
w.Name='RumbleRidesWorld'
return {backup=backup.Name,grid=8,checkpoints=5,openingPieces=#removed:GetChildren(),track='Woodland GP'}
