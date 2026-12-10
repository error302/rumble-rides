-- Read-only edit-time diagnostic. This does not replace driving/performance review.
assert(not game:GetService("RunService"):IsRunning(), "Stop Play before auditing the authored circuit")
local world = workspace:FindFirstChild("RumbleRidesWorld") or workspace:FindFirstChild("ApexCoastWorld")
assert(world, "No active Rumble Rides circuit found")
local track = assert(world:FindFirstChild("Track"), "Active world has no Track folder")
local roads = {}
for _,object in ipairs(track:GetChildren()) do
    if object:IsA("BasePart") and object.Name:match("^Road_?%d+$") then table.insert(roads,object) end
end
table.sort(roads,function(a,b) return tonumber(a.Name:match("%d+")) < tonumber(b.Name:match("%d+")) end)
assert(#roads > 2, "Not enough road segments to audit")
local surface = RaycastParams.new()
surface.FilterType = Enum.RaycastFilterType.Include
surface.FilterDescendantsInstances = {track}
surface.RespectCanCollide = true
local corridor = RaycastParams.new()
corridor.FilterType = Enum.RaycastFilterType.Exclude
corridor.FilterDescendantsInstances = {track}
corridor.RespectCanCollide = true
local terrainParams=RaycastParams.new()
terrainParams.FilterType=Enum.RaycastFilterType.Include
terrainParams.FilterDescendantsInstances={workspace.Terrain}
local terrainPenetrations=0
local maxTerrainDelta=-math.huge
local failures = {}
local probes, missingRoad, obstructions = 0,0,0
local maxGrade = 0
for i,road in ipairs(roads) do
    local nextRoad = roads[i % #roads + 1]
    local delta = nextRoad.Position-road.Position
    maxGrade = math.max(maxGrade,math.abs(delta.Y)/math.max(.01,Vector2.new(delta.X,delta.Z).Magnitude))
    -- Sample near both verges and across both seams, not just the centerline.
    for _,x in ipairs({-.4,0,.4}) do
        for _,z in ipairs({-.49,0,.49}) do
            probes += 1
            local nominal = road.CFrame:PointToWorldSpace(Vector3.new(x*road.Size.X,road.Size.Y/2,z*road.Size.Z))
            local terrainHit=workspace:Raycast(nominal+Vector3.new(0,200,0),Vector3.new(0,-240,0),terrainParams)
            if terrainHit then
                local delta=terrainHit.Position.Y-nominal.Y
                maxTerrainDelta=math.max(maxTerrainDelta,delta)
                if delta>.05 then
                    terrainPenetrations+=1
                    if #failures<100 then table.insert(failures,{road=road.Name,kind="Terrain above road",height=delta,x=x,z=z}) end
                end
            end
            local hit = workspace:Raycast(nominal+Vector3.new(0,3,0),Vector3.new(0,-6,0),surface)
            if not hit then
                missingRoad += 1
                if #failures<100 then table.insert(failures,{road=road.Name,kind="Missing road",x=x,z=z}) end
            else
                -- Eight studs of headroom accommodates the current car body.
                -- Allow ordinary curb lips up to 0.3 studs.
                local block = workspace:Raycast(hit.Position+Vector3.new(0,8,0),Vector3.new(0,-7.7,0),corridor)
                if block then
                    obstructions += 1
                    if #failures<100 then
                        table.insert(failures,{road=road.Name,kind="Driving corridor obstruction",
                            object=block.Instance:GetFullName(),material=block.Material.Name,
                            height=block.Position.Y-hit.Position.Y,x=x,z=z})
                    end
                end
            end
        end
    end
    if i%50==0 then task.wait() end
end
return game:GetService("HttpService"):JSONEncode({world=world:GetFullName(),roads=#roads,
    probes=probes,terrainPenetrations=terrainPenetrations,maxTerrainDelta=maxTerrainDelta,missingRoad=missingRoad,obstructions=obstructions,maxGradePercent=maxGrade*100,
    failures=failures,notes="First 100 failures retained. Raycasts do not detect decorative grass blades or prove suspension, handling, or performance."})
