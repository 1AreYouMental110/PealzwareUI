--[[
    PealzwareUI / controls / ColorSlider.lua
    HSV color picker with Hue/Saturation/Vibrance/Opacity sliders,
    rainbow toggle, and hex+RGB input. Combines modern.lua's slider style
    with LinoraLib's richer color-entry workflow.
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
        Type = 'ColorSlider',
        Hue = optionsettings.DefaultHue or 0.44,
        Sat = optionsettings.DefaultSat or 1,
        Value = optionsettings.DefaultValue or 1,
        Opacity = optionsettings.DefaultOpacity or 1,
        Rainbow = false,
        Index = 0,
    }

    -- ── Header button (shows color preview) ───
    local header = Instance.new('TextButton')
    header.Name = optionsettings.Name .. 'ColorSlider'
    header.Size = UDim2.new(1, 0, 0, 30)
    header.BackgroundColor3 = Color.Dark(children.BackgroundColor3, optionsettings.Darker and 0.02 or 0)
    header.BorderSizePixel = 0
    header.AutoButtonColor = false
    header.Visible = optionsettings.Visible == nil or optionsettings.Visible
    header.Text = '          ' .. (optionsettings.Name or 'Color')
    header.TextXAlignment = Enum.TextXAlignment.Left
    header.TextColor3 = Color.Dark(Palette.Text, 0.16)
    header.TextSize = 13
    header.FontFace = Palette.Font
    header.Parent = children
    Utility.AddTooltip(header, Utility.ResolveTooltipText(optionsettings.Name, optionsettings.Tooltip, 'ColorSlider'))

    local preview = Instance.new('Frame')
    preview.Name = 'Preview'
    preview.Size = UDim2.fromOffset(20, 12)
    preview.Position = UDim2.new(1, -28, 0, 9)
    preview.BackgroundColor3 = Color3.fromHSV(optionapi.Hue, optionapi.Sat, optionapi.Value)
    preview.Parent = header
    Utility.AddCorner(preview, UDim.new(0, 3))

    -- ── Slider creation helper ────────────────
    local sliders = {}
    local function createSlider(name, gradientColor)
        local slider = Instance.new('TextButton')
        slider.Name = optionsettings.Name .. 'Slider' .. name
        slider.Size = UDim2.new(1, 0, 0, 50)
        slider.BackgroundColor3 = Color.Dark(children.BackgroundColor3, optionsettings.Darker and 0.02 or 0)
        slider.BorderSizePixel = 0
        slider.AutoButtonColor = false
        slider.Visible = false
        slider.Text = ''
        slider.Parent = children

        local label = Instance.new('TextLabel')
        label.Name = 'Title'
        label.Size = UDim2.fromOffset(60, 30)
        label.Position = UDim2.fromOffset(10, 2)
        label.BackgroundTransparency = 1
        label.Text = name
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextColor3 = Color.Dark(Palette.Text, 0.16)
        label.TextSize = 11
        label.FontFace = Palette.Font
        label.Parent = slider

        local track = Instance.new('Frame')
        track.Name = 'Track'
        track.Size = UDim2.new(1, -20, 0, 2)
        track.Position = UDim2.fromOffset(10, 37)
        track.BackgroundColor3 = Color3.new(1, 1, 1)
        track.BorderSizePixel = 0
        track.Parent = slider

        local gradient = Instance.new('UIGradient')
        gradient.Color = gradientColor
        gradient.Parent = track

        local initFrac = name == 'Saturation' and optionapi.Sat
            or name == 'Hue' and optionapi.Hue
            or name == 'Vibrance' and optionapi.Value
            or optionapi.Opacity

        local fill = Instance.new('Frame')
        fill.Name = 'Fill'
        fill.Size = UDim2.fromScale(math.clamp(initFrac, 0.04, 0.96), 1)
        fill.BackgroundTransparency = 1
        fill.Parent = track

        local knobHolder = Instance.new('Frame')
        knobHolder.Size = UDim2.fromOffset(24, 4)
        knobHolder.Position = UDim2.fromScale(1, 0.5)
        knobHolder.AnchorPoint = Vector2.new(0.5, 0.5)
        knobHolder.BackgroundColor3 = slider.BackgroundColor3
        knobHolder.BorderSizePixel = 0
        knobHolder.Parent = fill

        local knob = Instance.new('Frame')
        knob.Size = UDim2.fromOffset(14, 14)
        knob.Position = UDim2.fromScale(0.5, 0.5)
        knob.AnchorPoint = Vector2.new(0.5, 0.5)
        knob.BackgroundColor3 = Palette.Text
        knob.Parent = knobHolder
        Utility.AddCorner(knob, UDim.new(1, 0))

        -- Input handling
        slider.InputBegan:Connect(function(inputObj)
            if (inputObj.UserInputType ~= Enum.UserInputType.MouseButton1
                and inputObj.UserInputType ~= Enum.UserInputType.Touch) then return end
            local scaleVal = Library.Scale and Library.Scale.Scale or 1
            if (inputObj.Position.Y - slider.AbsolutePosition.Y) < (20 * scaleVal) then return end

            local moveType = inputObj.UserInputType == Enum.UserInputType.MouseButton1
                and Enum.UserInputType.MouseMovement or Enum.UserInputType.Touch

            local changed = Services.InputService.InputChanged:Connect(function(input)
                if input.UserInputType == moveType then
                    local frac = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
                    if name == 'Hue' then
                        optionapi:SetValue(frac, nil, nil, nil)
                    elseif name == 'Saturation' then
                        optionapi:SetValue(nil, frac, nil, nil)
                    elseif name == 'Vibrance' then
                        optionapi:SetValue(nil, nil, frac, nil)
                    else
                        optionapi:SetValue(nil, nil, nil, frac)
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
            Tween:Play(knob, Palette.TweenSmooth, {Size = UDim2.fromOffset(16, 16)})
            Tween:Play(label, Palette.TweenSmooth, {TextColor3 = Palette.Text})
        end)
        slider.MouseLeave:Connect(function()
            Tween:Play(knob, Palette.TweenSmooth, {Size = UDim2.fromOffset(14, 14)})
            Tween:Play(label, Palette.TweenSmooth, {TextColor3 = Color.Dark(Palette.Text, 0.16)})
        end)

        table.insert(sliders, {slider = slider, fill = fill, name = name, gradient = gradient})
        return slider
    end

    -- Create Hue, Sat, Vib, Opacity sliders
    local hueGradient = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
        ColorSequenceKeypoint.new(0.17, Color3.fromHSV(0.17, 1, 1)),
        ColorSequenceKeypoint.new(0.33, Color3.fromHSV(0.33, 1, 1)),
        ColorSequenceKeypoint.new(0.5, Color3.fromHSV(0.5, 1, 1)),
        ColorSequenceKeypoint.new(0.67, Color3.fromHSV(0.67, 1, 1)),
        ColorSequenceKeypoint.new(0.83, Color3.fromHSV(0.83, 1, 1)),
        ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1)),
    })
    createSlider('Hue', hueGradient)
    createSlider('Saturation', ColorSequence.new(Color3.new(1, 1, 1), Color3.fromHSV(optionapi.Hue, 1, 1)))
    createSlider('Vibrance', ColorSequence.new(Color3.new(0, 0, 0), Color3.fromHSV(optionapi.Hue, optionapi.Sat, 1)))
    if optionsettings.Transparency then
        createSlider('Opacity', ColorSequence.new(Color3.new(0, 0, 0), Color3.fromHSV(optionapi.Hue, optionapi.Sat, optionapi.Value)))
    end

    -- ── Hex/RGB input row (from LinoraLib) ────
    local hexInput = Instance.new('TextBox')
    hexInput.Name = 'HexInput'
    hexInput.Size = UDim2.new(0.5, -15, 0, 22)
    hexInput.Position = UDim2.fromOffset(10, 0)
    hexInput.BackgroundColor3 = Color.Light(Palette.Main, 0.06)
    hexInput.BorderSizePixel = 0
    hexInput.Text = '#' .. Color3.fromHSV(optionapi.Hue, optionapi.Sat, optionapi.Value):ToHex()
    hexInput.PlaceholderText = '#FFFFFF'
    hexInput.TextColor3 = Palette.Text
    hexInput.TextSize = 11
    hexInput.FontFace = Palette.Font
    hexInput.Visible = false
    hexInput.Parent = children
    Utility.AddCorner(hexInput, UDim.new(0, 3))

    local rgbInput = Instance.new('TextBox')
    rgbInput.Name = 'RGBInput'
    rgbInput.Size = UDim2.new(0.5, -15, 0, 22)
    rgbInput.Position = UDim2.new(0.5, 5, 0, 0)
    rgbInput.BackgroundColor3 = Color.Light(Palette.Main, 0.06)
    rgbInput.BorderSizePixel = 0
    rgbInput.Text = Color.ToRGBString(Color3.fromHSV(optionapi.Hue, optionapi.Sat, optionapi.Value))
    rgbInput.PlaceholderText = '255, 255, 255'
    rgbInput.TextColor3 = Palette.Text
    rgbInput.TextSize = 11
    rgbInput.FontFace = Palette.Font
    rgbInput.Visible = false
    rgbInput.Parent = children
    Utility.AddCorner(rgbInput, UDim.new(0, 3))

    -- ── API ───────────────────────────────────
    function optionapi:SetValue(h, s, v, o)
        if h then self.Hue = h end
        if s then self.Sat = s end
        if v then self.Value = v end
        if o then self.Opacity = o end

        local col = Color3.fromHSV(self.Hue, self.Sat, self.Value)
        preview.BackgroundColor3 = col
        hexInput.Text = '#' .. col:ToHex()
        rgbInput.Text = Color.ToRGBString(col)

        for _, data in sliders do
            if data.name == 'Saturation' then
                data.gradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromHSV(self.Hue, 1, 1))
            elseif data.name == 'Vibrance' then
                data.gradient.Color = ColorSequence.new(Color3.new(0, 0, 0), Color3.fromHSV(self.Hue, self.Sat, 1))
            elseif data.name == 'Opacity' then
                data.gradient.Color = ColorSequence.new(Color3.new(0, 0, 0), Color3.fromHSV(self.Hue, self.Sat, self.Value))
            end

            local frac = data.name == 'Hue' and self.Hue
                or data.name == 'Saturation' and self.Sat
                or data.name == 'Vibrance' and self.Value
                or self.Opacity
            data.fill.Size = UDim2.fromScale(math.clamp(frac, 0.04, 0.96), 1)
        end

        optionsettings.Function(self.Hue, self.Sat, self.Value, self.Opacity)
    end

    function optionapi:SetValueRGB(color, transparency)
        local h, s, v = Color3.toHSV(color)
        self:SetValue(h, s, v, transparency and (1 - transparency) or nil)
    end

    function optionapi:Toggle()
        for _, data in sliders do
            data.slider.Visible = not data.slider.Visible
        end
        hexInput.Visible = sliders[1] and sliders[1].slider.Visible or false
        rgbInput.Visible = hexInput.Visible
    end

    function optionapi:Save(tab)
        tab[optionsettings.Name] = {
            Hue = self.Hue, Sat = self.Sat,
            Value = self.Value, Opacity = self.Opacity,
            Rainbow = self.Rainbow
        }
    end

    function optionapi:Load(tab)
        self:SetValue(tab.Hue, tab.Sat, tab.Value, tab.Opacity)
        self.Rainbow = tab.Rainbow or false
    end

    function optionapi:Color(hue, sat, val, rainbowcheck)
        if rainbowcheck then
            self:SetValue(hue, sat, val)
        end
    end

    -- Header click toggles sliders
    header.MouseButton1Click:Connect(function()
        Library.Sound:Click()
        optionapi:Toggle()
    end)

    -- Hex input
    hexInput.FocusLost:Connect(function(enter)
        if enter then
            local ok, col = pcall(Color3.fromHex, hexInput.Text)
            if ok and typeof(col) == 'Color3' then
                local h, s, v = Color3.toHSV(col)
                optionapi:SetValue(h, s, v)
            end
        end
    end)

    -- RGB input
    rgbInput.FocusLost:Connect(function(enter)
        if enter then
            local r, g, b = rgbInput.Text:match('(%d+),%s*(%d+),%s*(%d+)')
            if r and g and b then
                local h, s, v = Color3.toHSV(Color3.fromRGB(tonumber(r), tonumber(g), tonumber(b)))
                optionapi:SetValue(h, s, v)
            end
        end
    end)

    header.MouseEnter:Connect(function()
        Tween:Play(header, Palette.TweenSmooth, {TextColor3 = Palette.Text})
    end)
    header.MouseLeave:Connect(function()
        Tween:Play(header, Palette.TweenSmooth, {TextColor3 = Color.Dark(Palette.Text, 0.16)})
    end)

    optionapi.Object = header
    api.Options[optionsettings.Name] = optionapi
    return optionapi
end
