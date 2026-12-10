--!strict
--[[
    🏎️ APEX COAST — MULTIPLAYER VEHICLE SPAWNER SERVICE
    Spawns individual arcade racing vehicles for up to 8 simultaneous players on the starting grid,
    assigns dedicated network ownership for zero-latency client physics, and manages car lifecycles.
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local VehicleAppearance = require(script.Parent:WaitForChild("VehicleAppearance"))

local VehicleSpawnerService = {}

-- Slot assignments: { [number]: Player? } (Slots 1 through 8)
local gridSlots: { [number]: Player? } = {}
local playerVehicles: { [Player]: Model } = {}
local vehiclesFrozen = false
local spawning: { [Player]: Model } = {}
local restoreAppearance: { [Player]: () -> () } = {}

local function getOrCreateWorldFolder(name: string): Folder
    local world = (Workspace:FindFirstChild("RumbleRidesWorld") or Workspace:WaitForChild("ApexCoastWorld", 10)) :: Folder
    assert(world, "ApexCoastWorld missing; build a track before playing")
    local folder = world:FindFirstChild(name)
    if not folder then
        folder = Instance.new("Folder")
        folder.Name = name
        folder.Parent = world
    end
    return folder :: Folder
end

-- Find next free starting grid slot (1 to 8)
local function getAvailableSlot(player: Player): number?
    for slot, occupant in pairs(gridSlots) do
        if occupant == player then return slot end
    end
    for slot = 1, 8 do
        if gridSlots[slot] == nil or gridSlots[slot] == player then
            gridSlots[slot] = player
            return slot
        end
    end
    return nil -- Never place an overflow player inside another player's car.
end

local function gridCFrame(slotNum: number): CFrame
    local world = (Workspace:FindFirstChild("RumbleRidesWorld") or Workspace:FindFirstChild("ApexCoastWorld"))
    local points = world and world:FindFirstChild("SpawnPoints")
    local point = points and points:FindFirstChild("GridSlot_" .. slotNum)
    if point and point:IsA("BasePart") then return point.CFrame * CFrame.new(0, 3.2, 0) end
    return CFrame.new(slotNum % 2 == 0 and 6 or -6, 4, -80 + slotNum * 14)
end

function VehicleSpawnerService.Init()
    local vehiclesFolder = getOrCreateWorldFolder("Vehicles")

    -- Clean up vehicles when a player leaves
    Players.PlayerRemoving:Connect(function(player)
        spawning[player] = nil
        VehicleSpawnerService.DespawnVehicle(player)
        for slot, occupant in pairs(gridSlots) do
            if occupant == player then
                gridSlots[slot] = nil
            end
        end
    end)
end

local function spawnVehicle(player: Player, expectedCharacter: Model?): Model?
    local character = expectedCharacter or player.Character
    if not character or character ~= player.Character or player.Parent ~= Players then return nil end
    local hrp = character:WaitForChild("HumanoidRootPart", 5) :: BasePart?
    local humanoid = character:WaitForChild("Humanoid", 5) :: Humanoid?

    if not hrp or not humanoid or humanoid.Health <= 0 or character ~= player.Character or player.Parent ~= Players then
        if spawning[player] == character then spawning[player] = nil end
        return nil
    end
    local slotNum = getAvailableSlot(player)
    if not slotNum then spawning[player] = nil; return nil end

    -- Remove existing car if any
    VehicleSpawnerService.DespawnVehicle(player)

    local world = (Workspace:FindFirstChild("RumbleRidesWorld") or Workspace:FindFirstChild("ApexCoastWorld"))
    if not world then return nil end

    local vehiclesFolder = getOrCreateWorldFolder("Vehicles")
    local spawnCFrame = gridCFrame(slotNum)

    -- Build Player Vehicle Model
    local carModel = Instance.new("Model")
    carModel.Name = "Vehicle_" .. player.Name

    -- Main Chassis
    local chassis = Instance.new("Part")
    chassis.Name = "Chassis"
    chassis.Size = Vector3.new(8, 2.5, 14)
    chassis.CFrame = spawnCFrame
    -- Distinct color per grid slot
    local slotColors = {
        Color3.fromRGB(220, 35, 35),   -- Slot 1: Racing Red
        Color3.fromRGB(35, 120, 220),  -- Slot 2: Electric Blue
        Color3.fromRGB(220, 180, 20),  -- Slot 3: Cartoon Yellow
        Color3.fromRGB(40, 180, 60),   -- Slot 4: Monster Green
        Color3.fromRGB(160, 40, 200),  -- Slot 5: Purple Menace
        Color3.fromRGB(220, 100, 20),  -- Slot 6: Fire Orange
        Color3.fromRGB(40, 210, 210),  -- Slot 7: Aqua Jet
        Color3.fromRGB(220, 50, 140)   -- Slot 8: Hot Pink
    }
    chassis.Color = slotColors[slotNum] or Color3.fromRGB(220, 35, 35)
    chassis.Material = Enum.Material.SmoothPlastic
    chassis.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.1, 0, 100, 100)
    chassis.TopSurface = Enum.SurfaceType.Smooth
    chassis.BottomSurface = Enum.SurfaceType.Smooth
    chassis.Parent = carModel
    carModel.PrimaryPart = chassis

    -- Driver Seat
    local seat = Instance.new("VehicleSeat")
    seat.Name = "DriverSeat"
    seat.Size = Vector3.new(3, 1, 3)
    seat.CFrame = chassis.CFrame * CFrame.new(0, 1.5, 0)
    seat.MaxSpeed = 0 -- Physics driven by custom client controller
    seat.Torque = 0
    seat.TurnSpeed = 0
    seat.Parent = carModel

    local seatWeld = Instance.new("WeldConstraint")
    seatWeld.Part0 = chassis
    seatWeld.Part1 = seat
    seatWeld.Parent = chassis

    -- 4 Cartoon Wheels
    local wheelOffsets = {
        {Name = "Wheel_FL", Pos = Vector3.new(-4.5, -0.6, -4)},
        {Name = "Wheel_FR", Pos = Vector3.new(4.5, -0.6, -4)},
        {Name = "Wheel_RL", Pos = Vector3.new(-4.5, -0.4, 4.5), Scale = 1.25},
        {Name = "Wheel_RR", Pos = Vector3.new(4.5, -0.4, 4.5), Scale = 1.25},
    }

    for _, w in ipairs(wheelOffsets) do
        local scale = w.Scale or 1.0
        local wheel = Instance.new("Part")
        wheel.Name = w.Name
        wheel.Shape = Enum.PartType.Cylinder
        wheel.Size = Vector3.new(2 * scale, 4 * scale, 4 * scale)
        wheel.CFrame = chassis.CFrame * CFrame.new(w.Pos)
        wheel.Color = Color3.fromRGB(25, 25, 25)
        wheel.Material = Enum.Material.Rubber
        wheel.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.05, 0, 100, 100)
        wheel.CanCollide = true
        wheel.Parent = carModel

        local weld = Instance.new("WeldConstraint")
        weld.Part0 = chassis
        weld.Part1 = wheel
        weld.Parent = chassis
    end

    -- Exhaust Flames Emitter
    local exhaust = Instance.new("Part")
    exhaust.Name = "Exhaust"
    exhaust.Size = Vector3.new(1.5, 1, 1)
    exhaust.CFrame = chassis.CFrame * CFrame.new(0, -0.2, 7)
    exhaust.Color = Color3.fromRGB(40, 40, 40)
    exhaust.Parent = carModel

    local exhaustWeld = Instance.new("WeldConstraint")
    exhaustWeld.Part0 = chassis
    exhaustWeld.Part1 = exhaust
    exhaustWeld.Parent = chassis

    local smoke = Instance.new("ParticleEmitter")
    smoke.Name = "ExhaustFlames"
    smoke.Color = ColorSequence.new(Color3.fromRGB(255, 120, 20), Color3.fromRGB(255, 220, 0))
    smoke.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)})
    smoke.Rate = 20
    smoke.Speed = NumberRange.new(6, 14)
    smoke.SpreadAngle = Vector2.new(15, 15)
    smoke.EmissionDirection = Enum.NormalId.Back
    smoke.Parent = exhaust

    -- Set Driver Attribute
    carModel:SetAttribute("DriverUserId", player.UserId)
    local hideAvatar = VehicleAppearance.Apply(carModel)
    carModel.Parent = vehiclesFolder
    playerVehicles[player] = carModel
    chassis.Anchored = vehiclesFrozen

    -- Assign Network Ownership directly to player client for zero-latency handling!
    if not vehiclesFrozen then chassis:SetNetworkOwner(player) end

    if hideAvatar then
        local original: { [Instance]: number } = {}
        local function hide(item: Instance)
            if item:IsA("BasePart") or item:IsA("Decal") then
                if original[item] == nil then original[item] = item.Transparency end
                item.Transparency = 1
            end
        end
        local function restore()
            for item, transparency in pairs(original) do
                if item.Parent and (item:IsA("BasePart") or item:IsA("Decal")) then
                    item.Transparency = transparency
                end
            end
            table.clear(original)
        end
        local added = character.DescendantAdded:Connect(function(item)
            if seat.Occupant == humanoid then hide(item) end
        end)
        local seated = seat:GetPropertyChangedSignal("Occupant"):Connect(function()
            if seat.Occupant == humanoid then
                for _, item in ipairs(character:GetDescendants()) do hide(item) end
            else restore() end
        end)
        restoreAppearance[player] = function()
            added:Disconnect()
            seated:Disconnect()
            restore()
        end
    end

    -- Sit player in the driver seat
    task.spawn(function()
        -- A destroyed seat can leave Humanoid.Sit set briefly. Bring the same
        -- living character to the new grid before retrying the seat attachment.
        for _ = 1, 8 do
            if character ~= player.Character or humanoid.Health <= 0 or not seat.Parent then return end
            if seat.Occupant == humanoid then return end
            humanoid.Sit = false
            character:PivotTo(seat.CFrame * CFrame.new(0, 3, 0))
            hrp.AssemblyLinearVelocity = Vector3.zero
            task.wait(0.15)
            if character ~= player.Character or not seat.Parent then return end
            seat:Sit(humanoid)
            task.wait(0.25)
        end
    end)

    print(string.format("🏎️ [Multiplayer Spawner]: Spawned %s at Grid Slot #%d (Network Owner: %s)", carModel.Name, slotNum, player.Name))
    return carModel
