-- Edit-only refinement of the first forest slice. Candidate model is deliberately
-- held in ServerStorage; source asset 73454171742334 by StoneSymmetry.
assert(not game:GetService('RunService'):IsRunning(),'Edit mode only')
local w=workspace.RumbleRidesWorld
local forest=assert(w:FindFirstChild('ReferenceForestSlice'),'Place the candidate forest first')
if forest:GetAttribute('Refined') then return 'Already refined' end
local archive=Instance.new('Folder');archive.Name='ReferenceForestBefore_'..os.time();archive.Parent=game.ServerStorage
local lighting=game:GetService('Lighting')
for _,key in {'ClockTime','Brightness','ExposureCompensation','Ambient','OutdoorAmbient'} do archive:SetAttribute(key,lighting[key])end
local presentation=w.AlpinePresentation
local structures={}
for _,p in presentation:GetChildren()do
 if p:IsA('BasePart') and (p.Name=='PitFoundation' or p.Name=='GrandstandTier' or p.Name=='PitRoof')then table.insert(structures,p)end
end
local removed=0
for _,t in forest:GetChildren()do
 local cf=t:GetBoundingBox();local overlaps=false
 for _,p in structures do
  local localPoint=p.CFrame:PointToObjectSpace(cf.Position)
  if math.abs(localPoint.X)<p.Size.X/2+12 and math.abs(localPoint.Z)<p.Size.Z/2+12 then overlaps=true;break end
 end
 if overlaps then t.Parent=archive;removed+=1 end
end
local replaced=0
for _,p in presentation:GetChildren()do
 if p.Name=='FirCrown' or p.Name=='FirTrunk' then
  local distance=math.huge
  for i=3,115,4 do local r=w.Track:FindFirstChild('Road_'..i)
   if r then distance=math.min(distance,(Vector3.new(r.Position.X,0,r.Position.Z)-Vector3.new(p.Position.X,0,p.Position.Z)).Magnitude)end
  end
  if distance<125 then p.Parent=archive;replaced+=1 end
 end
end
lighting.ClockTime=14
lighting.Brightness=2.5
lighting.ExposureCompensation=0
lighting.Ambient=Color3.fromRGB(105,109,117)
lighting.OutdoorAmbient=Color3.fromRGB(128,137,150)
forest:SetAttribute('Refined',true)
return {backup=archive.Name,trees=#forest:GetChildren(),infrastructureConflictsRemoved=removed,blockPartsArchived=replaced}
