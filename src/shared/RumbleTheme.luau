--!strict

local RumbleTheme = {}

-- Gran Turismo-inspired palette: dark base, one warm accent, clean whites.
RumbleTheme.Surface = Color3.fromRGB(13, 16, 20)
RumbleTheme.SurfaceDim = Color3.fromRGB(7, 9, 12)
RumbleTheme.SurfaceAlt = Color3.fromRGB(22, 27, 34)
RumbleTheme.Primary = Color3.fromRGB(255, 165, 0)
RumbleTheme.Secondary = Color3.fromRGB(130, 230, 235)
RumbleTheme.TextPrimary = Color3.fromRGB(240, 245, 247)
RumbleTheme.TextMuted = Color3.fromRGB(164, 179, 188)
RumbleTheme.TextFaint = Color3.fromRGB(96, 112, 122)

RumbleTheme.Line = Color3.fromRGB(42, 54, 66)

-- Content rail used by menu and HUD
RumbleTheme.ContentInset = 48

-- Type ramp (Gotham enum members map onto Montserrat in current Roblox).
RumbleTheme.Brand = Enum.Font.GothamBold
RumbleTheme.Display = Enum.Font.Michroma
RumbleTheme.Heading = Enum.Font.GothamMedium
RumbleTheme.Body = Enum.Font.Gotham
RumbleTheme.Label = Enum.Font.GothamMedium
RumbleTheme.Code = Enum.Font.Code

RumbleTheme.BrandSize = 24
RumbleTheme.DisplaySize = 96
RumbleTheme.HeadingSmall = 26
RumbleTheme.HeadingBig = 40
RumbleTheme.BodySize = 20
RumbleTheme.LabelSize = 16

function RumbleTheme.MakeCorner(parent, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = parent
    return corner
end

function RumbleTheme.MakeStroke(parent, color, thickness, applyMode)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color
    stroke.Thickness = thickness
    stroke.ApplyStrokeMode = applyMode
    stroke.Parent = parent
    return stroke
end

function RumbleTheme.MakeScale(parent)
    local scale = Instance.new("UIScale")
    scale.Parent = parent
    return scale
end

return RumbleTheme
