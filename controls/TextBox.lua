--[[
    PealzwareUI / controls / TextBox.lua
    Text input field with placeholder support.
    Ported from modern.lua's TextBox component.
]]

return function(optionsettings, children, api, Library)
    local Palette = Library.Palette
    local Color   = Library.Color
    local Tween   = Library.Tween
    local Utility = Library.Utility

    optionsettings.Function = Library.HookCallback(optionsettings.Function, optionsettings)
    optionsettings.Function = optionsettings.Function or function() end

    local optionapi = {
        Type = 'TextBox',
        Value = optionsettings.Default or '',
        Index = 0,
    }

    local container = Instance.new('TextButton')
    container.Name = optionsettings.Name .. 'TextBox'
    container.Size = UDim2.new(1, 0, 0, 50)
    container.BackgroundColor3 = Color.Dark(children.BackgroundColor3, optionsettings.Darker and 0.02 or 0)
    container.BorderSizePixel = 0
    container.AutoButtonColor = false
    container.Visible = optionsettings.Visible == nil or optionsettings.Visible
    container.Text = ''
    container.Parent = children
    Utility.AddTooltip(container, Utility.ResolveTooltipText(optionsettings.Name, optionsettings.Tooltip, 'TextBox'))

    local title = Instance.new('TextLabel')
    title.Size = UDim2.new(1, -10, 0, 18)
    title.Position = UDim2.fromOffset(10, 2)
    title.BackgroundTransparency = 1
    title.Text = optionsettings.Name
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = Color.Dark(Palette.Text, 0.16)
    title.TextSize = 12
    title.FontFace = Palette.Font
    title.Parent = container

    local input = Instance.new('TextBox')
    input.Name = 'Input'
    input.Size = UDim2.new(1, -20, 0, 22)
    input.Position = UDim2.fromOffset(10, 24)
    input.BackgroundColor3 = Color.Light(Palette.Main, 0.06)
    input.BorderSizePixel = 0
    input.Text = optionapi.Value
    input.PlaceholderText = optionsettings.Placeholder or ''
    input.PlaceholderColor3 = Color.Dark(Palette.Text, 0.4)
    input.TextColor3 = Palette.Text
    input.TextSize = 13
    input.FontFace = Palette.Font
    input.TextXAlignment = Enum.TextXAlignment.Left
    input.ClearTextOnFocus = optionsettings.ClearOnFocus or false
    input.Parent = container
    Utility.AddCorner(input, UDim.new(0, 4))

    local stroke = Instance.new('UIStroke')
    stroke.Color = Palette.AccentColor
    stroke.Thickness = 0
    stroke.Transparency = 0.5
    stroke.Parent = input

    -- ── API ───────────────────────────────────
    function optionapi:SetValue(val, fromEnter)
        self.Value = val or ''
        input.Text = self.Value
        if fromEnter then
            optionsettings.Function(self.Value)
        end
    end

    function optionapi:Save(tab)
        tab[optionsettings.Name] = {Value = self.Value}
    end

    function optionapi:Load(tab)
        self:SetValue(tab.Value)
    end

    -- ── Events ────────────────────────────────
    input.Focused:Connect(function()
        Tween:Play(stroke, Palette.TweenSmooth, {Thickness = 1})
        Tween:Play(title, Palette.TweenSmooth, {TextColor3 = Palette.Text})
    end)

    input.FocusLost:Connect(function(enter)
        Tween:Play(stroke, Palette.TweenSmooth, {Thickness = 0})
        Tween:Play(title, Palette.TweenSmooth, {TextColor3 = Color.Dark(Palette.Text, 0.16)})
        optionapi.Value = input.Text
        if enter then
            optionsettings.Function(optionapi.Value)
        end
    end)

    container.MouseEnter:Connect(function()
        Tween:Play(title, Palette.TweenSmooth, {TextColor3 = Palette.Text})
    end)
    container.MouseLeave:Connect(function()
        if not input:IsFocused() then
            Tween:Play(title, Palette.TweenSmooth, {TextColor3 = Color.Dark(Palette.Text, 0.16)})
        end
    end)

    optionapi.Object = container
    api.Options[optionsettings.Name] = optionapi
    return optionapi
end
