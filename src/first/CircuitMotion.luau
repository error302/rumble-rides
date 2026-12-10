-- Lightweight, real 3D circuit sculpture; no dependency on the race loading.
local Motion={}
function Motion.mount(parent,player)
 local v=Instance.new('ViewportFrame');v.Name='AnimatedCircuit';v.BackgroundTransparency=1;v.Ambient=Color3.fromRGB(160,170,185);v.LightColor=Color3.new(1,1,1);v.Parent=parent
 local camera=Instance.new('Camera');camera.FieldOfView=35;camera.Parent=v;v.CurrentCamera=camera
 local model=Instance.new('Model');model.Name='CircuitSculpture';model.Parent=v
 local points={}
 for i=1,48 do local a=i*math.pi*2/48;points[i]=Vector3.new(math.cos(a)*(8+math.sin(a*3)),.35*math.sin(a*2),math.sin(a)*5)end
 local function part(name,size,cf,color)
  local p=Instance.new('Part');p.Name=name;p.Anchored=true;p.CanCollide=false;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=Enum.Material.Metal;p.Parent=model;return p
 end
 for i,a in points do local b=points[i%#points+1];part('Ribbon',Vector3.new(.42,.16,(b-a).Magnitude+.06),CFrame.lookAt((a+b)/2,b),Color3.fromRGB(205,212,225))end
 local marker=part('MovingMarker',Vector3.new(.55,.35,.9),CFrame.new(points[1]),Color3.fromRGB(232,48,42))
 local t=0;local dead=false
 camera.CFrame=CFrame.lookAt(Vector3.new(0,19,25),Vector3.zero)
 local connection=game:GetService('RunService').RenderStepped:Connect(function(dt)
  if dead or not v.Visible then return end
  local screen=v:FindFirstAncestorWhichIsA('ScreenGui');if screen and not screen.Enabled then return end
  if not player:GetAttribute('ReducedMotion') then t+=math.min(dt,.1) end
  camera.CFrame=CFrame.lookAt(Vector3.new(math.sin(t*.13)*8,19,25),Vector3.zero)
  local f=(t*5)%#points;local i=math.floor(f)+1;local a=points[i];local b=points[i%#points+1]
  marker.CFrame=CFrame.lookAt(a:Lerp(b,f%1)+Vector3.new(0,.3,0),b+Vector3.new(0,.3,0))
 end)
 v.Destroying:Connect(function()dead=true;connection:Disconnect()end)
 return v
end
return Motion
