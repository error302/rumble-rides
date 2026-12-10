--!strict
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local ApexShared = ReplicatedStorage:FindFirstChild("RumbleRides") or ReplicatedStorage:WaitForChild("ApexCoast")
local VehicleStats = require(ApexShared:WaitForChild("VehicleStats") :: any)
local Remotes = ApexShared:WaitForChild("Remotes") :: Folder

local triggerBoostRemote = Remotes:FindFirstChild("TriggerBoost") :: RemoteEvent?
local usePowerUpRemote = Remotes:FindFirstChild("UsePowerUp") :: RemoteEvent?

-- Tuning stats for the active vehicle
local CareerRules=require(ApexShared:WaitForChild("CareerRules"))
local baseTuning = VehicleStats.KSW_K1 or VehicleStats.RR_Prototype01
local tuning = CareerRules.tuning(baseTuning,LocalPlayer:GetAttribute("EngineLevel"))
LocalPlayer:GetAttributeChangedSignal("EngineLevel"):Connect(function()
    tuning=CareerRules.tuning(baseTuning,LocalPlayer:GetAttribute("EngineLevel"))
end)

-- Driving state variables
local throttle = 0
local steer = 0
local isDrifting = false
local currentSpeed = 0
local boostMultiplier = 1.0
local boostExpires = 0
local Presentation = require(ApexShared:WaitForChild("SessionPresentation"))
local cameraActive = false
local previousCameraMode = ""
local cameraFilter = RaycastParams.new()
cameraFilter.FilterType = Enum.RaycastFilterType.Exclude
cameraFilter.RespectCanCollide = true
local activeVehicleModel: Model? = nil
local vehicleRoot: BasePart? = nil

-- Physics forces
local linearVelocity: LinearVelocity? = nil
local alignOrientation: AlignOrientation? = nil
local groundFilter = RaycastParams.new()
groundFilter.FilterType = Enum.RaycastFilterType.Exclude
groundFilter.RespectCanCollide = true
local Input = require(ApexShared:WaitForChild("DrivingInput"))
local inputs = Input.new()
local function refreshInput() throttle,steer,isDrifting=inputs:read() end
local function clearInput() inputs:clear();refreshInput() end
local function inputAllowed()
    return LocalPlayer:GetAttribute("FrontendOpen")==false and not UserInputService:GetFocusedTextBox()
end
local function updateControls(actionName: string, inputState: Enum.UserInputState, inputObject: InputObject)
    local released=inputState==Enum.UserInputState.End or inputState==Enum.UserInputState.Cancel
    if not inputAllowed() then clearInput();return Enum.ContextActionResult.Pass end
    if actionName=="SteerAxis" then
        inputs:axisValue(released and 0 or -inputObject.Position.X)
    else
        local trigger=inputObject.KeyCode==Enum.KeyCode.ButtonR2 or inputObject.KeyCode==Enum.KeyCode.ButtonL2
        local value=released and 0 or (trigger and inputObject.Position.Z or 1)
        inputs:set(actionName,inputObject.KeyCode,value)
        if actionName=="UseItem" and inputState==Enum.UserInputState.Begin and activeVehicleModel and usePowerUpRemote then
            usePowerUpRemote:FireServer()
        end
    end
    refreshInput()
    return activeVehicleModel and Enum.ContextActionResult.Sink or Enum.ContextActionResult.Pass
end

