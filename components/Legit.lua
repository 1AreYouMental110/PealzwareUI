--[[
    PealzwareUI / components / Legit.lua
    Separate window for "legit" style modules with card layout and
    per-module settings drawers.
]]

return function(Library)
    local Palette = Library.Palette
    local Color = Library.Color
    local Tween = Library.Tween
    local Utility = Library.Utility
    local Assets = Library.Assets
    local Controls = Library.Controls

    local legitapi = {
        Modules = {},
    }

    local window = Instance.new('Frame')
    window.Name = 'LegitGUI'
    window.Size = UDim2.fromOffset(700, 389)
    window.Position = UDim2.new(0.5, -350, 0.5, -194)
    window.BackgroundColor3 = Palette.Main
    window.Visible = false
    window.Parent = Library.ScaledGui
    Utility.AddBlur(window)
    Utility.AddCorner(window)
    Utility.MakeDraggable(window)

    local modal = Instance.new('TextButton')
    modal.BackgroundTransparency = 1
    modal.Text = ''
    modal.Modal = true
    modal.Parent = window

    local icon = Instance.new('ImageLabel')
    icon.Name = 'Icon'
    icon.Size = UDim2.fromOffset(16, 16)
    icon.Position = UDim2.fromOffset(18, 13)
    icon.BackgroundTransparency = 1
    icon.Image = Assets.Get('legittab')
    icon.ImageColor3 = Palette.Text
    icon.Parent = window

    local title = Instance.new('TextLabel')
    title.Size = UDim2.new(1, -70, 0, 22)
    title.Position = UDim2.fromOffset(42, 11)
    title.BackgroundTransparency = 1
    title.Text = 'Legit'
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = Palette.Text
    title.TextSize = 14
    title.FontFace = Palette.FontSemiBold or Palette.Font
    title.Parent = window

    local close = Utility.AddCloseButton(window)

    local children = Instance.new('ScrollingFrame')
    children.Name = 'Children'
    children.Size = UDim2.fromOffset(684, 340)
    children.Position = UDim2.fromOffset(14, 41)
    children.BackgroundTransparency = 1
    children.BorderSizePixel = 0
    children.ScrollBarThickness = 2
    children.ScrollBarImageTransparency = 0.75
    children.CanvasSize = UDim2.new()
    children.Parent = window

    local windowlist = Instance.new('UIGridLayout')
    windowlist.SortOrder = Enum.SortOrder.LayoutOrder
    windowlist.FillDirectionMaxCells = 4
    windowlist.CellSize = UDim2.fromOffset(163, 114)
    windowlist.CellPadding = UDim2.fromOffset(6, 5)
    windowlist.Parent = children

    function legitapi:CreateModule(modulesettings)
        modulesettings.Function = Library.HookCallback(modulesettings.Function, modulesettings)
        modulesettings.Function = modulesettings.Function or function() end

        Library:Remove(modulesettings.Name)

        local moduleapi = {
            Enabled = false,
            Options = {},
            Name = modulesettings.Name,
            Legit = true,
        }
        Utility.AddMaid(moduleapi)

        local module = Instance.new('TextButton')
        module.Name = modulesettings.Name
        module.BackgroundColor3 = Color.Light(Palette.Main, 0.02)
        module.Text = ''
        module.AutoButtonColor = false
        module.Parent = children
        Utility.AddTooltip(module, modulesettings.Tooltip)
        Utility.AddCorner(module)

        local moduleStroke = Instance.new('UIStroke')
        moduleStroke.Color = Color.Light(Palette.Main, 0.1)
        moduleStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        moduleStroke.Parent = module

        local titleLabel = Instance.new('TextLabel')
        titleLabel.Name = 'Title'
        titleLabel.Size = UDim2.new(1, -16, 0, 20)
        titleLabel.Position = UDim2.fromOffset(16, 81)
        titleLabel.BackgroundTransparency = 1
        titleLabel.Text = modulesettings.Name
        titleLabel.TextXAlignment = Enum.TextXAlignment.Left
        titleLabel.TextColor3 = Color.Dark(Palette.Text, 0.31)
        titleLabel.TextSize = 13
        titleLabel.FontFace = Palette.Font
        titleLabel.Parent = module

        local knob = Instance.new('Frame')
        knob.Name = 'Knob'
        knob.Size = UDim2.fromOffset(22, 12)
        knob.Position = UDim2.new(1, -57, 0, 14)
        knob.BackgroundColor3 = Color.Light(Palette.Main, 0.14)
        knob.BorderSizePixel = 0
        knob.Parent = module
        Utility.AddCorner(knob, UDim.new(1, 0))

        local knobmain = Instance.new('Frame')
        knobmain.Size = UDim2.fromOffset(8, 8)
        knobmain.Position = UDim2.fromOffset(2, 2)
        knobmain.BackgroundColor3 = Palette.Main
        knobmain.BorderSizePixel = 0
        knobmain.Parent = knob
        Utility.AddCorner(knobmain, UDim.new(1, 0))

        local dotsbutton = Instance.new('TextButton')
        dotsbutton.Name = 'Dots'
        dotsbutton.Size = UDim2.fromOffset(14, 24)
        dotsbutton.Position = UDim2.new(1, -27, 0, 8)
        dotsbutton.BackgroundTransparency = 1
        dotsbutton.Text = ''
        dotsbutton.Parent = module

        local dots = Instance.new('ImageLabel')
        dots.Name = 'Dots'
        dots.Size = UDim2.fromOffset(2, 12)
        dots.Position = UDim2.fromOffset(6, 6)
        dots.BackgroundTransparency = 1
        dots.Image = Assets.Get('dots')
        dots.ImageColor3 = Color.Light(Palette.Main, 0.37)
        dots.Parent = dotsbutton

        local shadow = Instance.new('TextButton')
        shadow.Name = 'Shadow'
        shadow.Size = UDim2.new(1, 0, 1, -5)
        shadow.BackgroundColor3 = Color3.new()
        shadow.BackgroundTransparency = 1
        shadow.AutoButtonColor = false
        shadow.ClipsDescendants = true
        shadow.Visible = false
        shadow.Text = ''
        shadow.Parent = window
        Utility.AddCorner(shadow)

        local settingspane = Instance.new('TextButton')
        settingspane.Size = UDim2.new(0, 220, 1, 0)
        settingspane.Position = UDim2.fromScale(1, 0)
        settingspane.BackgroundColor3 = Palette.Main
        settingspane.AutoButtonColor = false
        settingspane.Text = ''
        settingspane.Parent = shadow
        Utility.AddCorner(settingspane)

        local settingstitle = Instance.new('TextLabel')
        settingstitle.Name = 'Title'
        settingstitle.Size = UDim2.new(1, -36, 0, 20)
        settingstitle.Position = UDim2.fromOffset(36, 12)
        settingstitle.BackgroundTransparency = 1
        settingstitle.Text = modulesettings.Name
        settingstitle.TextXAlignment = Enum.TextXAlignment.Left
        settingstitle.TextColor3 = Color.Dark(Palette.Text, 0.16)
        settingstitle.TextSize = 13
        settingstitle.FontFace = Palette.Font
        settingstitle.Parent = settingspane

        local back = Instance.new('ImageButton')
        back.Name = 'Back'
        back.Size = UDim2.fromOffset(16, 16)
        back.Position = UDim2.fromOffset(11, 13)
        back.BackgroundTransparency = 1
        back.Image = Assets.Get('back')
        back.ImageColor3 = Color.Light(Palette.Main, 0.37)
        back.Parent = settingspane

        local settingschildren = Instance.new('ScrollingFrame')
        settingschildren.Name = 'Children'
        settingschildren.Size = UDim2.new(1, 0, 1, -45)
        settingschildren.Position = UDim2.fromOffset(0, 41)
        settingschildren.BackgroundColor3 = Palette.Main
        settingschildren.BorderSizePixel = 0
        settingschildren.ScrollBarThickness = 2
        settingschildren.ScrollBarImageTransparency = 0.75
        settingschildren.CanvasSize = UDim2.new()
        settingschildren.Parent = settingspane

        local settingswindowlist = Instance.new('UIListLayout')
        settingswindowlist.SortOrder = Enum.SortOrder.LayoutOrder
        settingswindowlist.HorizontalAlignment = Enum.HorizontalAlignment.Center
        settingswindowlist.Parent = settingschildren

        if modulesettings.Size then
            local modulechildren = Instance.new('Frame')
            modulechildren.Size = modulesettings.Size
            modulechildren.BackgroundTransparency = 1
            modulechildren.Visible = false
            modulechildren.Parent = Library.ScaledGui
            Utility.MakeDraggable(modulechildren)

            local objectstroke = Instance.new('UIStroke')
            objectstroke.Color = Palette.AccentColor
            objectstroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            objectstroke.Thickness = 1
            objectstroke.Parent = modulechildren

            moduleapi.Children = modulechildren
        end

        function moduleapi:Toggle()
            self.Enabled = not self.Enabled

            if self.Children then
                self.Children.Visible = self.Enabled and (window.Visible or not Library.ClickGui.Visible)
            end

            Tween:Play(titleLabel, Palette.TweenSmooth, {
                TextColor3 = self.Enabled and Color.Light(Palette.Text, 0.2) or Color.Dark(Palette.Text, 0.31),
            })
            Tween:Play(module, Palette.TweenSmooth, {
                BackgroundColor3 = self.Enabled and Color.Light(Palette.Main, 0.05) or Color.Light(Palette.Main, 0.02),
            })
            Tween:Play(knob, Palette.TweenSmooth, {
                BackgroundColor3 = self.Enabled and Palette.AccentColor or Color.Light(Palette.Main, 0.14),
            })
            Tween:Play(knobmain, Palette.TweenSmooth, {
                Position = UDim2.fromOffset(self.Enabled and 12 or 2, 2),
                BackgroundColor3 = self.Enabled and Color3.new(1, 1, 1) or Palette.Main,
            })

            if not self.Enabled then
                for _, connection in self.Connections do
                    connection:Disconnect()
                end
                table.clear(self.Connections)
            end

            task.spawn(modulesettings.Function, self.Enabled)
        end

        for controlName, controlFactory in Controls do
            moduleapi['Create' .. controlName] = function(_, optionsettings)
                return controlFactory(optionsettings, settingschildren, moduleapi, Library)
            end
        end

        local function hideSettings()
            Tween:Play(shadow, Palette.Tween, {BackgroundTransparency = 1})
            Tween:Play(settingspane, Palette.Tween, {Position = UDim2.fromScale(1, 0)})
            task.delay(0.2, function()
                if shadow.Parent then
                    shadow.Visible = false
                end
            end)
        end

        local function showSettings()
            shadow.Visible = true
            Tween:Play(shadow, Palette.Tween, {BackgroundTransparency = 0.5})
            Tween:Play(settingspane, Palette.Tween, {Position = UDim2.new(1, -220, 0, 0)})
        end

        back.MouseEnter:Connect(function()
            back.ImageColor3 = Palette.Text
        end)
        back.MouseLeave:Connect(function()
            back.ImageColor3 = Color.Light(Palette.Main, 0.37)
        end)
        back.MouseButton1Click:Connect(hideSettings)

        dotsbutton.MouseButton1Click:Connect(showSettings)
        dotsbutton.MouseEnter:Connect(function()
            dots.ImageColor3 = Palette.Text
        end)
        dotsbutton.MouseLeave:Connect(function()
            dots.ImageColor3 = Color.Light(Palette.Main, 0.37)
        end)

        module.MouseEnter:Connect(function()
            if not moduleapi.Enabled then
                Tween:Play(module, Palette.TweenSmooth, {
                    BackgroundColor3 = Color.Light(Palette.Main, 0.05),
                })
            end
        end)
        module.MouseLeave:Connect(function()
            if not moduleapi.Enabled then
                Tween:Play(module, Palette.TweenSmooth, {
                    BackgroundColor3 = Color.Light(Palette.Main, 0.02),
                })
            end
        end)
        module.MouseButton1Click:Connect(function()
            moduleapi:Toggle()
        end)
        module.MouseButton2Click:Connect(showSettings)
        shadow.MouseButton1Click:Connect(hideSettings)

        settingswindowlist:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
            settingschildren.CanvasSize = UDim2.fromOffset(0, settingswindowlist.AbsoluteContentSize.Y)
        end)

        moduleapi.Object = module
        legitapi.Modules[modulesettings.Name] = moduleapi

        local sorting = {}
        for name in legitapi.Modules do
            table.insert(sorting, name)
        end
        table.sort(sorting)

        for index, name in sorting do
            legitapi.Modules[name].Object.LayoutOrder = index
        end

        return moduleapi
    end

    close.MouseButton1Click:Connect(function()
        window.Visible = false
        Library.ClickGui.Visible = true
    end)

    Library:GiveSignal(Library.ClickGui:GetPropertyChangedSignal('Visible'):Connect(function()
        if window.Visible then
            for _, module in legitapi.Modules do
                if module.Children then
                    module.Children.Visible = module.Enabled and window.Visible
                end
            end
        end
    end))

    window:GetPropertyChangedSignal('Visible'):Connect(function()
        if Library.GUIColor then
            Library:UpdateGUI(Library.GUIColor.Hue, Library.GUIColor.Sat, Library.GUIColor.Value)
        end
        for _, module in legitapi.Modules do
            if module.Children then
                module.Children.Visible = module.Enabled and window.Visible
            end
        end
    end)

    windowlist:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
        children.CanvasSize = UDim2.fromOffset(0, windowlist.AbsoluteContentSize.Y)
    end)

    legitapi.Window = window
    table.insert(Library.Windows, window)
    Library.Legit = legitapi

    return legitapi
end
