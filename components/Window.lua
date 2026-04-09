--[[
    PealzwareUI / components / Window.lua
    Main settings window with sidebar category buttons, settings panes,
    GUI color slider, and overlay bar.
    Extracted from modern.lua's CreateGUI (~line 2952).
]]

return function(Library)
    local Palette  = Library.Palette
    local Color    = Library.Color
    local Tween    = Library.Tween
    local Utility  = Library.Utility
    local Assets   = Library.Assets
    local Controls = Library.Controls

    local categoryapi = {
        Type = 'MainWindow',
        Buttons = {},
        Options = {},
    }

    -- ── Main window frame ────────────────────
    local window = Instance.new('TextButton')
    window.Name = 'GUICategory'
    window.Position = UDim2.fromOffset(6, 60)
    window.BackgroundColor3 = Color.Dark(Palette.Main, 0.02)
    window.AutoButtonColor = false
    window.Text = ''
    window.Parent = Library.ClickGui
    Utility.AddBlur(window)
    Utility.AddCorner(window)
    Utility.MakeDraggable(window)

    -- ── Logo ─────────────────────────────────
    local logo = Instance.new('ImageLabel')
    logo.Name = 'Logo'
    logo.Size = UDim2.fromOffset(62, 18)
    logo.Position = UDim2.fromOffset(11, 10)
    logo.BackgroundTransparency = 1
    logo.Image = Assets.Get('guivape')
    logo.ImageColor3 = select(3, Palette.Main:ToHSV()) > 0.5 and Palette.Text or Color3.new(1, 1, 1)
    logo.Parent = window

    local logov4 = Instance.new('ImageLabel')
    logov4.Name = 'V4Logo'
    logov4.Size = UDim2.fromOffset(28, 16)
    logov4.Position = UDim2.new(1, 1, 0, 1)
    logov4.BackgroundTransparency = 1
    logov4.Image = Assets.Get('guiv4')
    logov4.Parent = logo

    -- ── Children list ────────────────────────
    local children = Instance.new('Frame')
    children.Name = 'Children'
    children.Size = UDim2.new(1, 0, 1, -33)
    children.Position = UDim2.fromOffset(0, 37)
    children.BackgroundTransparency = 1
    children.Parent = window

    local windowlist = Instance.new('UIListLayout')
    windowlist.SortOrder = Enum.SortOrder.LayoutOrder
    windowlist.HorizontalAlignment = Enum.HorizontalAlignment.Center
    windowlist.Parent = children

    -- ── Settings gear ────────────────────────
    local settingsbutton = Instance.new('TextButton')
    settingsbutton.Name = 'Settings'
    settingsbutton.Size = UDim2.fromOffset(40, 40)
    settingsbutton.Position = UDim2.new(1, -40, 0, 0)
    settingsbutton.BackgroundTransparency = 1
    settingsbutton.Text = ''
    settingsbutton.Parent = window
    Utility.AddTooltip(settingsbutton, 'Open settings')

    local settingsicon = Instance.new('ImageLabel')
    settingsicon.Size = UDim2.fromOffset(14, 14)
    settingsicon.Position = UDim2.fromOffset(15, 12)
    settingsicon.BackgroundTransparency = 1
    settingsicon.Image = Assets.Get('guisettings')
    settingsicon.ImageColor3 = Color.Light(Palette.Main, 0.37)
    settingsicon.Parent = settingsbutton

    local settingsScale = Instance.new('UIScale')
    settingsScale.Scale = 1
    settingsScale.Parent = settingsicon

    -- ── Settings pane ────────────────────────
    local settingspane = Instance.new('TextButton')
    settingspane.Size = UDim2.fromScale(1, 1)
    settingspane.BackgroundColor3 = Color.Dark(Palette.Main, 0.02)
    settingspane.AutoButtonColor = false
    settingspane.Visible = false
    settingspane.Text = ''
    settingspane.Parent = window
    Utility.AddCorner(settingspane)

    local settingsTitle = Instance.new('TextLabel')
    settingsTitle.Name = 'Title'
    settingsTitle.Size = UDim2.new(1, -36, 0, 20)
    settingsTitle.Position = UDim2.fromOffset(math.abs(settingsTitle.Size.X.Offset), 11)
    settingsTitle.BackgroundTransparency = 1
    settingsTitle.Text = 'Settings'
    settingsTitle.TextXAlignment = Enum.TextXAlignment.Left
    settingsTitle.TextColor3 = Palette.Text
    settingsTitle.TextSize = 13
    settingsTitle.FontFace = Palette.Font
    settingsTitle.Parent = settingspane

    local close = Utility.AddCloseButton(settingspane)
    local back = Instance.new('ImageButton')
    back.Name = 'Back'
    back.Size = UDim2.fromOffset(16, 16)
    back.Position = UDim2.fromOffset(11, 13)
    back.BackgroundTransparency = 1
    back.Image = Assets.Get('back')
    back.ImageColor3 = Color.Light(Palette.Main, 0.37)
    back.Parent = settingspane

    local settingsversion = Instance.new('TextLabel')
    settingsversion.Name = 'Version'
    settingsversion.Size = UDim2.new(1, 0, 0, 16)
    settingsversion.Position = UDim2.new(0, 0, 1, -16)
    settingsversion.BackgroundTransparency = 1
    settingsversion.Text = Library.Name .. ' ' .. (Library.Version or '') .. ' '
    settingsversion.TextColor3 = Color.Dark(Palette.Text, 0.43)
    settingsversion.TextXAlignment = Enum.TextXAlignment.Right
    settingsversion.TextSize = 10
    settingsversion.FontFace = Palette.Font
    settingsversion.Parent = settingspane

    local settingschildren = Instance.new('Frame')
    settingschildren.Name = 'Children'
    settingschildren.Size = UDim2.new(1, 0, 1, -57)
    settingschildren.Position = UDim2.fromOffset(0, 41)
    settingschildren.BackgroundColor3 = Palette.Main
    settingschildren.BorderSizePixel = 0
    settingschildren.Parent = settingspane

    local settingswindowlist = Instance.new('UIListLayout')
    settingswindowlist.SortOrder = Enum.SortOrder.LayoutOrder
    settingswindowlist.HorizontalAlignment = Enum.HorizontalAlignment.Center
    settingswindowlist.Parent = settingschildren

    categoryapi.Object = window

    -- ── CreateButton (sidebar entry) ─────────
    function categoryapi:CreateButton(buttonsettings)
        local optionapi = {
            Enabled = false,
            Index = Utility.GetTableSize(categoryapi.Buttons),
        }

        local button = Instance.new('TextButton')
        button.Name = buttonsettings.Name
        button.Size = UDim2.fromOffset(220, 40)
        button.BackgroundColor3 = Palette.Main
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.Text = (buttonsettings.Icon and '                                 ' or '             ')
            .. buttonsettings.Name
        button.TextXAlignment = Enum.TextXAlignment.Left
        button.TextColor3 = Color.Dark(Palette.Text, 0.16)
        button.TextSize = 14
        button.FontFace = Palette.Font
        button.Parent = children

        local buttonStroke = Instance.new('UIStroke')
        buttonStroke.Color = Palette.Text
        buttonStroke.Transparency = 1
        buttonStroke.Thickness = 1
        buttonStroke.Parent = button

        local buttonLine = Instance.new('Frame')
        buttonLine.Name = 'AccentLine'
        buttonLine.AnchorPoint = Vector2.new(0, 0.5)
        buttonLine.Position = UDim2.new(0, 0, 0.5, 0)
        buttonLine.Size = UDim2.fromOffset(0, 22)
        buttonLine.BackgroundColor3 = Palette.AccentColor
        buttonLine.BackgroundTransparency = 1
        buttonLine.BorderSizePixel = 0
        buttonLine.Parent = button
        Utility.AddCorner(buttonLine, UDim.new(1, 0))

        local buttonicon
        if buttonsettings.Icon then
            buttonicon = Instance.new('ImageLabel')
            buttonicon.Name = 'Icon'
            buttonicon.Size = buttonsettings.Size
            buttonicon.Position = UDim2.fromOffset(13, 13)
            buttonicon.BackgroundTransparency = 1
            buttonicon.Image = buttonsettings.Icon
            buttonicon.ImageColor3 = Color.Dark(Palette.Text, 0.16)
            buttonicon.Parent = button
        end

        local buttonArrow = Instance.new('ImageLabel')
        buttonArrow.Name = 'Arrow'
        buttonArrow.Size = UDim2.fromOffset(4, 8)
        buttonArrow.Position = UDim2.new(1, -20, 0, 16)
        buttonArrow.BackgroundTransparency = 1
        buttonArrow.Image = Assets.Get('expandright')
        buttonArrow.ImageColor3 = Color.Light(Palette.Main, 0.37)
        buttonArrow.Parent = button

        optionapi.Name = buttonsettings.Name
        optionapi.Icon = buttonicon
        optionapi.Object = button

        function optionapi:Toggle()
            self.Enabled = not self.Enabled
            local accentColor = Library.GUIColor and Color3.fromHSV(
                Library.GUIColor.Hue, Library.GUIColor.Sat, Library.GUIColor.Value
            ) or Palette.AccentColor

            Tween:Play(buttonArrow, Palette.TweenSmooth, {
                Position = UDim2.new(1, self.Enabled and -14 or -20, 0, 16),
            })
            Tween:Play(buttonStroke, Palette.TweenSmooth, {
                Transparency = self.Enabled and 0.45 or 1,
                Color = self.Enabled and accentColor or Palette.Text,
            })
            Tween:Play(buttonLine, Palette.TweenSmooth, {
                BackgroundColor3 = accentColor,
                BackgroundTransparency = self.Enabled and 0.12 or 1,
                Size = UDim2.fromOffset(self.Enabled and 3 or 0, self.Enabled and 24 or 22),
            })
            button.TextColor3 = self.Enabled and accentColor or Palette.Text
            if buttonicon then
                buttonicon.ImageColor3 = button.TextColor3
                Tween:Play(buttonicon, Palette.TweenSmooth, {
                    Position = UDim2.fromOffset(self.Enabled and 16 or 13, 13),
                })
            end
            button.BackgroundColor3 = Palette.Main
            buttonsettings.Window.Visible = self.Enabled
        end

        optionapi.ToggleButton = function()
            optionapi:Toggle()
        end

        button.MouseEnter:Connect(function()
            if not optionapi.Enabled then
                Tween:Play(buttonStroke, Palette.TweenSmooth, {
                    Transparency = 0.18,
                })
                Tween:Play(buttonLine, Palette.TweenSmooth, {
                    BackgroundTransparency = 0.2,
                    Size = UDim2.fromOffset(3, 22),
                })
                Tween:Play(buttonArrow, Palette.TweenSmooth, {
                    Position = UDim2.new(1, -16, 0, 16),
                })
                button.TextColor3 = Palette.Text
                if buttonicon then
                    buttonicon.ImageColor3 = Palette.Text
                    Tween:Play(buttonicon, Palette.TweenSmooth, {
                        Position = UDim2.fromOffset(16, 13),
                    })
                end
            end
        end)
        button.MouseLeave:Connect(function()
            if not optionapi.Enabled then
                Tween:Play(buttonStroke, Palette.TweenSmooth, {
                    Transparency = 1,
                })
                Tween:Play(buttonLine, Palette.TweenSmooth, {
                    BackgroundTransparency = 1,
                    Size = UDim2.fromOffset(0, 22),
                })
                Tween:Play(buttonArrow, Palette.TweenSmooth, {
                    Position = UDim2.new(1, -20, 0, 16),
                })
                button.TextColor3 = Color.Dark(Palette.Text, 0.16)
                if buttonicon then
                    buttonicon.ImageColor3 = Color.Dark(Palette.Text, 0.16)
                    Tween:Play(buttonicon, Palette.TweenSmooth, {
                        Position = UDim2.fromOffset(13, 13),
                    })
                end
            end
        end)
        button.MouseButton1Click:Connect(function()
            optionapi:Toggle()
        end)

        categoryapi.Buttons[buttonsettings.Name] = optionapi
        return optionapi
    end

    -- ── CreateDivider ────────────────────────
    function categoryapi:CreateDivider(text)
        return Controls.Divider(children, text, Library)
    end

    -- ── CreateSettingsDivider ────────────────
    function categoryapi:CreateSettingsDivider()
        Controls.Divider(settingschildren, nil, Library)
    end

    -- ── CreateSettingsPane ───────────────────
    function categoryapi:CreateSettingsPane(panesettings)
        local optionapi = {}

        local panebutton = Instance.new('TextButton')
        panebutton.Name = panesettings.Name
        panebutton.Size = UDim2.fromOffset(220, 40)
        panebutton.BackgroundColor3 = Palette.Main
        panebutton.BorderSizePixel = 0
        panebutton.AutoButtonColor = false
        panebutton.Text = '          ' .. panesettings.Name
        panebutton.TextXAlignment = Enum.TextXAlignment.Left
        panebutton.TextColor3 = Color.Dark(Palette.Text, 0.16)
        panebutton.TextSize = 14
        panebutton.FontFace = Palette.Font
        panebutton.Parent = settingschildren

        local paneStroke = Instance.new('UIStroke')
        paneStroke.Color = Palette.Text
        paneStroke.Transparency = 1
        paneStroke.Thickness = 1
        paneStroke.Parent = panebutton

        local paneLine = Instance.new('Frame')
        paneLine.Name = 'AccentLine'
        paneLine.AnchorPoint = Vector2.new(0, 0.5)
        paneLine.Position = UDim2.new(0, 0, 0.5, 0)
        paneLine.Size = UDim2.fromOffset(0, 22)
        paneLine.BackgroundColor3 = Palette.AccentColor
        paneLine.BackgroundTransparency = 1
        paneLine.BorderSizePixel = 0
        paneLine.Parent = panebutton
        Utility.AddCorner(paneLine, UDim.new(1, 0))

        local paneArrow = Instance.new('ImageLabel')
        paneArrow.Name = 'Arrow'
        paneArrow.Size = UDim2.fromOffset(4, 8)
        paneArrow.Position = UDim2.new(1, -20, 0, 16)
        paneArrow.BackgroundTransparency = 1
        paneArrow.Image = Assets.Get('expandright')
        paneArrow.ImageColor3 = Color.Light(Palette.Main, 0.37)
        paneArrow.Parent = panebutton

        local paneFrame = Instance.new('TextButton')
        paneFrame.Size = UDim2.fromScale(1, 1)
        paneFrame.BackgroundColor3 = Palette.Main
        paneFrame.AutoButtonColor = false
        paneFrame.Visible = false
        paneFrame.Text = ''
        paneFrame.Parent = window
        Utility.AddCorner(paneFrame)

        local paneTitle = Instance.new('TextLabel')
        paneTitle.Name = 'Title'
        paneTitle.Size = UDim2.new(1, -36, 0, 20)
        paneTitle.Position = UDim2.fromOffset(math.abs(paneTitle.Size.X.Offset), 11)
        paneTitle.BackgroundTransparency = 1
        paneTitle.Text = panesettings.Name
        paneTitle.TextXAlignment = Enum.TextXAlignment.Left
        paneTitle.TextColor3 = Palette.Text
        paneTitle.TextSize = 13
        paneTitle.FontFace = Palette.Font
        paneTitle.Parent = paneFrame

        local paneClose = Utility.AddCloseButton(paneFrame)
        local paneBack = Instance.new('ImageButton')
        paneBack.Name = 'Back'
        paneBack.Size = UDim2.fromOffset(16, 16)
        paneBack.Position = UDim2.fromOffset(11, 13)
        paneBack.BackgroundTransparency = 1
        paneBack.Image = Assets.Get('back')
        paneBack.ImageColor3 = Color.Light(Palette.Main, 0.37)
        paneBack.Parent = paneFrame

        local paneChildren = Instance.new('Frame')
        paneChildren.Name = 'Children'
        paneChildren.Size = UDim2.new(1, 0, 1, -57)
        paneChildren.Position = UDim2.fromOffset(0, 41)
        paneChildren.BackgroundColor3 = Palette.Main
        paneChildren.BorderSizePixel = 0
        paneChildren.Parent = paneFrame

        local paneDivider = Instance.new('Frame')
        paneDivider.Name = 'Divider'
        paneDivider.Size = UDim2.new(1, 0, 0, 1)
        paneDivider.BackgroundColor3 = Color3.new(1, 1, 1)
        paneDivider.BackgroundTransparency = 0.928
        paneDivider.BorderSizePixel = 0
        paneDivider.Parent = paneChildren

        local paneLayout = Instance.new('UIListLayout')
        paneLayout.SortOrder = Enum.SortOrder.LayoutOrder
        paneLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        paneLayout.Parent = paneChildren

        -- Add all control factories to this pane
        for controlName, controlFactory in Controls do
            optionapi['Create' .. controlName] = function(_, settings)
                return controlFactory(settings, paneChildren, categoryapi, Library)
            end
        end

        paneBack.MouseEnter:Connect(function()
            paneBack.ImageColor3 = Palette.Text
        end)
        paneBack.MouseLeave:Connect(function()
            paneBack.ImageColor3 = Color.Light(Palette.Main, 0.37)
        end)
        paneBack.MouseButton1Click:Connect(function()
            paneFrame.Visible = false
        end)
        panebutton.MouseEnter:Connect(function()
            Tween:Play(paneStroke, Palette.TweenSmooth, {
                Transparency = 0.18,
            })
            Tween:Play(paneLine, Palette.TweenSmooth, {
                BackgroundTransparency = 0.2,
                Size = UDim2.fromOffset(3, 22),
            })
            Tween:Play(paneArrow, Palette.TweenSmooth, {
                Position = UDim2.new(1, -16, 0, 16),
            })
            panebutton.TextColor3 = Palette.Text
        end)
        panebutton.MouseLeave:Connect(function()
            Tween:Play(paneStroke, Palette.TweenSmooth, {
                Transparency = 1,
            })
            Tween:Play(paneLine, Palette.TweenSmooth, {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(0, 22),
            })
            Tween:Play(paneArrow, Palette.TweenSmooth, {
                Position = UDim2.new(1, -20, 0, 16),
            })
            panebutton.TextColor3 = Color.Dark(Palette.Text, 0.16)
        end)
        panebutton.MouseButton1Click:Connect(function()
            paneFrame.Visible = true
        end)
        paneClose.MouseButton1Click:Connect(function()
            paneFrame.Visible = false
        end)

        return optionapi
    end

    -- ── Settings button events ───────────────
    back.MouseEnter:Connect(function()
        back.ImageColor3 = Palette.Text
    end)
    back.MouseLeave:Connect(function()
        back.ImageColor3 = Color.Light(Palette.Main, 0.37)
    end)
    back.MouseButton1Click:Connect(function()
        settingspane.Visible = false
    end)
    close.MouseButton1Click:Connect(function()
        settingspane.Visible = false
    end)
    settingsbutton.MouseEnter:Connect(function()
        Tween:Play(settingsicon, Palette.TweenSmooth, {
            ImageColor3 = Palette.Text,
            Rotation = 14,
        })
        Tween:Play(settingsScale, Palette.TweenBounce, {
            Scale = 1.08,
        })
    end)
    settingsbutton.MouseLeave:Connect(function()
        Tween:Play(settingsicon, Palette.TweenSmooth, {
            ImageColor3 = Color.Light(Palette.Main, 0.37),
            Rotation = 0,
        })
        Tween:Play(settingsScale, Palette.TweenSmooth, {
            Scale = 1,
        })
    end)
    settingsbutton.MouseButton1Click:Connect(function()
        settingspane.Visible = true
    end)

    -- Auto-resize
    windowlist:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
        window.Size = UDim2.fromOffset(220, 42 + windowlist.AbsoluteContentSize.Y)
    end)

    Library.Categories.Main = categoryapi

    return categoryapi
end
