--!strict

local ApexTheme = {}

-- Premium motorsport palette
ApexTheme.Surface = Color3.fromRGB(13, 16, 20)
ApexTheme.SurfaceDim = Color3.fromRGB(7, 9, 12)
ApexTheme.SurfaceAlt = Color3.fromRGB(22, 27, 34)
ApexTheme.Primary = Color3.fromRGB(255, 165, 0)
ApexTheme.Secondary = Color3.fromRGB(130, 230, 235)
ApexTheme.TextPrimary = Color3.fromRGB(240, 245, 247)
ApexTheme.TextMuted = Color3.fromRGB(164, 179, 188)
ApexTheme.TextFaint = Color3.fromRGB(96, 112, 122)

ApexTheme.Line = Color3.fromRGB(42, 54, 66)

-- Content rail used by menu and HUD
ApexTheme.ContentInset = 48

-- Type ramp (Gotham enum members map onto Montserrat in current Roblox).
ApexTheme.Brand = Enum.Font.GothamBold
ApexTheme.Display = Enum.Font.Michroma
ApexTheme.Heading = Enum.Font.GothamMedium
ApexTheme.Body = Enum.Font.Gotham
ApexTheme.Label = Enum.Font.GothamMedium
ApexTheme.Code = Enum.Font.Code

ApexTheme.BrandSize = 24
ApexTheme.DisplaySize = 96
ApexTheme.HeadingSmall = 26
ApexTheme.HeadingBig = 40
ApexTheme.BodySize = 20
ApexTheme.LabelSize = 16

function ApexTheme.MakeCorner(parent, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = parent
    return corner
end

function ApexTheme.MakeStroke(parent, color, thickness, applyMode)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color
    stroke.Thickness = thickness
    stroke.ApplyStrokeMode = applyMode
    stroke.Parent = parent
    return stroke
end

function ApexTheme.MakeScale(parent)
    local scale = Instance.new("UIScale")
    scale.Parent = parent
    return scale
end

return ApexTheme
