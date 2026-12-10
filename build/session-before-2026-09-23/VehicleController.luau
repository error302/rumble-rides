--!strict
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local RumbleRidesShared = ReplicatedStorage:WaitForChild("RumbleRides")
local VehicleStats = require(RumbleRidesShared:WaitForChild("VehicleStats") :: any)
local Remotes = RumbleRidesShared:WaitForChild("Remotes") :: Folder

local triggerBoostRemote = Remotes:WaitForChild("TriggerBoost") :: RemoteEvent
local usePowerUpRemote = Remotes:WaitForChild("UsePowerUp") :: RemoteEvent

-- Tuning stats for the prototype
local tuning = VehicleStats.RR_Prototype01

-- Driving state variables
local throttle = 0
local steer = 0
local isDrifting = false
local currentSpeed = 0
local boostMultiplier = 1.0
local boostExpires = 0
local baseFOV = Camera and Camera.FieldOfView or 70
local activeVehicleModel: Model? = nil
local vehicleRoot: BasePart? = nil

-- Physics forces
local linearVelocity: LinearVelocity? = nil
local alignOrientation: AlignOrientation? = nil
local groundFilter = RaycastParams.new()
groundFilter.FilterType = Enum.RaycastFilterType.Exclude
groundFilter.RespectCanCollide = true
local held: { [string]: boolean } = {}
local analogSteer = 0

local function updateControls(actionName: string, inputState: Enum.UserInputState, inputObject: InputObject)
    if LocalPlayer:GetAttribute("FrontendOpen") ~= false then return Enum.ContextActionResult.Pass end
    if UserInputService:GetFocusedTextBox() then return Enum.ContextActionResult.Pass end
    if actionName == "SteerAxis" then
        analogSteer = inputState == Enum.UserInputState.Cancel and 0 or -inputObject.Position.X
        if math.abs(analogSteer) < 0.15 then analogSteer = 0 end
    end
    if inputState == Enum.UserInputState.Begin then
        held[actionName] = true
        if actionName == "UseItem" and activeVehicleModel then usePowerUpRemote:FireServer() end
    elseif inputState == Enum.UserInputState.End or inputState == Enum.UserInputState.Cancel then
        held[actionName] = nil
    end
    throttle = (held.ThrottleForward and 1 or 0) - (held.ThrottleBackward and 1 or 0)
    steer = (held.SteerLeft and 1 or 0) - (held.SteerRight and 1 or 0)
    if steer == 0 then steer = analogSteer end
    isDrifting = held.Drift == true
    if activeVehicleModel then return Enum.ContextActionResult.Sink end
    return Enum.ContextActionResult.Pass
end

