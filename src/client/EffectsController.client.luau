--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui") :: PlayerGui

local ApexShared = ReplicatedStorage:FindFirstChild("RumbleRides") or ReplicatedStorage:WaitForChild("ApexCoast")
local Remotes = ApexShared:WaitForChild("Remotes") :: Folder

local hitRemote = Remotes:FindFirstChild("RumbleHit") :: RemoteEvent?
local triggerBoostRemote = Remotes:FindFirstChild("TriggerBoost") :: RemoteEvent?
local raceFinishedRemote = Remotes:WaitForChild("RaceFinished") :: RemoteEvent
local powerUpEffectRemote = Remotes:FindFirstChild("PowerUpEffect") :: RemoteEvent?

-- Comic/Impact flash overlay
local flashGui = Instance.new("ScreenGui")
flashGui.Name = "ApexFlashOverlay"
flashGui.ResetOnSpawn = false
flashGui.Parent = PlayerGui

local flashFrame = Instance.new("Frame")
flashFrame.Size = UDim2.new(1, 0, 1, 0)
flashFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
flashFrame.BackgroundTransparency = 1
flashFrame.Parent = flashGui

-- Speed vignette overlay (Motorsport-style subtle darkening at high speed)
local vignetteGui = Instance.new("ScreenGui")
vignetteGui.Name = "ApexVignette"
vignetteGui.ResetOnSpawn = false
vignetteGui.IgnoreGuiInset = true
vignetteGui.Parent = PlayerGui

local vignetteFrame = Instance.new("Frame")
vignetteFrame.Size = UDim2.new(1, 0, 1, 0)
vignetteFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
vignetteFrame.BackgroundTransparency = 1
vignetteFrame.BorderSizePixel = 0
vignetteFrame.Parent = vignetteGui

local vignetteGrad = Instance.new("UIGradient")
vignetteGrad.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.3),
	NumberSequenceKeypoint.new(0.3, 1),
	NumberSequenceKeypoint.new(0.7, 1),
	NumberSequenceKeypoint.new(1, 0.3),
})
vignetteGrad.Rotation = 0
vignetteGrad.Parent = vignetteFrame

-- Dynamic FOV state
local baseFOV = 70
local currentFOV = 70
local targetFOV = 70

-- State tracking
local activeVehicleModel: Model? = nil
local vehicleRoot: BasePart? = nil
local isBoosting = false
local isDrifting = false
local driftEmitter: ParticleEmitter? = nil
local boostEmitter: ParticleEmitter? = nil
local shieldPart: Part? = nil

-- Find local player's vehicle
local function findVehicle()
	if activeVehicleModel and activeVehicleModel.Parent then return end
	activeVehicleModel = nil
	vehicleRoot = nil
	local char = LocalPlayer.Character
	if not char then return end
	local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then return end
	local world = Workspace:FindFirstChild("RumbleRidesWorld") or Workspace:FindFirstChild("ApexCoastWorld")
	if not world then return end
	local vehicles = world:FindFirstChild("Vehicles")
	if not vehicles then return end
	for _, v in ipairs(vehicles:GetChildren()) do
		if v:IsA("Model") and v:GetAttribute("DriverUserId") == LocalPlayer.UserId then
			activeVehicleModel = v
			vehicleRoot = v.PrimaryPart or v:FindFirstChild("Chassis") :: BasePart?
			break
		end
	end
end

-- Create drift smoke emitter
local function ensureDriftEmitter()
	if driftEmitter or not vehicleRoot then return end
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "DriftSmoke"
	emitter.Color = ColorSequence.new(Color3.fromRGB(200, 200, 200), Color3.fromRGB(150, 150, 160))
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(1, 4),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.3),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Lifetime = NumberRange.new(0.5, 1.0)
	emitter.Rate = 0
	emitter.Speed = NumberRange.new(2, 5)
	emitter.SpreadAngle = Vector2.new(30, 30)
	emitter.Parent = vehicleRoot
	driftEmitter = emitter
end

-- Create boost trail emitter
local function ensureBoostEmitter()
	if boostEmitter or not vehicleRoot then return end
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "BoostTrail"
	emitter.Color = ColorSequence.new(Color3.fromRGB(255, 100, 0), Color3.fromRGB(255, 220, 50))
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 2),
		NumberSequenceKeypoint.new(1, 0.5),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Lifetime = NumberRange.new(0.3, 0.6)
	emitter.Rate = 0
	emitter.Speed = NumberRange.new(8, 15)
	emitter.SpreadAngle = Vector2.new(10, 10)
	emitter.EmissionDirection = Enum.NormalId.Back
	emitter.Parent = vehicleRoot
	boostEmitter = emitter
end