end

function VehicleSpawnerService.SpawnVehicleForPlayer(player: Player, expectedCharacter: Model?): Model?
    local character = expectedCharacter or player.Character
    if not character then return nil end
    if spawning[player] == character then return playerVehicles[player] end
    spawning[player] = character
    local ok, result = pcall(spawnVehicle, player, character)
    if spawning[player] == character then spawning[player] = nil end
    if not ok then error(result) end
    return result
end

function VehicleSpawnerService.DespawnVehicle(player: Player)
    if restoreAppearance[player] then
        restoreAppearance[player]()
        restoreAppearance[player] = nil
    end
    local car = playerVehicles[player]
    if car and car.Parent then
        car:Destroy()
    end
    playerVehicles[player] = nil
end

function VehicleSpawnerService.ReturnToPaddock(player: Player)
    spawning[player]=nil
    VehicleSpawnerService.DespawnVehicle(player)
    for slot,occupant in pairs(gridSlots) do if occupant==player then gridSlots[slot]=nil end end
    local world=Workspace:FindFirstChild("RumbleRidesWorld") or Workspace:FindFirstChild("ApexCoastWorld")
    local spawn=world and world:FindFirstChild("PaddockSpawn")
    if player.Character and spawn and spawn:IsA("BasePart") then
        player.Character:PivotTo(spawn.CFrame*CFrame.new(0,4,0))
    end
end

function VehicleSpawnerService.GetVehicle(player: Player): Model?
    return playerVehicles[player]
end

-- Freeze/Unfreeze all vehicles on starting grid
function VehicleSpawnerService.SetVehiclesFrozen(frozen: boolean)
    vehiclesFrozen = frozen
    for player, car in pairs(playerVehicles) do
        local chassis = car.PrimaryPart or car:FindFirstChild("Chassis") :: BasePart?
        if chassis then
            chassis.Anchored = frozen
            chassis.AssemblyLinearVelocity = Vector3.zero
            chassis.AssemblyAngularVelocity = Vector3.zero
            if not frozen and player.Parent == Players then chassis:SetNetworkOwner(player) end
        end
    end
end

function VehicleSpawnerService.ResetGrid(racers: { Player })
    for _, player in ipairs(racers) do
        local car = playerVehicles[player]
        local slot = getAvailableSlot(player)
        if car and car.PrimaryPart and slot then
            car:PivotTo(gridCFrame(slot))
            car.PrimaryPart.AssemblyLinearVelocity = Vector3.zero
            car.PrimaryPart.AssemblyAngularVelocity = Vector3.zero
        end
    end
end

return VehicleSpawnerService
