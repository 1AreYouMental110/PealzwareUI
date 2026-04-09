--[[
    PealzwareUI / controls / Slider.lua
    Numeric slider with knob, fill bar, and value label.
    Supports min/max/default/increment. Hover grows the knob.
]]

return function(optionsettings, children, api, Library)
    local Palette = Library.Palette
    local Color   = Library.Color
    local Tween   = Library.Tween
    local Utility = Library.Utility
    local Services = Library.Services

    optionsettings.Function = Library.HookCallback(optionsettings.Function, optionsettings)
    optionsettings.Function = optionsettings.Function or function() end

    local optionapi = {
        Type = 'Slider',
        Value = optionsettings.Default or optionsettings.Min,
        Min = optionsettings.Min,
        Max = optionsettings.Max,
        Index = 0,
    }

    local slider = Instance.new('TextButton')
    slider.Name = optionsettings.Name .. 'Slider'
    slider.Size = UDim2.new(1, 0, 0, 40)
    slider.BackgroundColor3 = Color.Dark(children.BackgroundColor3, optionsettings.Darker and 0.02 or 0)
    slider.BorderSizePixel = 0
    slider.AutoButtonColor = false
    slider.Visible = optionsettings.Visible == nil or optionsettings.Visible
    slider.Text = ''
    slider.Parent = children
    Utility.AddTooltip(slider, Utility.ResolveTooltipText(optionsettings.Name, optionsettings.Tooltip, 'Slider'))

    local title = Instance.new('TextLabel')
    title.Name = 'Title'
    title.Size = UDim2.fromOffset(120, 18)
    title.Position = UDim2.fromOffset(10, 2)
    title.BackgroundTransparency = 1
    title.Text = optionsettings.Name
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = Color.Dark(Palette.Text, 0.16)
    title.TextSize = 13
    title.FontFace = Palette.Font
    title.Parent = slider

    local valueLabel = Instance.new('TextLabel')
    valueLabel.Name = 'Value'
    valueLabel.Size = UDim2.fromOffset(60, 18)
    valueLabel.Position = UDim2.new(1, -70, 0, 2)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Text = tostring(optionapi.Value)
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.TextColor3 = Color.Dark(Palette.Text, 0.3)
    valueLabel.TextSize = 12
    valueLabel.FontFace = Palette.Font
    valueLabel.Parent = slider

    -- Track bar
    local track = Instance.new('Frame')
    track.Name = 'Track'
    track.Size = UDim2.new(1, -20, 0, 4)
    track.Position = UDim2.fromOffset(10, 28)
    track.BackgroundColor3 = Color.Light(Palette.Main, 0.12)
    track.BorderSizePixel = 0
    track.Parent = slider
    Utility.AddCorner(track, UDim.new(1, 0))

    -- Fill bar
    local fill = Instance.new('Frame')
    fill.Name = 'Fill'
    fill.Size = UDim2.fromScale(0, 1)
    fill.BackgroundColor3 = Palette.AccentColor
    fill.BorderSizePixel = 0
    fill.Parent = track
    Utility.AddCorner(fill, UDim.new(1, 0))

    -- Knob
    local knobHolder = Instance.new('Frame')
    knobHolder.Name = 'KnobAnchor'
    knobHolder.Size = UDim2.fromOffset(0, 4)
    knobHolder.Position = UDim2.fromScale(0, 0)
    knobHolder.BackgroundTransparency = 1
    knobHolder.Parent = track

    local knob = Instance.new('Frame')
    knob.Name = 'Knob'
    knob.Size = UDim2.fromOffset(12, 12)
    knob.Position = UDim2.fromScale(1, 0.5)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.BackgroundColor3 = Palette.Text
    knob.Parent = knobHolder
    Utility.AddCorner(knob, UDim.new(1, 0))

    -- ── Slider logic ──────────────────────────
    local function clampValue(val)
        val = math.clamp(val, optionsettings.Min, optionsettings.Max)
        if optionsettings.Increment then
            val = math.floor(val / optionsettings.Increment + 0.5) * optionsettings.Increment
        end
        return val
    end

    local function displayValue()
        local frac = (optionapi.Value - optionsettings.Min) / math.max(optionsettings.Max - optionsettings.Min, 0.001)
        frac = math.clamp(frac, 0, 1)
        fill.Size = UDim2.fromScale(frac, 1)
        knobHolder.Size = UDim2.new(frac, 0, 0, 4)
        valueLabel.Text = optionsettings.Suffix
            and string.format('%g%s', optionapi.Value, optionsettings.Suffix)
            or tostring(optionapi.Value)
    end

    function optionapi:SetValue(val, fromMouse)
        if fromMouse then
            val = optionsettings.Min + (val * (optionsettings.Max - optionsettings.Min))
        end
        val = clampValue(val)
        if val == self.Value then return end
        self.Value = val
        displayValue()
        optionsettings.Function(val)
    end

    function optionapi:Save(tab)
        tab[optionsettings.Name] = {Value = self.Value}
    end

    function optionapi:Load(tab)
        self:SetValue(tab.Value)
    end

    function optionapi:Color(hue, sat, val, rainbowcheck)
        fill.BackgroundColor3 = rainbowcheck
            and Color3.fromHSV(Color.AccentFromHue((hue - (self.Index * 0.075)) % 1))
            or Color3.fromHSV(hue, sat, val)
    end

    -- ── Input handling ────────────────────────
    slider.InputBegan:Connect(function(inputObj)
        if inputObj.UserInputType ~= Enum.UserInputType.MouseButton1
            and inputObj.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        if (inputObj.Position.Y - slider.AbsolutePosition.Y) < 18 then return end

        local moveType = inputObj.UserInputType == Enum.UserInputType.MouseButton1
            and Enum.UserInputType.MouseMovement
            or Enum.UserInputType.Touch

        -- Initial click
        local frac = math.clamp((inputObj.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        optionapi:SetValue(frac, true)

        local changed = Services.InputService.InputChanged:Connect(function(input)
            if input.UserInputType == moveType then
                local f = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
                optionapi:SetValue(f, true)
            end
        end)

        local ended
        ended = inputObj.Changed:Connect(function()
            if inputObj.UserInputState == Enum.UserInputState.End then
                if changed then changed:Disconnect() end
                if ended then ended:Disconnect() end
            end
        end)
    end)

    -- Hover
    slider.MouseEnter:Connect(function()
        Tween:Play(knob, Palette.TweenSmooth, {Size = UDim2.fromOffset(14, 14)})
        Tween:Play(title, Palette.TweenSmooth, {TextColor3 = Palette.Text})
    end)
    slider.MouseLeave:Connect(function()
        Tween:Play(knob, Palette.TweenSmooth, {Size = UDim2.fromOffset(12, 12)})
        Tween:Play(title, Palette.TweenSmooth, {TextColor3 = Color.Dark(Palette.Text, 0.16)})
    end)

    -- Init display
    displayValue()

    optionapi.Object = slider
    api.Options[optionsettings.Name] = optionapi
    return optionapi
end
