--[[
    PealzwareUI / core / Color.lua
    Color math utilities for theme-aware darkening/lightening,
    accent color generation, and text contrast.
]]

local Palette -- lazy-loaded to avoid circular require

local Color = {}
local Shared = rawget(_G, 'shared') or {}

local function getPalette()
    if not Palette then
        Palette = Shared._PealzwareUI_Palette
    end
    return Palette
end

function Color.SetPalette(p)
    Palette = p
end

--- Darken a color relative to the theme.
--- In dark themes (Main value <= 0.5), subtracts brightness.
--- In light themes, adds brightness.
function Color.Dark(col, amount)
    local p = getPalette()
    local h, s, v = col:ToHSV()
    local isDark = select(3, p.Main:ToHSV()) <= 0.5
    local newV = isDark and (v - amount) or (v + amount)
    return Color3.fromHSV(h, s, math.clamp(newV, 0, 1))
end

--- Lighten a color relative to the theme.
--- In dark themes, adds brightness. In light themes, subtracts.
function Color.Light(col, amount)
    local p = getPalette()
    local h, s, v = col:ToHSV()
    local isDark = select(3, p.Main:ToHSV()) <= 0.5
    local newV = isDark and (v + amount) or (v - amount)
    return Color3.fromHSV(h, s, math.clamp(newV, 0, 1))
end

--- Generate accent saturation from hue for natural-looking colors.
function Color.AccentFromHue(h)
    local s = 0.75 + (0.15 * math.min(h / 0.03, 1))
    if h > 0.57 then
        s = 0.9 - (0.4 * math.min((h - 0.57) / 0.09, 1))
    end
    if h > 0.66 then
        s = 0.5 + (0.4 * math.min((h - 0.66) / 0.16, 1))
    end
    if h > 0.87 then
        s = 0.9 - (0.15 * math.min((h - 0.87) / 0.13, 1))
    end
    return h, s, 1
end

--- Choose text color (black or white) for readability on a given background.
function Color.TextForBackground(h, s, v)
    if v >= 0.7 and (s < 0.6 or (h > 0.04 and h < 0.56)) then
        return Color3.new(0.19, 0.19, 0.19)
    end
    return Color3.new(1, 1, 1)
end

--- Get a darker variant of a color (absolute, not theme-relative).
function Color.GetDarker(col)
    local h, s, v = Color3.toHSV(col)
    return Color3.fromHSV(h, s, v / 1.5)
end

--- Lighten a color by a fixed RGB amount (absolute).
function Color.Lighten(col, amount)
    return Color3.new(
        math.clamp(col.R + amount, 0, 1),
        math.clamp(col.G + amount, 0, 1),
        math.clamp(col.B + amount, 0, 1)
    )
end

--- Lerp between two colors.
function Color.Lerp(a, b, t)
    return Color3.new(
        a.R + (b.R - a.R) * t,
        a.G + (b.G - a.G) * t,
        a.B + (b.B - a.B) * t
    )
end

--- Convert Color3 to hex string (e.g. "#FF00AA").
function Color.ToHex(col)
    return string.format('#%02X%02X%02X',
        math.floor(col.R * 255),
        math.floor(col.G * 255),
        math.floor(col.B * 255)
    )
end

--- Convert Color3 to "R, G, B" string.
function Color.ToRGBString(col)
    return string.format('%d, %d, %d',
        math.floor(col.R * 255),
        math.floor(col.G * 255),
        math.floor(col.B * 255)
    )
end

return Color
