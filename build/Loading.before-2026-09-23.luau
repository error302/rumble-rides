--!strict
-- Runs from ReplicatedFirst, before the normal client scripts.
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "RumbleLoading", true, false, 100
gui.Parent = player:WaitForChild("PlayerGui")
ReplicatedFirst:RemoveDefaultLoadingScreen()
player:SetAttribute("BootLoading", true)
local root = Instance.new("Frame")
root.Name, root.Size, root.BackgroundColor3, root.BorderSizePixel = "Backdrop", UDim2.fromScale(1, 1), Color3.fromRGB(19, 31, 43), 0
root.Parent = gui
root.Active = true
local panel = Instance.new("CanvasGroup")
panel.Name, panel.Size, panel.AnchorPoint, panel.Position = "Content", UDim2.fromOffset(760, 500), Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
panel.BackgroundTransparency, panel.Parent = 1, root
local scaling = Instance.new("UIScale")
scaling.Parent = panel
local function text(name, value, y, size, color)
    local t = Instance.new("TextLabel")
    t.Name, t.Text, t.BackgroundTransparency = name, value, 1
    t.Position, t.Size = UDim2.fromOffset(0, y), UDim2.fromOffset(760, size + 28)
    t.Font, t.TextSize, t.TextColor3 = Enum.Font.FredokaOne, size, color
    t.Parent = panel
    return t
end
local yellow, white = Color3.fromRGB(255, 204, 52), Color3.fromRGB(242, 248, 247)
text("Rumble", "RUMBLE", 30, 86, white)
text("Rides", "RIDES", 109, 104, yellow)
local sub = text("Subtitle", "Your next rivalry starts here.", 255, 20, white)
sub.Font = Enum.Font.GothamMedium
local bar = Instance.new("Frame")
bar.Name, bar.Size, bar.Position = "ProgressTrack", UDim2.fromOffset(430, 7), UDim2.fromOffset(165, 334)
bar.BackgroundColor3, bar.BorderSizePixel, bar.Parent = Color3.fromRGB(49, 69, 84), 0, panel
local fill = Instance.new("Frame")
fill.Name, fill.Size, fill.BackgroundColor3, fill.BorderSizePixel, fill.Parent = "Progress", UDim2.fromScale(0, 1), yellow, 0, bar
local status = text("Status", "Connecting to the circuit", 354, 16, Color3.fromRGB(179, 205, 216))
status.Font = Enum.Font.GothamMedium
local retry = Instance.new("TextButton")
retry.Name, retry.Text, retry.Visible = "RetryButton", "Try again", false
retry.Position, retry.Size = UDim2.fromOffset(280, 420), UDim2.fromOffset(200, 48)
retry.Font, retry.TextSize, retry.TextColor3 = Enum.Font.GothamBold, 18, root.BackgroundColor3
retry.BackgroundColor3, retry.Parent = yellow, panel
local conn = RunService.RenderStepped:Connect(function()
    local cam = workspace.CurrentCamera
    if cam then
        local narrow = cam.ViewportSize.X < cam.ViewportSize.Y
        local width = narrow and 380 or 760
        panel.Size = UDim2.fromOffset(width, 500)
        scaling.Scale = math.min(1, cam.ViewportSize.X / (width + 40), cam.ViewportSize.Y / 560)
        for _, label in ipairs(panel:GetChildren()) do
            if label:IsA("TextLabel") then label.Size = UDim2.new(0, width, 0, label.Size.Y.Offset) end
        end
        panel.Rumble.TextSize, panel.Rides.TextSize = narrow and 58 or 86, narrow and 82 or 104
        sub.TextSize, status.TextSize = narrow and 17 or 20, narrow and 14 or 16
        status.TextWrapped = true
        bar.Size, bar.Position = UDim2.fromOffset(narrow and 320 or 430, 7), UDim2.fromOffset(narrow and 30 or 165, 334)
        retry.Position = UDim2.fromOffset((width - 200) / 2, 420)
    end
end)
local running = false
local function awaitCondition(predicate, seconds)
    local deadline = os.clock() + seconds
    repeat
        if predicate() then return true end
        task.wait(0.05)
    until os.clock() >= deadline
    return false
end
local function load()
    if running then return end
    running, retry.Visible = true, false
    fill.Size = UDim2.fromScale(0, 1)
    local steps = {
        {"Connecting to the circuit", function() return game:IsLoaded() end},
        {"Preparing race services", function()
            local shared = RS:FindFirstChild("RumbleRides")
            local remotes = shared and shared:FindFirstChild("Remotes")
            return remotes and remotes:FindFirstChild("JoinRace") and remotes:FindFirstChild("JoinStatus")
        end},
        {"Finding the starting grid", function() return workspace:FindFirstChild("RumbleRidesWorld") ~= nil end},
        {"Opening the main menu", function() return player:GetAttribute("FrontendReady") == true end},
    }
    for i, step in ipairs(steps) do
        status.Text = step[1]
        if not awaitCondition(step[2], 20) then
            status.Text = "Still waiting: " .. string.lower(step[1]) .. "."
            retry.Visible, running = true, false
            return
        end
        TweenService:Create(fill, TweenInfo.new(0.18), {Size = UDim2.fromScale(i / #steps, 1)}):Play()
    end
    status.Text = "Ready to rumble"
    task.wait(0.25)
    TweenService:Create(panel, TweenInfo.new(0.3), {GroupTransparency = 1}):Play()
    local fade = TweenService:Create(root, TweenInfo.new(0.35), {BackgroundTransparency = 1})
    fade:Play()
    fade.Completed:Wait()
    player:SetAttribute("BootLoading", false)
    conn:Disconnect()
    gui:Destroy()
end
retry.Activated:Connect(load)
task.spawn(load)
