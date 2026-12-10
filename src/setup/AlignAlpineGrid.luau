-- Reproject all eight starting positions onto the real circuit surface.
assert(not game:GetService('RunService'):IsRunning(),'Edit mode only')
local w=workspace.RumbleRidesWorld
local roads=w.Track:GetChildren()
table.sort(roads,function(a,b)return tonumber(a.Name:match('%d+'))<tonumber(b.Name:match('%d+')) end)
local first=w.SpawnPoints:FindFirstChild('GridSlot_1')
local nearest,distance=1,math.huge
for i,p in ipairs(roads)do local d=(p.Position-first.Position).Magnitude;if d<distance then nearest,distance=i,d end end
for _,p in ipairs(w.AlpinePresentation:GetChildren())do if p.Name=='GridPaint' then p:Destroy()end end
local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={w.Track}
local checked=0
for i=1,8 do
 local slot=w.SpawnPoints:FindFirstChild('GridSlot_'..i)
 local road=roads[(nearest-1-math.floor((i-1)/2)*3)%#roads+1]
 local pos=road.CFrame:PointToWorldSpace(Vector3.new(i%2==1 and -7.5 or 7.5,15,0))
 local hit=assert(workspace:Raycast(pos,Vector3.new(0,-40,0),params),'Missing grid surface')
 if not slot:GetAttribute('BeforeSurfaceFix')then slot:SetAttribute('BeforeSurfaceFix',slot.CFrame)end
 local heading=Vector3.new(road.CFrame.LookVector.X,0,road.CFrame.LookVector.Z).Unit
 local center=Vector3.new(pos.X,hit.Position.Y+.5,pos.Z)
 slot.CFrame=CFrame.lookAt(center,center+heading)
 slot.Transparency=1;slot.CanCollide=false;slot.CanTouch=false;slot.CanQuery=false
 for _,x in ipairs({-4,4})do
  local p=Instance.new('Part');p.Name='GridPaint';p.Size=Vector3.new(.16,.035,6);p.CFrame=slot.CFrame*CFrame.new(x,-.47,0);p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Color=Color3.fromRGB(214,211,201);p.Parent=w.AlpinePresentation
 end
 checked+=1
end
w:SetAttribute('AlpineGridVersion',1)
return {slotsVerified=checked,firstRoad=nearest}
