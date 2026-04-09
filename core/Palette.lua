--[[
    PealzwareUI / core / Palette.lua
    Theme palette, tween presets, and font configuration.
    Supports both the modern (pealzware) dark theme and LinoraLib-style
    color registry for live theme switching.
]]

local Palette = {}

-- ── Core colors ───────────────────────────────
Palette.Main           = Color3.fromRGB(0, 0, 0)
Palette.Text           = Color3.fromRGB(255, 255, 255)
Palette.AccentColor    = Color3.fromRGB(0, 85, 255)
Palette.BackgroundColor = Color3.fromRGB(20, 20, 20)
Palette.OutlineColor   = Color3.fromRGB(50, 50, 50)
Palette.RiskColor      = Color3.fromRGB(255, 50, 50)

-- ── Font ──────────────────────────────────────
Palette.Font           = Font.fromEnum(Enum.Font.Arial)
Palette.FontSemiBold   = Font.fromEnum(Enum.Font.Arial, Enum.FontWeight.SemiBold)
Palette.FontBold       = Font.fromEnum(Enum.Font.Arial, Enum.FontWeight.Bold)
Palette.FontEnum       = Enum.Font.Code  -- for LinoraLib-style labels

-- ── Tween presets ─────────────────────────────
Palette.Tween         = TweenInfo.new(0.16, Enum.EasingStyle.Linear)
Palette.TweenSmooth   = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
Palette.TweenClick    = TweenInfo.new(0.08, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
Palette.TweenBounce   = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
Palette.TweenFast     = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
Palette.TweenHover    = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

-- Pre-cached TweenInfos (LinoraLib pattern for performance)
Palette.TI_ToggleShrink  = TweenInfo.new(0.07, Enum.EasingStyle.Quad)
Palette.TI_ToggleBounce  = TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
Palette.TI_BtnShrink     = TweenInfo.new(0.06, Enum.EasingStyle.Quad)
Palette.TI_BtnBounce     = TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
Palette.TI_Fast          = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
Palette.TI_Bounce        = TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
Palette.TI_TabActive     = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
Palette.TI_ToggleFill    = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
Palette.TI_DropdownArrow = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
Palette.TI_NotifyIn      = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
Palette.TI_NotifyOut     = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

-- ── Theme loading from disk ───────────────────
function Palette.LoadFromFile(path)
    local isFileFn = isfile or function() return false end
    if not isFileFn(path) then return end

    local ok, data = pcall(function()
        local HttpService = game:GetService('HttpService')
        return HttpService:JSONDecode(readfile(path))
    end)
    if not ok or type(data) ~= 'table' then return end

    if data.Main then
        Palette.Main = Color3.fromRGB(unpack(data.Main))
    end
    if data.Text then
        Palette.Text = Color3.fromRGB(unpack(data.Text))
    end
    if data.AccentColor then
        Palette.AccentColor = Color3.fromRGB(unpack(data.AccentColor))
    end
    if data.BackgroundColor then
        Palette.BackgroundColor = Color3.fromRGB(unpack(data.BackgroundColor))
    end
    if data.OutlineColor then
        Palette.OutlineColor = Color3.fromRGB(unpack(data.OutlineColor))
    end
    if data.Font then
        local fontStr = data.Font
        Palette.Font = Font.new(
            fontStr:find('rbxasset') and fontStr
            or string.format('rbxasset://fonts/families/%s.json', fontStr)
        )
        Palette.FontSemiBold = Font.new(Palette.Font.Family, Enum.FontWeight.SemiBold)
        Palette.FontBold = Font.new(Palette.Font.Family, Enum.FontWeight.Bold)
    end
end

function Palette.SaveToFile(path)
    pcall(function()
        local HttpService = game:GetService('HttpService')
        local data = {
            Main = {math.floor(Palette.Main.R * 255), math.floor(Palette.Main.G * 255), math.floor(Palette.Main.B * 255)},
            Text = {math.floor(Palette.Text.R * 255), math.floor(Palette.Text.G * 255), math.floor(Palette.Text.B * 255)},
            AccentColor = {math.floor(Palette.AccentColor.R * 255), math.floor(Palette.AccentColor.G * 255), math.floor(Palette.AccentColor.B * 255)},
        }
        writefile(path, HttpService:JSONEncode(data))
    end)
end

function Palette.IsDarkTheme()
    return select(3, Palette.Main:ToHSV()) <= 0.5
end

return Palette
