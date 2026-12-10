--!strict
--[[
    RUN THIS IN ROBLOX STUDIO COMMAND BAR (View -> Command Bar)
    Instantly spawns the prototype arcade racing vehicle (RR_Prototype01)!
]]

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")

local world = Workspace:FindFirstChild("RumbleRidesWorld")
if not world then
    error("Please run BuildTrackAndWorld.luau first to set up RumbleRidesWorld!")
end

local vehiclesFolder = world:WaitForChild("Vehicles") :: Folder
local oldCar = vehiclesFolder:FindFirstChild("RR_Prototype01")
if oldCar then oldCar:Destroy() end

local carModel = Instance.new("Model")
carModel.Name = "RR_Prototype01"

-- Main Chassis
local chassis = Instance.new("Part")
chassis.Name = "Chassis"
chassis.Size = Vector3.new(8, 2.5, 14)
-- Grid slot 1 if Track 1 built its SpawnPoints, otherwise legacy position
local spawnPoints = world:FindFirstChild("SpawnPoints")
local slot1 = spawnPoints and spawnPoints:FindFirstChild("GridSlot_1")
chassis.CFrame = (slot1 and slot1:IsA("BasePart")) and (slot1.CFrame * CFrame.new(0, 3.2, 0)) or CFrame.new(0, 5, -80)
chassis.Color = Color3.fromRGB(220, 30, 30)
chassis.Material = Enum.Material.SmoothPlastic
chassis.TopSurface = Enum.SurfaceType.Smooth
chassis.BottomSurface = Enum.SurfaceType.Smooth
chassis.Parent = carModel
carModel.PrimaryPart = chassis

-- Engine Block / Hood Scoop (Wacky comic car details)
local scoop = Instance.new("Part")
scoop.Name = "HoodScoop"
scoop.Size = Vector3.new(3, 2, 4)
scoop.CFrame = chassis.CFrame * CFrame.new(0, 2, -3)
scoop.Color = Color3.fromRGB(30, 30, 30)
scoop.Material = Enum.Material.Metal
scoop.Parent = carModel

local scoopWeld = Instance.new("WeldConstraint")
scoopWeld.Part0 = chassis
scoopWeld.Part1 = scoop
scoopWeld.Parent = chassis

-- Big Rear Wing / Spoiler
local spoilerPillarL = Instance.new("Part")
spoilerPillarL.Size = Vector3.new(0.6, 3, 1)
spoilerPillarL.CFrame = chassis.CFrame * CFrame.new(-3, 2.5, 5.5)
spoilerPillarL.Color = Color3.fromRGB(30, 30, 30)
spoilerPillarL.Parent = carModel

local spoilerPillarR = spoilerPillarL:Clone()
spoilerPillarR.CFrame = chassis.CFrame * CFrame.new(3, 2.5, 5.5)
spoilerPillarR.Parent = carModel

local spoilerWing = Instance.new("Part")
spoilerWing.Size = Vector3.new(9, 0.6, 2.5)
spoilerWing.CFrame = chassis.CFrame * CFrame.new(0, 4, 5.5) * CFrame.Angles(math.rad(-10), 0, 0)
spoilerWing.Color = Color3.fromRGB(255, 215, 0)
spoilerWing.Material = Enum.Material.SmoothPlastic
spoilerWing.Parent = carModel

for _, part in ipairs({spoilerPillarL, spoilerPillarR, spoilerWing}) do
    local weld = Instance.new("WeldConstraint")
    weld.Part0 = chassis
    weld.Part1 = part
    weld.Parent = chassis
end

-- Vehicle Seat
local seat = Instance.new("VehicleSeat")
seat.Name = "DriverSeat"
seat.Size = Vector3.new(3, 1, 3)
seat.CFrame = chassis.CFrame * CFrame.new(0, 1.5, 0)
seat.MaxSpeed = 0 -- Our custom VehicleController handles physics
seat.Torque = 0
seat.TurnSpeed = 0
seat.Parent = carModel

local seatWeld = Instance.new("WeldConstraint")
seatWeld.Part0 = chassis
seatWeld.Part1 = seat
seatWeld.Parent = chassis

-- 4 Chunky Cartoon Wheels
local wheelPositions = {
    {Name = "Wheel_FL", Offset = Vector3.new(-4.5, -0.6, -4)},
    {Name = "Wheel_FR", Offset = Vector3.new(4.5, -0.6, -4)},
    {Name = "Wheel_RL", Offset = Vector3.new(-4.5, -0.4, 4.5), Scale = 1.3},
    {Name = "Wheel_RR", Offset = Vector3.new(4.5, -0.4, 4.5), Scale = 1.3}
}

for _, wData in ipairs(wheelPositions) do
    local scale = wData.Scale or 1.0
    local wheel = Instance.new("Part")
    wheel.Name = wData.Name
    wheel.Shape = Enum.PartType.Cylinder
    wheel.Size = Vector3.new(2 * scale, 4 * scale, 4 * scale)
    wheel.CFrame = chassis.CFrame * CFrame.new(wData.Offset) * CFrame.Angles(0, 0, math.rad(90))
    wheel.Color = Color3.fromRGB(20, 20, 20)
    wheel.Material = Enum.Material.Rubber
    wheel.CanCollide = true
    wheel.Parent = carModel

    local weld = Instance.new("WeldConstraint")
    weld.Part0 = chassis
    weld.Part1 = wheel
    weld.Parent = chassis
end

-- Exhaust Pipes with Cartoon Particle Emitter
local exhaust = Instance.new("Part")
exhaust.Name = "Exhaust"
exhaust.Size = Vector3.new(1.2, 1.2, 2)
exhaust.CFrame = chassis.CFrame * CFrame.new(0, -0.2, 7)
exhaust.Color = Color3.fromRGB(40, 40, 40)
exhaust.Parent = carModel

local exhaustWeld = Instance.new("WeldConstraint")
exhaustWeld.Part0 = chassis
exhaustWeld.Part1 = exhaust
exhaustWeld.Parent = chassis

local smoke = Instance.new("ParticleEmitter")
smoke.Name = "ExhaustFlames"
smoke.Color = ColorSequence.new(Color3.fromRGB(255, 100, 20), Color3.fromRGB(255, 220, 0))
smoke.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)})
smoke.Rate = 25
smoke.Speed = NumberRange.new(5, 12)
smoke.SpreadAngle = Vector2.new(15, 15)
smoke.EmissionDirection = Enum.NormalId.Back
smoke.Parent = exhaust

-- Seat listener to assign driver attribute
seat:GetPropertyChangedSignal("Occupant"):Connect(function()
    local occupant = seat.Occupant
    if occupant then
        local player = Players:GetPlayerFromCharacter(occupant.Parent)
        if player then
            carModel:SetAttribute("DriverUserId", player.UserId)
        end
    else
        carModel:SetAttribute("DriverUserId", nil)
    end
end)

carModel.Parent = vehiclesFolder
print("🏎️ [Rumble Rides]: RR_Prototype01 successfully spawned on starting grid!")
