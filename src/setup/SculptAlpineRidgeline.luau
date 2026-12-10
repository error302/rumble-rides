-- Replace the spherical terrain draft with irregular heightfield peaks.
assert(not game:GetService('RunService'):IsRunning(),'Edit mode only')
local world=workspace.RumbleRidesWorld
local terrain=workspace.Terrain
local original
for _,v in ipairs(game.ServerStorage:GetChildren())do if v:IsA('TerrainRegion') and v.Name:match('^TerrainBeforeAlpine_')then original=v;break end end
assert(original,'Original terrain snapshot required')
local cell=original:GetAttribute('CellMin')
terrain:PasteRegion(original,Vector3int16.new(cell.X,cell.Y,cell.Z),true)
world:SetAttribute('TerrainSculptProgress',0)
task.spawn(function()
 local ok,err=pcall(function()
  for mountain=1,12 do
   local angle=mountain*math.pi*2/12
   local cx,cz=100+math.cos(angle)*1050,230+math.sin(angle)*880
   local region=Region3.new(Vector3.new(cx-280,-12,cz-280),Vector3.new(cx+280,440,cz+280)):ExpandToGrid(4)
   local size=region.Size/4;local origin=region.CFrame.Position-region.Size/2
   local heights={}
   for x=1,size.X do
    heights[x]={}
    for z=1,size.Z do
     local wx,wz=origin.X+(x-.5)*4,origin.Z+(z-.5)*4
     local dx,dz=(wx-cx)/280,(wz-cz)/280
     local radius=math.sqrt(dx*dx+dz*dz)
     local falloff=math.max(0,1-radius)
     local ridge=math.abs(math.noise(wx/90,wz/90,mountain*.37))
     local detail=math.noise(wx/29,wz/29,7)*24
     heights[x][z]=-10+falloff^1.2*(320+ridge*180+detail)
    end
   end
   local materials,occupancy={},{}
   for x=1,size.X do
    materials[x]={};occupancy[x]={}
    for y=1,size.Y do
     materials[x][y]={};occupancy[x][y]={}
     local bottom=origin.Y+(y-1)*4
     for z=1,size.Z do
      local h=heights[x][z];local fill=math.clamp((h-bottom)/4,0,1)
      occupancy[x][y][z]=fill
      materials[x][y][z]=fill==0 and Enum.Material.Air or bottom>h*.8 and h>145 and Enum.Material.Snow or Enum.Material.Rock
     end
    end
   end
   terrain:WriteVoxels(region,4,materials,occupancy)
   world:SetAttribute('TerrainSculptProgress',mountain)
   task.wait()
  end
 end)
 if not ok then world:SetAttribute('TerrainSculptError',tostring(err))else world:SetAttribute('AlpineTerrainVersion',2)end
end)
return 'Heightfield terrain generation started; inspect TerrainSculptProgress until 12'