-- Create explosion at position
local function createExplosion(position: Vector3)
	local explosionPart = Instance.new("Part")
	explosionPart.Size = Vector3.new(1, 1, 1)
	explosionPart.CFrame = CFrame.new(position)
	explosionPart.Transparency = 1
	explosionPart.Anchored = true
	explosionPart.CanCollide = false
	explosionPart.Parent = Workspace

	local emitter = Instance.new("ParticleEmitter")
	emitter.Color = ColorSequence.new(Color3.fromRGB(255, 200, 50), Color3.fromRGB(255, 50, 50))
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 3),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Lifetime = NumberRange.new(0.4, 0.8)
	emitter.Rate = 0
	emitter.Speed = NumberRange.new(10, 20)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Parent = explosionPart

	emitter:Emit(30)
	Debris:AddItem(explosionPart, 2)
end

-- Create confetti at finish
local function createConfetti()
	local char = LocalPlayer.Character
	if not char or not char.PrimaryPart then return end
	local position = char.PrimaryPart.Position

	local confettiPart = Instance.new("Part")
	confettiPart.Size = Vector3.new(1, 1, 1)
	confettiPart.CFrame = CFrame.new(position + Vector3.new(0, 10, 0))
	confettiPart.Transparency = 1
	confettiPart.Anchored = true
	confettiPart.CanCollide = false
	confettiPart.Parent = Workspace

	local emitter = Instance.new("ParticleEmitter")
	emitter.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 50, 50)),
		ColorSequenceKeypoint.new(0.25, Color3.fromRGB(50, 255, 50)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(50, 100, 255)),
		ColorSequenceKeypoint.new(0.75, Color3.fromRGB(255, 255, 50)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 50, 255)),
	})
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(1, 1.5),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Lifetime = NumberRange.new(2, 4)
	emitter.Rate = 0
	emitter.Speed = NumberRange.new(15, 30)
	emitter.SpreadAngle = Vector2.new(45, 45)
	emitter.Acceleration = Vector3.new(0, -20, 0)
	emitter.Parent = confettiPart

	emitter:Emit(100)
	Debris:AddItem(confettiPart, 6)
end

-- Create shield bubble around vehicle
local function createShield(vehicleRoot: BasePart)
	if shieldPart then shieldPart:Destroy() end
	shieldPart = Instance.new("Part")
	shieldPart.Name = "ShieldBubble"
	shieldPart.Shape = Enum.PartType.Ball
	shieldPart.Size = Vector3.new(14, 14, 14)
	shieldPart.CFrame = vehicleRoot.CFrame
	shieldPart.Material = Enum.Material.ForceField
	shieldPart.Color = Color3.fromRGB(100, 200, 255)
	shieldPart.Transparency = 0.6
	shieldPart.CanCollide = false
	shieldPart.Anchored = true
	shieldPart.Parent = vehicleRoot.Parent

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = vehicleRoot
	weld.Part1 = shieldPart
	weld.Parent = shieldPart
	shieldPart.Anchored = false
end

local function removeShield()
	if shieldPart then
		shieldPart:Destroy()
		shieldPart = nil
	end
end

local function playHitReaction()
    -- Comic flash
    flashFrame.BackgroundTransparency = LocalPlayer:GetAttribute("ImpactFlash") == false and 1 or 0.5
    local tween = TweenService:Create(flashFrame, TweenInfo.new(0.5), { BackgroundTransparency = 1 })
    tween:Play()

    -- Camera shake
    if Camera and not LocalPlayer:GetAttribute("ReducedMotion") then
        task.spawn(function()
            for _ = 1, 8 do
                local offset = Vector3.new(
                    (math.random() - 0.5) * 1.5,
                    (math.random() - 0.5) * 1.5,
                    0
                )
                Camera.CFrame = Camera.CFrame * CFrame.new(offset)
                task.wait(0.03)
            end
        end)
    end
end

if hitRemote then
    hitRemote.OnClientEvent:Connect(function(hitPosition: Vector3)
        local char = LocalPlayer.Character
        if char and char.PrimaryPart then
            local dist = (char.PrimaryPart.Position - hitPosition).Magnitude
            if dist < 25 then
                playHitReaction()
            end
        end
        createExplosion(hitPosition)
    end)
end

-- Boost effect
if triggerBoostRemote then
    triggerBoostRemote.OnClientEvent:Connect(function(_multiplier: number, _duration: number)
        isBoosting = true
        task.delay(_duration or 1.4, function()
            isBoosting = false
        end)
    end)
end

