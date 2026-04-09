--[[
    PealzwareUI / controls / TwoSlider.lua
    Dual-handle range slider (min/max) with randomization support.
    Ported from modern.lua's TwoSlider component.
]]

return function(optionsettings, children, api, Library)
    local Palette  = Library.Palette
    local Color    = Library.Color
    local Tween    = Library.Tween
    local Utility  = Library.Utility
    local Services = Library.Services

    optionsettings.Function = Library.HookCallback(optionsettings.Function, optionsettings)
    optionsettings.Function = optionsettings.Function or function() end

    local optionapi = {
        Type = 'TwoSlider',
        ValueMin = optionsettings.DefaultMin or optionsettings.Min,
        ValueMax = optionsettings.DefaultMax or 10,
        Max = optionsettings.Max,
        Min = optionsettings.Min or 0,
        Index = 0,
    }

    local slider = Instance.new('TextButton')
    slider.Name = optionsettings.Name .. 'TwoSlider'
    slider.Size = UDim2.new(1, 0, 0, 50)
    slider.BackgroundColor3 = Color.Dark(children.BackgroundColor3, optionsettings.Darker and 0.02 or 0)
    slider.BorderSizePixel = 0
    slider.AutoButtonColor = false
    slider.Visible = optionsettings.Visible == nil or optionsettings.Visible
    slider.Text = ''
    slider.Parent = children
    Utility.AddTooltip(slider, Utility.ResolveTooltipText(optionsettings.Name, optionsettings.Tooltip, 'TwoSlider'))

    local title = Instance.new('TextLabel')
    title.Size = UDim2.fromOffset(100, 18)
    title.Position = UDim2.fromOffset(10, 2)
    title.BackgroundTransparency = 1
    title.Text = optionsettings.Name
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = Color.Dark(Palette.Text, 0.16)
    title.TextSize = 12
    title.FontFace = Palette.Font
    title.Parent = slider

    local valueLabel = Instance.new('TextLabel')
    valueLabel.Size = UDim2.fromOffset(80, 18)
    valueLabel.Position = UDim2.new(1, -90, 0, 2)
    valueLabel.BackgroundTransparency = 1
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.TextColor3 = Color.Dark(Palette.Text, 0.3)
    valueLabel.TextSize = 12
    valueLabel.FontFace = Palette.Font
    valueLabel.Parent = slider

    -- Track
    local track = Instance.new('Frame')
    track.Size = UDim2.new(1, -20, 0, 4)
    track.Position = UDim2.fromOffset(10, 34)
    track.BackgroundColor3 = Color.Light(Palette.Main, 0.12)
    track.BorderSizePixel = 0
    track.Parent = slider
    Utility.AddCorner(track, UDim.new(1, 0))

    -- Fill between two handles
    local fill = Instance.new('Frame')
    fill.Name = 'Fill'
    fill.BackgroundColor3 = Palette.AccentColor
    fill.BorderSizePixel = 0
    fill.Parent = track
    Utility.AddCorner(fill, UDim.new(1, 0))

    -- Knobs
    local knobMin = Instance.new('Frame')
    knobMin.Size = UDim2.fromOffset(12, 12)
    knobMin.AnchorPoint = Vector2.new(0.5, 0.5)
    knobMin.BackgroundColor3 = Palette.Text
    knobMin.Parent = track
    Utility.AddCorner(knobMin, UDim.new(1, 0))

    local knobMax = knobMin:Clone()
    knobMax.Parent = track

    local range = math.max(optionapi.Max - optionapi.Min, 0.001)

    local function display()
        local fracMin = (optionapi.ValueMin - optionapi.Min) / range
        local fracMax = (optionapi.ValueMax - optionapi.Min) / range
        fracMin = math.clamp(fracMin, 0, 1)
        fracMax = math.clamp(fracMax, 0, 1)

        knobMin.Position = UDim2.new(fracMin, 0, 0.5, 0)
        knobMax.Position = UDim2.new(fracMax, 0, 0.5, 0)
        fill.Position = UDim2.fromScale(fracMin, 0)
        fill.Size = UDim2.new(fracMax - fracMin, 0, 1, 0)

        local suffix = optionsettings.Suffix or ''
        valueLabel.Text = string.format('%g%s - %g%s', optionapi.ValueMin, suffix, optionapi.ValueMax, suffix)
    end

    function optionapi:SetValue(maxVal, minVal)
        if maxVal then
            self.ValueMax = math.clamp(maxVal, self.Min, self.Max)
        end
        if minVal then
            self.ValueMin = math.clamp(minVal, self.Min, self.ValueMax)
        end
        if self.ValueMin > self.ValueMax then
            self.ValueMin = self.ValueMax
        end
        display()
        optionsettings.Function(self.ValueMax, self.ValueMin)
    end

    function optionapi:GetRandomValue()
        return math.random(math.floor(self.ValueMin), math.floor(self.ValueMax))
    end

    function optionapi:Save(tab)
        tab[optionsettings.Name] = {ValueMin = self.ValueMin, ValueMax = self.ValueMax}
    end

    function optionapi:Load(tab)
        self:SetValue(tab.ValueMax, tab.ValueMin)
    end

    function optionapi:Color(hue, sat, val, rainbowcheck)
        fill.BackgroundColor3 = rainbowcheck
            and Color3.fromHSV(Color.AccentFromHue((hue - (self.Index * 0.075)) % 1))
            or Color3.fromHSV(hue, sat, val)
    end

    -- ── Input handling ────────────────────────
    slider.InputBegan:Connect(function(inputObj)
        if inputObj.UserInputType ~= Enum.UserInputType.MouseButton1
            and inputObj.UserInputType ~= Enum.UserInputType.Touch then return end
        if (inputObj.Position.Y - slider.AbsolutePosition.Y) < 22 then return end

        local moveType = inputObj.UserInputType == Enum.UserInputType.MouseButton1
            and Enum.UserInputType.MouseMovement or Enum.UserInputType.Touch

        -- Determine which knob is closer
        local clickFrac = math.clamp((inputObj.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        local fracMin = (optionapi.ValueMin - optionapi.Min) / range
        local fracMax = (optionapi.ValueMax - optionapi.Min) / range
        local isMin = math.abs(clickFrac - fracMin) < math.abs(clickFrac - fracMax)

        local changed = Services.InputService.InputChanged:Connect(function(input)
            if input.UserInputType == moveType then
                local f = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
                local val = optionapi.Min + f * range
                if optionsettings.Increment then
                    val = math.floor(val / optionsettings.Increment + 0.5) * optionsettings.Increment
                end
                if isMin then
                    optionapi:SetValue(nil, val)
                else
                    optionapi:SetValue(val, nil)
                end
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

    slider.MouseEnter:Connect(function()
        Tween:Play(knobMin, Palette.TweenSmooth, {Size = UDim2.fromOffset(14, 14)})
        Tween:Play(knobMax, Palette.TweenSmooth, {Size = UDim2.fromOffset(14, 14)})
        Tween:Play(title, Palette.TweenSmooth, {TextColor3 = Palette.Text})
    end)
    slider.MouseLeave:Connect(function()
        Tween:Play(knobMin, Palette.TweenSmooth, {Size = UDim2.fromOffset(12, 12)})
        Tween:Play(knobMax, Palette.TweenSmooth, {Size = UDim2.fromOffset(12, 12)})
        Tween:Play(title, Palette.TweenSmooth, {TextColor3 = Color.Dark(Palette.Text, 0.16)})
    end)

    display()

    optionapi.Object = slider
    api.Options[optionsettings.Name] = optionapi
    return optionapi
end
