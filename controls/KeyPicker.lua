--[[
    PealzwareUI / controls / KeyPicker.lua
    Keybind picker with mode selection (Always/Toggle/Hold).
    Ported from LinoraLib's AddKeyPicker with modern.lua visual style.
]]

return function(optionsettings, children, api, Library)
    local Palette  = Library.Palette
    local Color    = Library.Color
    local Tween    = Library.Tween
    local Utility  = Library.Utility
    local Services = Library.Services

    local optionapi = {
        Type = 'KeyPicker',
        Value = optionsettings.Default or 'None',
        Toggled = false,
        Mode = optionsettings.Mode or 'Toggle',
        Callback = optionsettings.Callback or function() end,
        ChangedCallback = optionsettings.ChangedCallback or function() end,
        SyncToggleState = optionsettings.SyncToggleState or false,
    }

    local Modes = optionsettings.Modes or {'Always', 'Toggle', 'Hold'}
    if optionapi.SyncToggleState then
        Modes = {'Toggle'}
        optionapi.Mode = 'Toggle'
    end

    local container = Instance.new('TextButton')
    container.Name = (optionsettings.Name or 'Key') .. 'KeyPicker'
    container.Size = UDim2.new(1, 0, 0, 30)
    container.BackgroundColor3 = Color.Dark(children.BackgroundColor3, optionsettings.Darker and 0.02 or 0)
    container.BorderSizePixel = 0
    container.AutoButtonColor = false
    container.Visible = optionsettings.Visible == nil or optionsettings.Visible
    container.Text = ''
    container.Parent = children

    local title = Instance.new('TextLabel')
    title.Size = UDim2.new(0.6, 0, 0, 30)
    title.Position = UDim2.fromOffset(10, 0)
    title.BackgroundTransparency = 1
    title.Text = optionsettings.Text or optionsettings.Name or 'Keybind'
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = Color.Dark(Palette.Text, 0.16)
    title.TextSize = 13
    title.FontFace = Palette.Font
    title.Parent = container

    local keyDisplay = Instance.new('TextButton')
    keyDisplay.Size = UDim2.fromOffset(40, 18)
    keyDisplay.Position = UDim2.new(1, -48, 0, 6)
    keyDisplay.BackgroundColor3 = Color.Light(Palette.Main, 0.08)
    keyDisplay.BorderSizePixel = 0
    keyDisplay.AutoButtonColor = false
    keyDisplay.Text = optionapi.Value
    keyDisplay.TextColor3 = Color.Dark(Palette.Text, 0.2)
    keyDisplay.TextSize = 11
    keyDisplay.FontFace = Palette.Font
    keyDisplay.Parent = container
    Utility.AddCorner(keyDisplay, UDim.new(0, 4))

    -- Mode selector (shows on right-click)
    local modeFrame = Instance.new('Frame')
    modeFrame.Size = UDim2.fromOffset(60, #Modes * 20)
    modeFrame.BackgroundColor3 = Color.Light(Palette.Main, 0.06)
    modeFrame.BorderSizePixel = 0
    modeFrame.Visible = false
    modeFrame.ZIndex = 50
    modeFrame.Parent = container
    Utility.AddCorner(modeFrame, UDim.new(0, 4))

    local modeLayout = Instance.new('UIListLayout')
    modeLayout.SortOrder = Enum.SortOrder.LayoutOrder
    modeLayout.Parent = modeFrame

    for i, mode in Modes do
        local modeBtn = Instance.new('TextButton')
        modeBtn.Size = UDim2.new(1, 0, 0, 20)
        modeBtn.BackgroundTransparency = 1
        modeBtn.Text = mode
        modeBtn.TextSize = 12
        modeBtn.FontFace = Palette.Font
        modeBtn.TextColor3 = optionapi.Mode == mode and Palette.AccentColor or Palette.Text
        modeBtn.LayoutOrder = i
        modeBtn.ZIndex = 51
        modeBtn.Parent = modeFrame

        modeBtn.MouseButton1Click:Connect(function()
            optionapi.Mode = mode
            modeFrame.Visible = false
            for _, child in modeFrame:GetChildren() do
                if child:IsA('TextButton') then
                    child.TextColor3 = child.Text == mode and Palette.AccentColor or Palette.Text
                end
            end
        end)
    end

    -- ── API ───────────────────────────────────
    function optionapi:GetState()
        if self.Mode == 'Always' then return true end
        if self.Mode == 'Hold' then
            if self.Value == 'None' then return false end
            if self.Value == 'MB1' then
                return Services.InputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
            elseif self.Value == 'MB2' then
                return Services.InputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
            end
            local ok, result = pcall(function()
                return Services.InputService:IsKeyDown(Enum.KeyCode[self.Value])
            end)
            return ok and result or false
        end
        return self.Toggled
    end

    function optionapi:SetValue(data)
        self.Value = data[1] or 'None'
        self.Mode = data[2] or 'Toggle'
        keyDisplay.Text = self.Value
    end

    function optionapi:Save(tab)
        tab[optionsettings.Name or 'KeyPicker'] = {
            Key = self.Value, Mode = self.Mode
        }
    end

    function optionapi:Load(tab)
        self:SetValue({tab.Key, tab.Mode})
    end

    function optionapi:OnChanged(callback)
        self.ChangedCallback = callback
    end

    function optionapi:OnClick(callback)
        self.Clicked = callback
    end

    -- ── Picking logic ─────────────────────────
    local picking = false

    keyDisplay.MouseButton1Click:Connect(function()
        if picking then return end
        picking = true
        keyDisplay.Text = '...'

        local event
        event = Services.InputService.InputBegan:Connect(function(input)
            local key
            if input.UserInputType == Enum.UserInputType.Keyboard then
                key = input.KeyCode.Name
            elseif input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                key = 'MB1'
            elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
                key = 'MB2'
            end

            if key then
                picking = false
                optionapi.Value = key
                keyDisplay.Text = key
                Library.Sound:Click()
                pcall(optionapi.ChangedCallback, input.KeyCode or input.UserInputType)
                event:Disconnect()
            end
        end)
    end)

    keyDisplay.MouseButton2Click:Connect(function()
        modeFrame.Visible = not modeFrame.Visible
        modeFrame.Position = UDim2.fromOffset(
            keyDisplay.AbsolutePosition.X - container.AbsolutePosition.X + keyDisplay.AbsoluteSize.X + 4,
            keyDisplay.AbsolutePosition.Y - container.AbsolutePosition.Y
        )
    end)

    -- Global keybind listener
    Library.Registry:GiveSignal(Services.InputService.InputBegan:Connect(function(input)
        if picking then return end
        if optionapi.Mode == 'Toggle' then
            local key = optionapi.Value
            local match = false
            if key == 'MB1' and input.UserInputType == Enum.UserInputType.MouseButton1 then match = true
            elseif key == 'MB2' and input.UserInputType == Enum.UserInputType.MouseButton2 then match = true
            elseif input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode.Name == key then match = true end

            if match then
                optionapi.Toggled = not optionapi.Toggled
                pcall(optionapi.Callback, optionapi.Toggled)
                pcall(optionapi.Clicked, optionapi.Toggled)
            end
        end
    end))

    container.MouseEnter:Connect(function()
        Tween:Play(title, Palette.TweenSmooth, {TextColor3 = Palette.Text})
    end)
    container.MouseLeave:Connect(function()
        Tween:Play(title, Palette.TweenSmooth, {TextColor3 = Color.Dark(Palette.Text, 0.16)})
        modeFrame.Visible = false
    end)

    if optionsettings.Name then
        api.Options[optionsettings.Name] = optionapi
    end
    optionapi.Object = container
    return optionapi
end
