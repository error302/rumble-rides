-- Shared presentation primitives available before the main client replicates.
local TweenService = game:GetService("TweenService")
local Kit = {}
Kit.C = {
    ink = Color3.fromRGB(9, 11, 14), panel = Color3.fromRGB(26, 29, 34),
    paper = Color3.fromRGB(236, 238, 242), muted = Color3.fromRGB(176, 184, 194),
    yellow = Color3.fromRGB(237, 239, 242), teal = Color3.fromRGB(229, 60, 61),
    line = Color3.fromRGB(65, 70, 78), white = Color3.fromRGB(250, 251, 253),
}
function Kit.new(class, parent, props)
    local object = Instance.new(class)
    for key, value in pairs(props or {}) do object[key] = value end
    object.Parent = parent
    return object
end
function Kit.box(object, x, y, width, height)
    object.Position = UDim2.fromOffset(x, y)
    object.Size = UDim2.fromOffset(width, height)
end
function Kit.text(parent, name, text, size, color, font)
    return Kit.new("TextLabel", parent, {
        Name = name, Text = text, TextSize = size, TextColor3 = color or Kit.C.white,
        Font = font or Enum.Font.GothamMedium, BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0,
    })
end
function Kit.line(parent, name, color)
    return Kit.new("Frame", parent, {Name = name, BorderSizePixel = 0, BackgroundColor3 = color or Kit.C.line})
end
function Kit.button(parent, name, text, primary)
    local b = Kit.new("TextButton", parent, {
        Name = name, Text = text, Font = Enum.Font.GothamBold, TextSize = 18,
        BackgroundColor3 = primary and Kit.C.yellow or Kit.C.panel,
        TextColor3 = primary and Kit.C.ink or Kit.C.white, BorderSizePixel = 0,
        AutoButtonColor = false, Selectable = true,
    })
    Kit.new("UICorner", b, {CornerRadius = UDim.new(0, 2)})
    local outline = Kit.new("UIStroke", b, {Color = Kit.C.line, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = primary and 1 or 0})
    local tween
    local function focus(on)
        if tween then tween:Cancel() end
        outline.Color = on and Kit.C.white or Kit.C.line
        outline.Transparency = on and 0 or (primary and 1 or 0)
        tween = TweenService:Create(b, TweenInfo.new(0.1), {
            BackgroundColor3 = on and (primary and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(53, 58, 67)) or (primary and Kit.C.yellow or Kit.C.panel),
        })
        tween:Play()
    end
    b.MouseEnter:Connect(function() focus(true) end)
    b.MouseLeave:Connect(function() focus(false) end)
    b.SelectionGained:Connect(function() focus(true) end)
    b.SelectionLost:Connect(function() focus(false) end)
    return b
end
function Kit.canvas(gui)
    local canvas = Kit.new("Frame", gui, {Name = "Canvas", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5)})
    local scale = Kit.new("UIScale", canvas, {})
    return canvas, scale
end
function Kit.safeCanvas(canvas, scale, gui)
    local area=game:GetService("GuiService"):GetInsetArea(Enum.ScreenInsets.CoreUISafeInsets)
    local origin=gui.AbsolutePosition
    canvas.AnchorPoint=Vector2.zero
    canvas.Position=UDim2.fromOffset(area.Min.X-origin.X,area.Min.Y-origin.Y)
    canvas.Size=UDim2.fromOffset(area.Width,area.Height)
    scale.Scale=1
    return area.Width,area.Height
end
function Kit.dimensions(viewport)
    if viewport.X < viewport.Y then return 390, 780, "portrait" end
    if viewport.Y < 600 or viewport.X < 1000 then return 900, 480, "compact" end
    return 1280, 760, "desktop"
end
function Kit.fit(canvas, scale, viewport)
    local w, h, mode = Kit.dimensions(viewport)
    canvas.Size = UDim2.fromOffset(w, h)
    scale.Scale = math.min(viewport.X / w, viewport.Y / h)
    return w, h, mode
end
return Kit
