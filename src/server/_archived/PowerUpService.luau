--!strict
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local RumbleRidesShared = ReplicatedStorage:WaitForChild("RumbleRides")
local Config = require(RumbleRidesShared:WaitForChild("Config") :: any)
local PowerUpTypes = require(RumbleRidesShared:WaitForChild("PowerUpTypes") :: any)

local PowerUpService = {}

local heldPowerUps: { [Player]: string } = {}
local crateCooldowns: { [Instance]: boolean } = {}

function PowerUpService.Init(remotesFolder: Folder)
    local usePowerUpRemote = remotesFolder:WaitForChild("UsePowerUp") :: RemoteEvent
    local powerUpAwardedRemote = remotesFolder:WaitForChild("PowerUpAwarded") :: RemoteEvent
    local hitEffectRemote = remotesFolder:WaitForChild("RumbleHit") :: RemoteEvent

    usePowerUpRemote.OnServerEvent:Connect(function(player: Player)
        local itemId = heldPowerUps[player]
        if not itemId then return end

        heldPowerUps[player] = nil
        powerUpAwardedRemote:FireClient(player, nil) -- Clear UI slot

        if itemId == "RUMBLE_ROCKET" then
            PowerUpService.FireRocket(player, hitEffectRemote)
        end
    end)

    Players.PlayerRemoving:Connect(function(player)
        heldPowerUps[player] = nil
    end)
end

function PowerUpService.GiveRandomPowerUp(player: Player, remotesFolder: Folder)
    if heldPowerUps[player] then
        return -- Already holding an item
    end

    -- For V0.1, always award the Rumble Rocket
    local chosenItem = "RUMBLE_ROCKET"
    heldPowerUps[player] = chosenItem

    local powerUpAwardedRemote = remotesFolder:FindFirstChild("PowerUpAwarded") :: RemoteEvent?
    if powerUpAwardedRemote then
        powerUpAwardedRemote:FireClient(player, chosenItem)
    end
end

function PowerUpService.HandleCrateTouch(crate: Instance, hitPart: BasePart, remotesFolder: Folder)
    if crateCooldowns[crate] then return end

    local character = hitPart:FindFirstAncestorOfClass("Model")
    if not character then return end

    local player = Players:GetPlayerFromCharacter(character)
    if not player then
        -- Also check if hitPart belongs to a vehicle model driven by player
        local vehicle = hitPart:FindFirstAncestorOfClass("Model")
        if vehicle and vehicle:GetAttribute("DriverUserId") then
            player = Players:GetPlayerByUserId(vehicle:GetAttribute("DriverUserId") :: number)
        end
    end

    if not player or heldPowerUps[player] then return end

    -- Trigger pickup cooldown
    crateCooldowns[crate] = true
    local originalTransparency = (crate:IsA("BasePart") and crate.Transparency) or 0
    
    if crate:IsA("BasePart") then
        crate.Transparency = 1
    end
    for _, child in ipairs(crate:GetChildren()) do
        if child:IsA("BasePart") then child.Transparency = 1 end
    end

    PowerUpService.GiveRandomPowerUp(player, remotesFolder)

    task.delay(Config.CRATE_RESPAWN_TIME, function()
        crateCooldowns[crate] = false
        if crate:IsA("BasePart") then
            crate.Transparency = originalTransparency
        end
        for _, child in ipairs(crate:GetChildren()) do
            if child:IsA("BasePart") then child.Transparency = originalTransparency end
        end
    end)
end

function PowerUpService.FireRocket(shooter: Player, hitEffectRemote: RemoteEvent)
    local char = shooter.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
    if not root then return end

    local rocket = Instance.new("Part")
    rocket.Name = "RumbleRocket"
    rocket.Size = Vector3.new(2, 2, 5)
    rocket.Material = Enum.Material.Neon
    rocket.Color = Color3.fromRGB(255, 60, 60)
    rocket.CanCollide = false
    rocket.CFrame = root.CFrame * CFrame.new(0, 2, -6)
    rocket.Parent = Workspace

    local forwardDir = root.CFrame.LookVector
    local speed = PowerUpTypes.RUMBLE_ROCKET.Speed or 150

    local bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.MaxForce = Vector3.new(1e6, 1e6, 1e6)
    bodyVelocity.Velocity = forwardDir * speed
    bodyVelocity.Parent = rocket

    local hasHit = false
    local touchConn: RBXScriptConnection?
    touchConn = rocket.Touched:Connect(function(hit)
        if hasHit then return end
        local hitModel = hit:FindFirstAncestorOfClass("Model")
        if not hitModel or hitModel == char then return end

        local targetPlayer = Players:GetPlayerFromCharacter(hitModel)
        if not targetPlayer and hitModel:GetAttribute("DriverUserId") then
            targetPlayer = Players:GetPlayerByUserId(hitModel:GetAttribute("DriverUserId") :: number)
        end

        if targetPlayer and targetPlayer ~= shooter then
            hasHit = true
            if touchConn then touchConn:Disconnect() end

            -- Comical spin effect on target
            local targetRoot = hitModel:FindFirstChild("HumanoidRootPart") or hitModel.PrimaryPart
            if targetRoot and targetRoot:IsA("BasePart") then
                local spinAngular = Instance.new("BodyAngularVelocity")
                spinAngular.MaxTorque = Vector3.new(0, 1e6, 0)
                spinAngular.AngularVelocity = Vector3.new(0, 25, 0)
                spinAngular.Parent = targetRoot
                Debris:AddItem(spinAngular, 1.2)
            end

            hitEffectRemote:FireAllClients(targetRoot and targetRoot.Position or rocket.Position)
            rocket:Destroy()
        end
    end)

    Debris:AddItem(rocket, 4)
end

return PowerUpService
