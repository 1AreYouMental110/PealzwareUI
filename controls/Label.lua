--[[
    PealzwareUI / controls / Label.lua
    Simple read-only text label within module children.
    Used for displaying info text, status, or instructions.
]]

return function(optionsettings, children, api, Library)
    local Palette = Library.Palette
    local Color   = Library.Color

    local text = type(optionsettings) == 'string' and optionsettings
        or type(optionsettings) == 'table' and (optionsettings.Text or optionsettings.Name)
        or ''

    local optionapi = {
        Type = 'Label',
        Value = text,
        Index = 0,
    }

    local label = Instance.new('TextLabel')
    label.Name = 'Label'
    label.Size = UDim2.new(1, 0, 0, 22)
    label.BackgroundTransparency = 1
    label.Text = '          ' .. text
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextColor3 = Color.Dark(Palette.Text, 0.25)
    label.TextSize = 13
    label.FontFace = Palette.Font
    label.TextWrapped = true
    label.Parent = children

    function optionapi:SetText(newText)
        self.Value = newText
        label.Text = '          ' .. newText
        local lines = math.ceil(#newText / 28)
        label.Size = UDim2.new(1, 0, 0, math.max(22, lines * 16))
    end

    function optionapi:SetValue(newText)
        self:SetText(newText)
    end

    optionapi.Object = label
    return optionapi
end
