--[[
    PealzwareUI / controls / Divider.lua
    Simple horizontal divider with optional label text.
    Ported from modern.lua's components.Divider.
]]

return function(optionsettings, children, api, Library)
    local Palette = Library.Palette
    local Color   = Library.Color

    -- Accept either a string or a table with .Text / .Name
    local text = type(optionsettings) == 'string' and optionsettings
        or type(optionsettings) == 'table' and (optionsettings.Text or optionsettings.Name)
        or nil

    local divider = Instance.new('Frame')
    divider.Name = 'Divider'
    divider.Size = UDim2.new(1, 0, 0, 1)
    divider.BackgroundColor3 = Color.Light(Palette.Main, 0.02)
    divider.BorderSizePixel = 0
    divider.Parent = children

    if text then
        local label = Instance.new('TextLabel')
        label.Name = 'DividerLabel'
        label.Size = UDim2.fromOffset(218, 27)
        label.BackgroundTransparency = 1
        label.Text = '          ' .. text:upper()
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextColor3 = Color.Dark(Palette.Text, 0.43)
        label.TextSize = 9
        label.FontFace = Palette.Font
        label.Parent = children
        divider.Position = UDim2.fromOffset(0, 26)
        divider.Parent = label
    end

    return divider
end
