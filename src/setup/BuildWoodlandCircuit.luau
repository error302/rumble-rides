-- Original Grand Prix-style circuit draft, isolated from the active Glacier race.
-- References inform corner vocabulary; these control points are original.
assert(not game:GetService('RunService'):IsRunning(),'Edit mode only')
assert(not workspace:FindFirstChild('WoodlandCircuitDraft'),'Draft already exists')
local origin=Vector3.new(4000,30,0)
local controls={
 {-450,0,-300},{0,0,-300},{450,0,-300},{580,0,-250},{590,0,-150},
 {470,2,-120},{330,7,-120},{390,16,0},{270,24,70},{330,32,180},
 {220,37,300},{40,32,270},{-50,25,200},{-10,18,100},{-140,12,60},
 {-120,6,-70},{-260,1,-110},{-430,0,-100},{-540,0,-180},{-550,0,-270},
}
local points={};for _,p in controls do table.insert(points,Vector3.new(p[1],p[2],p[3])+origin)end
local function point(i)return points[(i-1)%#points+1]end
local function spline(i,t)
 local a,b,c,d=point(i-1),point(i),point(i+1),point(i+2)
 return .5*((2*b)+(-a+c)*t+(2*a-5*b+4*c-d)*t*t+(-a+3*b-3*c+d)*t*t*t)
end
local samples={}
for i=1,#points do
 local steps=math.max(10,math.ceil((point(i+1)-point(i)).Magnitude/8))
 for j=0,steps-1 do table.insert(samples,spline(i,j/steps))end
end
local model=Instance.new('Model');model.Name='WoodlandCircuitDraft'
model:SetAttribute('Status','Geometry draft; not active race');model:SetAttribute('OriginalLayout',true)
local roadFolder=Instance.new('Folder');roadFolder.Name='Track';roadFolder.Parent=model
local detail=Instance.new('Folder');detail.Name='Trackside';detail.Parent=model
local function part(name,size,cf,color,material,parent,collision)
 local p=Instance.new('Part');p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=material
 p.Anchored=true;p.CanCollide=collision==true;p.CanTouch=false;p.CanQuery=collision==true
 p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=parent;return p
end
local length=0;local maxGrade=0
for i,a in samples do
 local b=samples[i%#samples+1];local delta=b-a;local cf=CFrame.lookAt((a+b)/2,b)
 local segmentLength=delta.Magnitude;length+=segmentLength
 maxGrade=math.max(maxGrade,math.abs(delta.Y)/math.max(.01,Vector3.new(delta.X,0,delta.Z).Magnitude))
 local road=part('Road_'..i,Vector3.new(40,2,segmentLength+1.2),cf,Color3.fromRGB(55,57,59),Enum.Material.Asphalt,roadFolder,true)
 road:SetAttribute('RouteIndex',i)
 for _,side in {-1,1}do
  part('WhiteLine',Vector3.new(.25,.04,segmentLength+1.2),cf*CFrame.new(side*19,1.025,0),Color3.fromRGB(224,224,218),Enum.Material.SmoothPlastic,detail,false)
  part('Curb',Vector3.new(3,.23,segmentLength+1.2),cf*CFrame.new(side*21,1.04,0),i%4<2 and Color3.fromRGB(180,42,43) or Color3.fromRGB(223,222,215),Enum.Material.Concrete,detail,true)
  part('Runoff',Vector3.new(15,.5,segmentLength+1.2),cf*CFrame.new(side*30,.65,0),Color3.fromRGB(142,136,118),Enum.Material.Pebble,detail,true)
  for tier=0,1 do part('Armco',Vector3.new(.35,.65,segmentLength+1.2),cf*CFrame.new(side*39,2.1+tier*.85,0),Color3.fromRGB(147,151,153),Enum.Material.Metal,detail,true)end
 end
end
-- Five route markers compatible with the existing race's checkpoint count.
local cps=Instance.new('Folder');cps.Name='CheckpointDrafts';cps.Parent=model
for k=1,5 do
 local index=math.floor((k-1)*#samples/5)+1;local a=samples[index];local b=samples[index%#samples+1]
 local p=part('CP_'..k,Vector3.new(42,12,2),CFrame.lookAt(a+Vector3.yAxis*7,b+Vector3.yAxis*7),Color3.fromRGB(230,70,60),Enum.Material.SmoothPlastic,cps,false)
 p.Transparency=.85;p:SetAttribute('Index',k);p:SetAttribute('RouteIndex',index)
end
part('Infield',Vector3.new(1350,4,820),CFrame.new(origin+Vector3.new(0,-4,0)),Color3.fromRGB(42,65,45),Enum.Material.SmoothPlastic,detail,true)
-- Simple separate pit lane in this geometry draft.
part('PitLane',Vector3.new(650,2,22),CFrame.new(origin+Vector3.new(0,0,-359)),Color3.fromRGB(65,66,68),Enum.Material.Asphalt,detail,true)
for _,side in {-1,1}do
 local a=origin+Vector3.new(side*325,0,-359);local b=origin+Vector3.new(side*425,0,-300)
 part('PitEntryExit',Vector3.new(22,2,(b-a).Magnitude+1),CFrame.lookAt((a+b)/2,b),Color3.fromRGB(65,66,68),Enum.Material.Asphalt,detail,true)
end
model:SetAttribute('RouteLengthStuds',length);model:SetAttribute('MaximumGrade',maxGrade)
model.Parent=workspace
-- Probe actual physical road across the driving corridor, not just its centerline.
local ray=RaycastParams.new();ray.FilterType=Enum.RaycastFilterType.Include;ray.FilterDescendantsInstances={roadFolder}
local misses=0;local probes=0
for _,p in roadFolder:GetChildren()do for _,x in {-18,0,18}do for _,z in {-.4,0,.4}do
 local q=p.CFrame:PointToWorldSpace(Vector3.new(x,0,p.Size.Z*z));probes+=1
 if not workspace:Raycast(q+Vector3.yAxis*15,Vector3.yAxis*-30,ray)then misses+=1 end
end end end
model:SetAttribute('SurfaceProbeMisses',misses)
workspace.CurrentCamera.CFrame=CFrame.lookAt(origin+Vector3.new(0,1300,-50),origin)
return {segments=#samples,lengthStuds=length,maxGrade=maxGrade,probes=probes,misses=misses,status='Isolated geometry draft; active race unchanged'}
