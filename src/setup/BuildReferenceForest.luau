-- Edit-only placement. Import free Creator Store asset 73454171742334 as
-- ServerStorage.PineVisualCandidate first. Keep downloaded scripts out of Workspace.
assert(not game:GetService('RunService'):IsRunning(),'Edit mode only')
local w=workspace.RumbleRidesWorld
if w:FindFirstChild('ReferenceForestSlice')then return 'Already placed' end
local template=assert(game.ServerStorage:FindFirstChild('PineVisualCandidate'),'Pine mesh candidate missing')
for _,v in template:GetDescendants()do
 if v:IsA('LuaSourceContainer')then v:Destroy()
 elseif v:IsA('BasePart')then v.Anchored=true;v.CanCollide=false;v.CanTouch=false;v.CanQuery=false end
end
local f=Instance.new('Folder');f.Name='ReferenceForestSlice';f:SetAttribute('SourceAsset',73454171742334);f.Parent=w
local rng=Random.new(4923);local count=0
for i=3,115,4 do
 local r=w.Track:FindFirstChild('Road_'..i)
 if r then for _,side in {-1,1}do for layer=1,2 do
  local pos=r.CFrame:PointToWorldSpace(Vector3.new(side*(44+layer*17+rng:NextNumber(-4,4)),0,rng:NextNumber(-4,4)))
  local clearance=math.huge
  for _,other in w.Track:GetChildren()do
   clearance=math.min(clearance,(Vector3.new(other.Position.X,0,other.Position.Z)-Vector3.new(pos.X,0,pos.Z)).Magnitude)
  end
  if clearance>44 then
   local t=template:Clone();t.Name='Pine_'..count;t:ScaleTo(rng:NextNumber(.38,.61))
   t:PivotTo(CFrame.new(pos.X,0,pos.Z)*CFrame.Angles(0,rng:NextNumber(0,math.pi*2),0))
   local cf,size=t:GetBoundingBox();t:PivotTo(t:GetPivot()+Vector3.new(0,-3-(cf.Position.Y-size.Y*.5),0))
   t.Parent=f;count+=1
  end
 end end end
end
return {trees=count,nextStep='Run RefineReferenceForest to exclude infrastructure and archive old block trees'}