-- Power-up effects
if powerUpEffectRemote then
	powerUpEffectRemote.OnClientEvent:Connect(function(effectType: string, targetId: number, _duration: number)
		if effectType == "SPEED_BOOST" and targetId == LocalPlayer.UserId then
			isBoosting = true
			task.delay(_duration or 3.0, function()
				isBoosting = false
			end)
		elseif effectType == "SHIELD" and targetId == LocalPlayer.UserId then
			findVehicle()
			if vehicleRoot then
				createShield(vehicleRoot)
			end
		elseif effectType == "SHIELD_END" and targetId == LocalPlayer.UserId then
			removeShield()
		elseif effectType == "SHIELD_BREAK" then
			-- Find the target player's vehicle and create explosion
			local world = Workspace:FindFirstChild("RumbleRidesWorld")
			if world then
				local vehicles = world:FindFirstChild("Vehicles")
				if vehicles then
					for _, v in ipairs(vehicles:GetChildren()) do
						if v:IsA("Model") and v:GetAttribute("DriverUserId") == targetId then
							local vRoot = v.PrimaryPart or v:FindFirstChild("Chassis") :: BasePart?
							if vRoot then
								createExplosion(vRoot.Position)
							end
							break
						end
					end
				end
			end
		elseif effectType == "OIL_SLICK" then
			-- Oil slick visual at position (targetId is actually a position encoded as number, but we use the position from the server)
		end
	end)
end

-- Finish line celebration
raceFinishedRemote.OnClientEvent:Connect(function(results)
    if results.Rank == 1 or results.UserId == LocalPlayer.UserId then
        createConfetti()
    end
end)

-- Main effects loop - manage drift smoke, boost trails, FOV and vignette
RunService.RenderStepped:Connect(function()
    if LocalPlayer:GetAttribute("FrontendOpen") ~= false then return end

    findVehicle()
    if not activeVehicleModel or not vehicleRoot then return end

    -- Check if seated
    local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if not humanoid or not humanoid.SeatPart then return end

    -- Calculate current speed
    local currentSpeed = 0
    local char = LocalPlayer.Character
    if char then
        local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
        if root then
            local vel = root.AssemblyLinearVelocity
            currentSpeed = Vector3.new(vel.X, 0, vel.Z).Magnitude
        end
    end

    -- Dynamic FOV: widen at high speed for sense of velocity (GT-style)
    if not LocalPlayer:GetAttribute("ReducedMotion") then
        local speedRatio = math.clamp(currentSpeed / 100, 0, 1)
        targetFOV = baseFOV + speedRatio * 20 -- Up to 90 FOV at max speed
        if isBoosting then
            targetFOV = targetFOV + 5
        end
    else
        targetFOV = baseFOV
    end
    -- Smoothly interpolate FOV
    currentFOV = currentFOV + (targetFOV - currentFOV) * 0.08
    if Camera then
        Camera.FieldOfView = currentFOV
    end

    -- Speed vignette: subtle darkening at edges when fast
    if not LocalPlayer:GetAttribute("ReducedMotion") then
        local vignetteIntensity = math.clamp((currentSpeed - 40) / 80, 0, 1)
        if isBoosting then
            vignetteIntensity = math.min(vignetteIntensity + 0.3, 1)
        end
        vignetteFrame.BackgroundTransparency = 1 - (vignetteIntensity * 0.4)
    else
        vignetteFrame.BackgroundTransparency = 1
    end

    -- Check drift state (Space held while turning)
    local driftActive = false
    if char then
        local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
        if root then
            local vel = root.AssemblyLinearVelocity
            local speed = Vector3.new(vel.X, 0, vel.Z).Magnitude
            -- Detect drifting: high speed + significant lateral velocity
            local lateralVel = math.abs(vel.X * vehicleRoot.CFrame.LookVector.X + vel.Z * vehicleRoot.CFrame.LookVector.Z)
            local totalHorizontal = Vector3.new(vel.X, 0, vel.Z).Magnitude
            if speed > 20 and totalHorizontal > 15 then
                -- Check if drift key is held by checking the VehicleController's state
                -- We can check if the player is pressing Space via UserInputService
                local UIS = game:GetService("UserInputService")
                if UIS:IsKeyDown(Enum.KeyCode.Space) then
                    driftActive = true
                end
            end
        end
    end

    -- Manage drift smoke
    ensureDriftEmitter()
    if driftEmitter then
        if driftActive and not LocalPlayer:GetAttribute("ReducedMotion") then
            driftEmitter.Rate = 40
        else
            driftEmitter.Rate = 0
        end
    end

    -- Manage boost trail
    ensureBoostEmitter()
    if boostEmitter then
        if isBoosting and not LocalPlayer:GetAttribute("ReducedMotion") then
            boostEmitter.Rate = 50
        else
            boostEmitter.Rate = 0
        end
    end
end)

print("🏎️ [Apex Coast] Effects Controller active!")

