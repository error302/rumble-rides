--!strict
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
player:SetAttribute("FrontendOpen", true)
player:SetAttribute("ReducedMotion", false)
player:SetAttribute("ImpactFlash", true)
-- Hide Roblox's walking joystick while browsing; restore normal controls on join.
task.spawn(function()
    local module = player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")
    local controls = require(module):GetControls()
    local function refresh()
        if player:GetAttribute("FrontendOpen") == false then controls:Enable() else controls:Disable() end
    end
    player:GetAttributeChangedSignal("FrontendOpen"):Connect(refresh)
    refresh()
end)
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset = "RumbleMainMenu", false, true
gui.DisplayOrder = 50
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
gui.Parent = player:WaitForChild("PlayerGui")
local C = {ink = Color3.fromRGB(19, 31, 43), yellow = Color3.fromRGB(255, 204, 52), white = Color3.fromRGB(244, 249, 248), cyan = Color3.fromRGB(111, 225, 237), muted = Color3.fromRGB(186, 203, 211)}
local function create(class, parent, props)
    local object = Instance.new(class)
    for key, value in pairs(props) do object[key] = value end
    object.Parent = parent
    return object
end
local function round(object, radius)
    create("UICorner", object, {CornerRadius = UDim.new(0, radius)})
end
local shade = create("Frame", gui, {Name = "Shade", Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.ink, BackgroundTransparency = 0.16, BorderSizePixel = 0})
create("UIGradient", shade, {Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.55, 0.28), NumberSequenceKeypoint.new(1, 0.92)})})
local canvas = create("Frame", gui, {Name = "Canvas", Size = UDim2.fromOffset(1280, 720), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1})
local scale = create("UIScale", canvas, {Scale = 1})
local function label(parent, name, text, x, y, w, h, font, size, color)
    return create("TextLabel", parent, {Name = name, Text = text, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Font = font, TextSize = size, TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center})