-- Bind inputs
local controlsBound = false
local function bindDrivingControls()
if controlsBound or LocalPlayer:GetAttribute("FrontendOpen") ~= false then return end
controlsBound = true
ContextActionService:BindActionAtPriority("ThrottleForward", updateControls, true, 3000, Enum.KeyCode.W, Enum.KeyCode.Up, Enum.KeyCode.ButtonR2)
ContextActionService:BindActionAtPriority("ThrottleBackward", updateControls, true, 3000, Enum.KeyCode.S, Enum.KeyCode.Down, Enum.KeyCode.ButtonL2)
ContextActionService:BindActionAtPriority("SteerLeft", updateControls, true, 3000, Enum.KeyCode.A, Enum.KeyCode.Left)
ContextActionService:BindActionAtPriority("SteerRight", updateControls, true, 3000, Enum.KeyCode.D, Enum.KeyCode.Right)
ContextActionService:BindActionAtPriority("SteerAxis", updateControls, false, 3000, Enum.KeyCode.Thumbstick1)
ContextActionService:BindActionAtPriority("Drift", updateControls, true, 3000, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
ContextActionService:BindActionAtPriority("UseItem", updateControls, true, 3000, Enum.KeyCode.E, Enum.KeyCode.ButtonX)
for name, spec in pairs({
    ThrottleForward = {"GO", -75, -180}, ThrottleBackward = {"BRAKE", -75, -100},
    SteerLeft = {"LEFT", -255, -100}, SteerRight = {"RIGHT", -175, -100},
    Drift = {"DRIFT", -175, -180}, UseItem = {"ITEM", -255, -180},
}) do
    ContextActionService:SetTitle(name, spec[1])
    ContextActionService:SetPosition(name, UDim2.new(1, spec[2], 1, spec[3]))
end
end
LocalPlayer:GetAttributeChangedSignal("FrontendOpen"):Connect(bindDrivingControls)
bindDrivingControls()
UserInputService.WindowFocusReleased:Connect(function()
    table.clear(held)
    throttle, steer, analogSteer, isDrifting = 0, 0, 0, false
end)

-- Boost Pad response
triggerBoostRemote.OnClientEvent:Connect(function(multiplier: number, duration: number)
    boostMultiplier = math.max(boostMultiplier, multiplier)
    boostExpires = math.max(boostExpires, os.clock() + duration)
end)

-- Main driving physics simulation loop
RunService.RenderStepped:Connect(function(dt: number)
    if LocalPlayer:GetAttribute("FrontendOpen") ~= false then
        currentSpeed = 0
        return
    end
    -- Locate player's vehicle
    if not activeVehicleModel or not activeVehicleModel.Parent then
        activeVehicleModel = nil
        vehicleRoot = nil
        currentSpeed = 0
        local char = LocalPlayer.Character
        if char then
            local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
            if root then
                -- Check if character is seated or near a vehicle
                local world = Workspace:FindFirstChild("RumbleRidesWorld")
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
        if Camera then Camera.CameraType = Enum.CameraType.Custom end
        return
    end
    if vehicleRoot.Anchored then currentSpeed = 0; return end
    if os.clock() >= boostExpires then boostMultiplier = 1 end
    if Camera then
        Camera.CameraType = Enum.CameraType.Scriptable
        Camera.FieldOfView = baseFOV + (boostMultiplier > 1 and not LocalPlayer:GetAttribute("ReducedMotion") and 15 or 0)
    end

    -- Acceleration & speed calculation
    local targetSpeed = 0
    if throttle > 0 then
        targetSpeed = tuning.TopSpeed * boostMultiplier
    elseif throttle < 0 then
        targetSpeed = -tuning.ReverseSpeed
    end

    local accelRate = (throttle ~= 0) and tuning.Acceleration or tuning.BrakeDeceleration
    currentSpeed = math.clamp(
        currentSpeed + (targetSpeed - currentSpeed) * math.min(dt * accelRate * 0.1, 1),
        -tuning.ReverseSpeed,
        tuning.TopSpeed * boostMultiplier
    )

    -- Steering angle
    local steerMultiplier = isDrifting and tuning.DriftSteerMultiplier or 1.0
    local yawDelta = steer * tuning.SteerSpeed * steerMultiplier * dt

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
    local rightVel = newCF.RightVector * (isDrifting and (steer * -15) or 0)
    -- Preserve gravity and ramp momentum instead of resetting vertical speed each frame.
    local horizontal = forwardVel + rightVel
    local vertical = vehicleRoot.AssemblyLinearVelocity.Y
    if ground then vertical = forwardVel.Y - 2 end
    vehicleRoot.AssemblyLinearVelocity = Vector3.new(horizontal.X, vertical, horizontal.Z)
    vehicleRoot.AssemblyAngularVelocity = Vector3.zero
    vehicleRoot.CFrame = newCF

    -- Smooth racing chase camera
    if Camera then
        local camOffset = CFrame.new(0, 6, 16)
        local targetCamCF = newCF * camOffset
        Camera.CFrame = Camera.CFrame:Lerp(CFrame.lookAt(targetCamCF.Position, vehicleRoot.Position + Vector3.new(0, 2, 0)), math.min(dt * 10, 1))
    end
end)

print("🏎️ Rumble Rides Vehicle Controller loaded!")