-- Bind inputs
local controlsBound = false
local function bindDrivingControls()
if controlsBound or LocalPlayer:GetAttribute("FrontendOpen") ~= false then return end
controlsBound = true
ContextActionService:BindActionAtPriority("ThrottleForward", updateControls, false, 3000, Enum.KeyCode.W, Enum.KeyCode.Up, Enum.KeyCode.ButtonR2)
ContextActionService:BindActionAtPriority("ThrottleBackward", updateControls, false, 3000, Enum.KeyCode.S, Enum.KeyCode.Down, Enum.KeyCode.ButtonL2)
ContextActionService:BindActionAtPriority("SteerLeft", updateControls, false, 3000, Enum.KeyCode.A, Enum.KeyCode.Left)
ContextActionService:BindActionAtPriority("SteerRight", updateControls, false, 3000, Enum.KeyCode.D, Enum.KeyCode.Right)
ContextActionService:BindActionAtPriority("SteerAxis", updateControls, false, 3000, Enum.KeyCode.Thumbstick1)
ContextActionService:BindActionAtPriority("Drift", updateControls, false, 3000, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
ContextActionService:BindActionAtPriority("UseItem", updateControls, false, 3000, Enum.KeyCode.E, Enum.KeyCode.ButtonX)
local cameraModes = {"CHASE", "WIDE", "COCKPIT", "BUMPER"}
local currentCameraIndex = 1
local function cycleCameraAction(actionName: string, inputState: Enum.UserInputState)
    if not inputAllowed() then return Enum.ContextActionResult.Pass end
    if inputState == Enum.UserInputState.Begin then
        currentCameraIndex = (currentCameraIndex % #cameraModes) + 1
        local newMode = cameraModes[currentCameraIndex]
        LocalPlayer:SetAttribute("RaceCameraMode", newMode)
        return Enum.ContextActionResult.Sink
    end
    return Enum.ContextActionResult.Pass
end
ContextActionService:BindActionAtPriority("CycleCamera", cycleCameraAction, false, 3000, Enum.KeyCode.C, Enum.KeyCode.ButtonY)
-- Mobile touch controls are cleanly integrated into RaceHUD dock to eliminate screen clutter.
if UserInputService.TouchEnabled then
    task.spawn(function()
        local hud = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("RumbleRidesHUD", 10)
        if not hud then return end
        local dock = hud:WaitForChild("Root"):WaitForChild("MobileTouchDock", 10)
        if not dock then return end
        
        local function bindTouch(btnName: string, action: string)
            local btn=dock:FindFirstChild(btnName)
            if not btn then return end
            btn.InputBegan:Connect(function(input)
                if input.UserInputType~=Enum.UserInputType.Touch or not inputAllowed() then return end
                inputs:set(action,input,1);refreshInput()
                if action=="UseItem" and activeVehicleModel and usePowerUpRemote then usePowerUpRemote:FireServer() end
            end)
        end
        local cameraButton=dock:FindFirstChild("TouchCamera")
        if cameraButton then cameraButton.Activated:Connect(function()
            cycleCameraAction("CycleCamera",Enum.UserInputState.Begin)
        end) end
        bindTouch("TouchLeft", "SteerLeft")
        bindTouch("TouchRight", "SteerRight")
        bindTouch("TouchGas", "ThrottleForward")
        bindTouch("TouchBrake", "ThrottleBackward")
        bindTouch("TouchDrift", "Drift")
        bindTouch("TouchItem", "UseItem")
    end)
end
-- CAS owns driving input; default walking/jump touch controls would overlap it.
task.spawn(function()
    local module = LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")
    require(module):GetControls():Disable()
end)
end
LocalPlayer:GetAttributeChangedSignal("FrontendOpen"):Connect(bindDrivingControls)
bindDrivingControls()
-- Release globally so lifting a finger outside its original button cannot stick a pedal.
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.Touch then inputs:release(input);refreshInput() end
end)
UserInputService.WindowFocusReleased:Connect(clearInput)
UserInputService.TextBoxFocused:Connect(clearInput)
UserInputService.GamepadDisconnected:Connect(clearInput)
LocalPlayer:GetAttributeChangedSignal("FrontendOpen"):Connect(clearInput)
LocalPlayer.CharacterRemoving:Connect(clearInput)

-- Boost Pad response
if triggerBoostRemote then
    triggerBoostRemote.OnClientEvent:Connect(function(multiplier: number, duration: number)
        boostMultiplier = math.max(boostMultiplier, multiplier)
        boostExpires = math.max(boostExpires, os.clock() + duration)
    end)
end

-- Main driving physics simulation loop
RunService.RenderStepped:Connect(function(dt: number)
    if LocalPlayer:GetAttribute("FrontendOpen") ~= false then
        currentSpeed = 0
        return
    end
    -- Locate player's vehicle
    -- During replacement the old car may linger on the client. The actual
    -- occupied seat is authoritative for choosing which owned car to drive.
    local characterHumanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    local occupiedSeat = characterHumanoid and characterHumanoid.SeatPart
    local seatedModel = occupiedSeat and occupiedSeat:FindFirstAncestorOfClass("Model")
    if seatedModel and seatedModel:GetAttribute("DriverUserId") == LocalPlayer.UserId and seatedModel ~= activeVehicleModel then
        activeVehicleModel = seatedModel
        vehicleRoot = seatedModel.PrimaryPart or seatedModel:FindFirstChild("Chassis") :: BasePart?
        currentSpeed = 0
        cameraActive = false
    end
    -- A model can replicate before its PrimaryPart/chassis. Retry until both
    -- exist; otherwise the first incomplete frame permanently disables driving.
    if not activeVehicleModel or not activeVehicleModel.Parent or not vehicleRoot or not vehicleRoot.Parent then
        activeVehicleModel = nil
        vehicleRoot = nil
        currentSpeed = 0
        local char = LocalPlayer.Character
        if char then
            local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
            if root then
                -- Check if character is seated or near a vehicle
                local world = Workspace:FindFirstChild("RumbleRidesWorld") or Workspace:FindFirstChild("ApexCoastWorld")
                if world then
                    local vehicles = world:FindFirstChild("Vehicles")
                    if vehicles then
                        for _, v in ipairs(vehicles:GetChildren()) do
                            if v:IsA("Model") and v:GetAttribute("DriverUserId") == LocalPlayer.UserId then
                                activeVehicleModel = v
                                vehicleRoot = v.PrimaryPart or v:FindFirstChild("Chassis") :: BasePart?
                                break
                            end
                        end
                    end
                end
            end
        end
    end

    if not activeVehicleModel or not vehicleRoot then return end
    local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if not humanoid or not humanoid.SeatPart or not humanoid.SeatPart:IsDescendantOf(activeVehicleModel) then
        currentSpeed = 0
        if Camera and cameraActive then Camera.CameraType = Enum.CameraType.Custom; Camera.FieldOfView = 70; cameraActive = false end
        return
    end
    Camera = Workspace.CurrentCamera
    if vehicleRoot.Anchored then currentSpeed = 0 end
    if os.clock() >= boostExpires then boostMultiplier = 1 end
    if Camera then
        Camera.CameraType = Enum.CameraType.Scriptable
        local velocity = vehicleRoot.AssemblyLinearVelocity
        local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
        Camera.FieldOfView = Presentation.smooth(Camera.FieldOfView, Presentation.targetFov(speed, boostMultiplier > 1, LocalPlayer:GetAttribute("ReducedMotion")), dt)
    end

    if not vehicleRoot.Anchored then
    -- Acceleration & speed calculation
    local targetSpeed = 0
    if throttle > 0 then
        targetSpeed = tuning.TopSpeed * boostMultiplier * throttle
    elseif throttle < 0 then
        targetSpeed = tuning.ReverseSpeed * throttle
    end

    local braking = throttle * currentSpeed < 0
    local accelRate = (braking or throttle == 0) and tuning.BrakeDeceleration or tuning.Acceleration
    currentSpeed = math.clamp(
        currentSpeed + (targetSpeed - currentSpeed) * (1 - math.exp(-dt * accelRate * 0.1)),
        -tuning.ReverseSpeed,
        tuning.TopSpeed * boostMultiplier
    )

    -- Steering angle
    local steerMultiplier = isDrifting and tuning.DriftSteerMultiplier or 1.0
    -- Reduce stationary rotation and high-speed steering sensitivity; reverse steering follows travel direction.
    local speedRatio = math.clamp(math.abs(currentSpeed) / math.max(tuning.TopSpeed, 1), 0, 1)
    local steeringAuthority = math.clamp(math.abs(currentSpeed) / 8, 0, 1) * (1 - 0.45 * speedRatio)
    local yawDelta = steer * tuning.SteerSpeed * steerMultiplier * steeringAuthority * math.sign(currentSpeed) * dt

    -- Apply CFrame orientation & velocity
    local currentCF = vehicleRoot.CFrame
    groundFilter.FilterDescendantsInstances = {activeVehicleModel}
    local ground = Workspace:Raycast(vehicleRoot.Position, Vector3.new(0, -7, 0), groundFilter)
    local up = ground and ground.Normal or Vector3.yAxis
    if up.Y < 0.5 then up = Vector3.yAxis end
    local heading = Vector3.new(currentCF.LookVector.X, 0, currentCF.LookVector.Z)
    if heading.Magnitude < 0.01 then heading = Vector3.new(0, 0, -1) end
    heading = CFrame.Angles(0, yawDelta, 0):VectorToWorldSpace(heading.Unit)
    local tangent = (heading - up * heading:Dot(up)).Unit
    local upright = CFrame.lookAt(vehicleRoot.Position, vehicleRoot.Position + tangent, up)
    local newCF = currentCF:Lerp(upright, math.min(dt * 18, 1))
    
    -- Velocity forward with lateral drift slip
    local forwardVel = tangent * currentSpeed
    local rightVel = newCF.RightVector * (isDrifting and (steer * -15 * math.clamp(math.abs(currentSpeed) / 30, 0, 1)) or 0)
    -- Preserve gravity and ramp momentum instead of resetting vertical speed each frame.
    local horizontal = forwardVel + rightVel
    local vertical = vehicleRoot.AssemblyLinearVelocity.Y
    if ground then vertical = forwardVel.Y - 2 end
    vehicleRoot.AssemblyLinearVelocity = Vector3.new(horizontal.X, vertical, horizontal.Z)
    vehicleRoot.AssemblyAngularVelocity = Vector3.zero
    vehicleRoot.CFrame = newCF

    end -- Frozen grid cars still receive a chase view.
    if Camera then
        local cf = vehicleRoot.CFrame
        local mode = LocalPlayer:GetAttribute("RaceCameraMode") or "CHASE"
        local height = mode == "LOW" and 3.2 or mode == "WIDE" and 10 or 7
        local distance = mode == "WIDE" and 36 or mode == "LOW" and 22 or 28
        local heading = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
        if heading.Magnitude < .01 then heading = Vector3.new(0,0,-1) end
        heading = heading.Unit
        local focus = vehicleRoot.Position + Vector3.new(0,2,0)
        local wanted = focus - heading * distance + Vector3.new(0,height,0)
        cameraFilter.FilterDescendantsInstances = {activeVehicleModel, LocalPlayer.Character}
        local hit = Workspace:Raycast(focus, wanted-focus, cameraFilter)
        if hit then wanted = hit.Position + hit.Normal * .8 end
        local target = CFrame.lookAt(wanted, focus + heading*5)
        if mode == "COCKPIT" then
            -- First-person cockpit view matching Reference Board 1
            local seat = activeVehicleModel:FindFirstChildWhichIsA("VehicleSeat", true)
            local basePos = seat and seat.Position or (vehicleRoot.Position + cf.UpVector * 1.8 - cf.RightVector * 0.7)
            local eyePos = basePos + cf.UpVector * 1.2 + cf.LookVector * 0.3
            local lookTarget = eyePos + heading * 50 + cf.UpVector * 0.2 + (cf.RightVector * steer * 2)
            wanted = eyePos
            target = CFrame.lookAt(eyePos, lookTarget, cf.UpVector)
        elseif mode == "BUMPER" then
            -- Forward road view beyond chassis nose
            local nose = vehicleRoot.Position + cf.LookVector * (vehicleRoot.Size.Z * .5 + 1.2)
            local surface = Workspace:Raycast(nose + Vector3.yAxis * 6, Vector3.yAxis * -18, cameraFilter)
            local eyeY = surface and surface.Position.Y + 2.6 or nose.Y
            wanted = Vector3.new(nose.X, eyeY, nose.Z)
            target = CFrame.lookAt(wanted, wanted + heading * 70 + Vector3.yAxis * .8)
        end
        Camera.CFrame = cameraActive and previousCameraMode == mode and mode ~= "BUMPER"
            and Camera.CFrame:Lerp(target, 1-math.exp(-10*dt)) or target
        Camera.Focus = CFrame.new(focus)
        cameraActive = true
        previousCameraMode = mode
    end
end)

print("🏎️ Rumble Rides Vehicle Controller loaded!")