end
label(canvas, "TopBrand", "RR  /  Rumble Rides", 64, 35, 420, 26, Enum.Font.GothamBold, 16, C.white)
local status = label(canvas, "ConnectionStatus", "Getting the grid ready", 870, 35, 345, 26, Enum.Font.GothamMedium, 14, C.muted)
status.TextXAlignment = Enum.TextXAlignment.Right
label(canvas, "LogoShadow1", "RUMBLE", 68, 119, 620, 110, Enum.Font.FredokaOne, 100, C.ink)
label(canvas, "LogoShadow2", "RIDES", 68, 206, 600, 124, Enum.Font.FredokaOne, 118, C.ink)
local title1 = label(canvas, "LogoRumble", "RUMBLE", 62, 112, 620, 110, Enum.Font.FredokaOne, 100, C.white)
local title2 = label(canvas, "LogoRides", "RIDES", 62, 199, 600, 124, Enum.Font.FredokaOne, 118, C.yellow)
title1.Rotation, title2.Rotation = -3, -3
label(canvas, "Tagline", "Small cars. Big trouble.", 68, 339, 520, 35, Enum.Font.GothamMedium, 25, C.white)
label(canvas, "Description", "Three laps. One finish line. Make some noise.", 68, 379, 550, 28, Enum.Font.Gotham, 16, C.muted)
local function button(parent, name, text, x, y, w, h, primary)
    local b = create("TextButton", parent, {Name = name, Text = text, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = primary and C.yellow or C.ink, TextColor3 = primary and C.ink or C.white, BorderSizePixel = 0, AutoButtonColor = false, Font = Enum.Font.GothamBold, TextSize = primary and 24 or 17, Selectable = true})
    round(b, 12)
    local stroke = create("UIStroke", b, {Color = primary and C.yellow or Color3.fromRGB(83, 112, 129), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
    local function focus(active)
        stroke.Color = active and C.white or (primary and C.yellow or Color3.fromRGB(83, 112, 129))
        TweenService:Create(b, TweenInfo.new(0.12), {BackgroundColor3 = active and (primary and Color3.fromRGB(255, 221, 106) or Color3.fromRGB(38, 61, 78)) or (primary and C.yellow or C.ink)}):Play()
    end
    b.MouseEnter:Connect(function() focus(true) end)
    b.MouseLeave:Connect(function() focus(false) end)
    b.SelectionGained:Connect(function() focus(true) end)
    b.SelectionLost:Connect(function() focus(false) end)
    return b
end
local play = button(canvas, "PlayButton", "Let's race!", 68, 438, 430, 72, true)
local controls = button(canvas, "ControlsButton", "How to play", 68, 528, 207, 50, false)
local settings = button(canvas, "SettingsButton", "Settings", 291, 528, 207, 50, false)
local feedback = label(canvas, "JoinFeedback", "", 68, 590, 500, 47, Enum.Font.GothamMedium, 15, C.cyan)
feedback.TextWrapped = true
local card = create("Frame", canvas, {Name = "TrackCard", Position = UDim2.fromOffset(868, 480), Size = UDim2.fromOffset(344, 156), BackgroundColor3 = C.ink, BackgroundTransparency = 0.08, BorderSizePixel = 0})
round(card, 14)
create("Frame", card, {Size = UDim2.fromOffset(5, 112), Position = UDim2.fromOffset(0, 22), BackgroundColor3 = C.cyan, BorderSizePixel = 0})
label(card, "TrackCaption", "Today's circuit", 24, 17, 290, 25, Enum.Font.GothamMedium, 15, C.cyan)
label(card, "TrackTitle", "Glacier Gauntlet", 24, 44, 302, 42, Enum.Font.FredokaOne, 28, C.white)
label(card, "TrackInfo", "3 laps    /    5 checkpoints", 24, 94, 294, 24, Enum.Font.GothamBold, 15, C.white)
label(canvas, "Footer", "Stay on track. Grab a rocket. Chase the lead.", 68, 673, 740, 22, Enum.Font.Gotham, 14, C.muted)
-- Real controls and preferences, with one reusable dialog.
local scrim = create("TextButton", gui, {Name = "ModalScrim", Text = "", Visible = false, AutoButtonColor = false, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 10})
local modal = create("Frame", canvas, {Name = "Dialog", Visible = false, Position = UDim2.fromOffset(340, 145), Size = UDim2.fromOffset(600, 430), BackgroundColor3 = C.ink, BorderSizePixel = 0, ZIndex = 20})
round(modal, 18)
local modalTitle = label(modal, "Title", "How to play", 32, 24, 470, 45, Enum.Font.FredokaOne, 32, C.yellow)
modalTitle.ZIndex = 21
local close = button(modal, "CloseButton", "Back", 460, 340, 108, 50, false)
close.ZIndex = 22
local modalBody = label(modal, "Body", "", 32, 91, 535, 220, Enum.Font.Gotham, 19, C.white)
modalBody.TextWrapped, modalBody.TextYAlignment, modalBody.ZIndex = true, Enum.TextYAlignment.Top, 21
local motion = button(modal, "MotionToggle", "Camera motion: On", 32, 106, 535, 62, false)
local flash = button(modal, "FlashToggle", "Impact flash: On", 32, 187, 535, 62, false)
motion.ZIndex, flash.ZIndex = 22, 22
local function closeModal()
    modal.Visible, scrim.Visible = false, false
    if UIS.GamepadEnabled then GuiService.SelectedObject = play end
end
close.Activated:Connect(closeModal)
scrim.Activated:Connect(closeModal)
controls.Activated:Connect(function()
    modalTitle.Text = "How to play"
    modalBody.Visible, motion.Visible, flash.Visible = true, false, false
    modalBody.Text = "DRIVE   W A S D or arrow keys\nDRIFT   Hold Space while turning\nITEM     E to fire your rocket\n\nController: R2 / L2 to drive, left stick to steer, A to drift, X for items.\nTouch: use the on-screen driving buttons."
    modal.Visible, scrim.Visible = true, true
    GuiService.SelectedObject = close
end)
settings.Activated:Connect(function()
    modalTitle.Text = "Make it your ride"
    modalBody.Visible, motion.Visible, flash.Visible = true, true, true
    modalBody.Text = "Preferences apply for this session."
    modalBody.Position, modalBody.Size = UDim2.fromOffset(32, 277), UDim2.fromOffset(535, 30)
    modal.Visible, scrim.Visible = true, true
    GuiService.SelectedObject = motion
end)
controls.Activated:Connect(function() modalBody.Position, modalBody.Size = UDim2.fromOffset(32, 91), UDim2.fromOffset(535, 235) end)
motion.Activated:Connect(function()
    local reduced = not player:GetAttribute("ReducedMotion")
    player:SetAttribute("ReducedMotion", reduced)
    motion.Text = reduced and "Camera motion: Reduced" or "Camera motion: On"
end)
flash.Activated:Connect(function()
    local enabled = not player:GetAttribute("ImpactFlash")
    player:SetAttribute("ImpactFlash", enabled)
    flash.Text = enabled and "Impact flash: On" or "Impact flash: Off"
end)
UIS.InputBegan:Connect(function(input, processed)
    if modal.Visible and input.KeyCode == Enum.KeyCode.ButtonB then closeModal() end
end)
local remotes = RS:WaitForChild("RumbleRides"):WaitForChild("Remotes")
local join = remotes:WaitForChild("JoinRace") :: RemoteEvent
local joinStatus = remotes:WaitForChild("JoinStatus") :: RemoteEvent
local pending, requestVersion = false, 0
play.Activated:Connect(function()
    if pending or modal.Visible then return end
    pending = true
    requestVersion += 1
    local version = requestVersion
    play.Text, feedback.Text = "Getting your car...", ""
    join:FireServer()
    task.delay(12, function()
        if pending and version == requestVersion then
            pending = false
            play.Text, feedback.Text = "Try again", "The server is taking longer than expected. Tap to retry."
        end
    end)
end)
joinStatus.OnClientEvent:Connect(function(success, message)
    pending = false
    requestVersion += 1
    if not success then
        play.Text, feedback.Text = "Try again", message or "Your car is not ready yet."
        return
    end
    player:SetAttribute("FrontendOpen", false)
    gui.Enabled = false
    GuiService.SelectedObject = nil
    local camera = workspace.CurrentCamera
    if camera then camera.CameraType = Enum.CameraType.Custom end
end)
local elapsed = 0
-- Reflow narrow screens instead of shrinking desktop buttons below touch size.
local defaults = {}
for _, object in ipairs(canvas:GetDescendants()) do
    if object:IsA("GuiObject") then
        defaults[object] = {object.Position, object.Size, object.Visible, object:IsA("TextLabel") and object.TextSize or nil}
    end
end
local layoutMode = ""
local function box(object, x, y, w, h, size)
    object.Position, object.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
    if size then object.TextSize = size end
end
local function layout(viewport)
    local mode = viewport.X < viewport.Y and "portrait" or (viewport.Y < 600 and "compact" or "desktop")
    local width, height = 1280, 720
    if mode == "portrait" then width, height = 390, 780 elseif mode == "compact" then width, height = 960, 480 end
    canvas.Size = UDim2.fromOffset(width, height)
    scale.Scale = math.min(viewport.X / width, viewport.Y / height)
    if mode ~= layoutMode then
        layoutMode = mode
        for object, saved in pairs(defaults) do
            object.Position, object.Size = saved[1], saved[2]
            if saved[4] then object.TextSize = saved[4] end
        end
        canvas.Description.Visible, canvas.Footer.Visible, status.Visible = true, true, true
        if mode == "portrait" then
            box(canvas.TopBrand, 28, 32, 330, 26, 15)
            status.Visible, canvas.Footer.Visible = false, false
            box(title1, 24, 100, 350, 80, 64)
            box(title2, 24, 164, 350, 106, 84)
            box(canvas.LogoShadow1, 28, 105, 350, 80, 64)
            box(canvas.LogoShadow2, 28, 169, 350, 106, 84)
            box(canvas.Tagline, 28, 286, 334, 32, 22)
            box(canvas.Description, 28, 328, 334, 48, 16)
            canvas.Description.TextWrapped = true
            box(play, 28, 414, 334, 64)
            box(controls, 28, 494, 159, 54)
            box(settings, 203, 494, 159, 54)
            box(feedback, 28, 554, 334, 42)
            box(card, 28, 620, 334, 130)
            box(modal, 20, 150, 350, 470)
            box(modalTitle, 24, 24, 302, 44, 28)
            box(close, 218, 398, 108, 48)
            box(motion, 24, 96, 302, 60)
            box(flash, 24, 174, 302, 60)
        elseif mode == "compact" then
            box(canvas.TopBrand, 50, 24, 360, 26, 16)
            box(status, 600, 24, 310, 26, 14)
            box(title1, 50, 70, 480, 80, 78)
            box(title2, 50, 135, 480, 98, 94)
            box(canvas.LogoShadow1, 54, 75, 480, 80, 78)
            box(canvas.LogoShadow2, 54, 140, 480, 98, 94)
            box(canvas.Tagline, 54, 238, 500, 32, 22)
            canvas.Description.Visible, canvas.Footer.Visible = false, false
            box(play, 54, 300, 360, 64)
            box(controls, 54, 380, 174, 60)
            box(settings, 240, 380, 174, 60)
            box(feedback, 54, 443, 530, 32)
            box(card, 630, 290, 280, 140)
            box(card.TrackTitle, 24, 44, 252, 42, 23)
            box(card.TrackInfo, 24, 94, 252, 24, 13)
            box(modal, 205, 35, 550, 410)
            box(close, 410, 330, 108, 54)
            box(motion, 32, 96, 486, 60)
            box(flash, 32, 172, 486, 60)
        end
    end
    -- The shared dialog changes between controls and preferences without stale geometry.
    if mode == "portrait" then
        if motion.Visible then box(modalBody, 24, 256, 302, 70, 16) else box(modalBody, 24, 86, 302, 290, 17) end
    elseif mode == "compact" then
        if motion.Visible then box(modalBody, 32, 260, 486, 45, 18) else box(modalBody, 32, 86, 486, 230, 18) end
    else
        if motion.Visible then box(modalBody, 32, 277, 535, 45, 19) else box(modalBody, 32, 91, 535, 235, 19) end
    end
end
RunService:BindToRenderStep("RumbleMenuCamera", Enum.RenderPriority.Camera.Value + 2, function(dt)
    if not gui.Enabled then return end
    local camera = workspace.CurrentCamera
    if not camera then return end
    layout(camera.ViewportSize)
    elapsed += dt
    local world = workspace:FindFirstChild("RumbleRidesWorld")
    local focus = world and world:GetAttribute("MenuFocusPoint") or Vector3.new(0, 15, 0)
    local eye = world and world:GetAttribute("MenuCameraPosition") or Vector3.new(80, 60, 100)
    if not player:GetAttribute("ReducedMotion") then eye += Vector3.new(math.sin(elapsed * 0.09) * 12, math.sin(elapsed * 0.12) * 2, 0) end
    camera.CameraType, camera.FieldOfView = Enum.CameraType.Scriptable, 60
    camera.CFrame = CFrame.lookAt(eye, focus)
end)
status.Text = "Ready when you are"
if UIS.GamepadEnabled then GuiService.SelectedObject = play end
player:SetAttribute("FrontendReady", true)
