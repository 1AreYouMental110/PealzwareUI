--[[
    PealzwareUI / components / Overlay.lua
    Pin-able overlay window (visible even when main GUI is closed).
    Extracted from modern.lua's CreateOverlay (~line 4720).
]]

return function(categorysettings, Library)
    local Palette  = Library.Palette
    local Color    = Library.Color
    local Utility  = Library.Utility
    local Assets   = Library.Assets
    local Controls = Library.Controls

    local window
    local categoryapi
    categoryapi = {
        Type = 'Overlay',
        Expanded = false,
        Pinned = false,
        Options = {},
    }

    -- Create overlay toggle in the overlays bar
    if Library.Overlays then
        categoryapi.Button = Library.Overlays:CreateToggle({
            Name = categorysettings.Name,
            Function = function(callback)
                window.Visible = callback and (Library.ClickGui.Visible or categoryapi.Pinned)
                if not callback and categoryapi.Connections then
                    for _, v in categoryapi.Connections do
                        v:Disconnect()
                    end
                    table.clear(categoryapi.Connections)
                end
                if categorysettings.Function then
                    task.spawn(categorysettings.Function, callback)
                end
            end,
            Icon = categorysettings.Icon,
            Size = categorysettings.Size,
            Position = categorysettings.Position,
        })
    end

    -- ── Window ───────────────────────────────
    window = Instance.new('TextButton')
    window.Name = categorysettings.Name .. 'Overlay'
    window.Size = UDim2.fromOffset(categorysettings.CategorySize or 220, 41)
    window.Position = UDim2.fromOffset(240, 46)
    window.BackgroundColor3 = Palette.Main
    window.AutoButtonColor = false
    window.Visible = false
    window.Text = ''
    window.Parent = Library.ScaledGui
    local blur = Utility.AddBlur(window)
    Utility.AddCorner(window)
    Utility.MakeDraggable(window)

    local icon = Instance.new('ImageLabel')
    icon.Name = 'Icon'
    icon.Size = categorysettings.Size
    icon.Position = UDim2.fromOffset(12, (icon.Size.X.Offset > 14 and 14 or 13))
    icon.BackgroundTransparency = 1
    icon.Image = categorysettings.Icon
    icon.ImageColor3 = Palette.Text
    icon.Parent = window

    local title = Instance.new('TextLabel')
    title.Name = 'Title'
    title.Size = UDim2.new(1, -32, 0, 41)
    title.Position = UDim2.fromOffset(math.abs(title.Size.X.Offset), 0)
    title.BackgroundTransparency = 1
    title.Text = categorysettings.Name
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = Palette.Text
    title.TextSize = 13
    title.FontFace = Palette.Font
    title.Parent = window

    -- Pin button
    local pin = Instance.new('ImageButton')
    pin.Name = 'Pin'
    pin.Size = UDim2.fromOffset(16, 16)
    pin.Position = UDim2.new(1, -47, 0, 12)
    pin.BackgroundTransparency = 1
    pin.AutoButtonColor = false
    pin.Image = Assets.Get('pin')
    pin.ImageColor3 = Color.Dark(Palette.Text, 0.43)
    pin.Parent = window

    -- Dots (expand)
    local dotsbutton = Instance.new('TextButton')
    dotsbutton.Name = 'Dots'
    dotsbutton.Size = UDim2.fromOffset(17, 40)
    dotsbutton.Position = UDim2.new(1, -17, 0, 0)
    dotsbutton.BackgroundTransparency = 1
    dotsbutton.Text = ''
    dotsbutton.Parent = window

    local dots = Instance.new('ImageLabel')
    dots.Name = 'Dots'
    dots.Size = UDim2.fromOffset(3, 16)
    dots.Position = UDim2.fromOffset(4, 12)
    dots.BackgroundTransparency = 1
    dots.Image = Assets.Get('dots')
    dots.ImageColor3 = Color.Light(Palette.Main, 0.37)
    dots.Parent = dotsbutton

    -- Custom children area (below the window)
    local customchildren = Instance.new('Frame')
    customchildren.Name = 'CustomChildren'
    customchildren.Size = UDim2.new(1, 0, 0, 200)
    customchildren.Position = UDim2.fromScale(0, 1)
    customchildren.BackgroundTransparency = 1
    customchildren.Parent = window

    -- Scrollable children
    local children = Instance.new('ScrollingFrame')
    children.Name = 'Children'
    children.Size = UDim2.new(1, 0, 1, -41)
    children.Position = UDim2.fromOffset(0, 37)
    children.BackgroundColor3 = Color.Dark(Palette.Main, 0.02)
    children.BorderSizePixel = 0
    children.Visible = false
    children.ScrollBarThickness = 2
    children.ScrollBarImageTransparency = 0.75
    children.CanvasSize = UDim2.new()
    children.Parent = window

    local windowlist = Instance.new('UIListLayout')
    windowlist.SortOrder = Enum.SortOrder.LayoutOrder
    windowlist.HorizontalAlignment = Enum.HorizontalAlignment.Center
    windowlist.Parent = children

    Utility.AddMaid(categoryapi)

    -- ── API ──────────────────────────────────
    function categoryapi:Expand(check)
        if check and not blur.Visible then return end
        self.Expanded = not self.Expanded
        children.Visible = self.Expanded
        dots.ImageColor3 = self.Expanded and Palette.Text or Color.Light(Palette.Main, 0.37)
        if self.Expanded then
            window.Size = UDim2.fromOffset(
                window.Size.X.Offset,
                math.min(41 + windowlist.AbsoluteContentSize.Y, 601)
            )
        else
            window.Size = UDim2.fromOffset(window.Size.X.Offset, 41)
        end
    end

    function categoryapi:Pin()
        self.Pinned = not self.Pinned
        pin.ImageColor3 = self.Pinned and Palette.Text or Color.Dark(Palette.Text, 0.43)
    end

    function categoryapi:Update()
        window.Visible = categoryapi.Button
            and categoryapi.Button.Enabled
            and (Library.ClickGui.Visible or self.Pinned)
        if self.Expanded then
            self:Expand()
        end
        if Library.ClickGui.Visible then
            window.Size = UDim2.fromOffset(window.Size.X.Offset, 41)
            window.BackgroundTransparency = 0
            blur.Visible = true
            icon.Visible = true
            title.Visible = true
            pin.Visible = true
            dotsbutton.Visible = true
        else
            window.Size = UDim2.fromOffset(window.Size.X.Offset, 0)
            window.BackgroundTransparency = 1
            blur.Visible = false
            icon.Visible = false
            title.Visible = false
            pin.Visible = false
            dotsbutton.Visible = false
        end
    end

    -- Attach all control factories
    for controlName, controlFactory in Controls do
        categoryapi['Create' .. controlName] = function(self, optionsettings)
            return controlFactory(optionsettings, children, categoryapi, Library)
        end
    end

    -- ── Events ───────────────────────────────
    dotsbutton.MouseEnter:Connect(function()
        if not children.Visible then
            dots.ImageColor3 = Palette.Text
        end
    end)
    dotsbutton.MouseLeave:Connect(function()
        if not children.Visible then
            dots.ImageColor3 = Color.Light(Palette.Main, 0.37)
        end
    end)
    dotsbutton.MouseButton1Click:Connect(function()
        categoryapi:Expand(true)
    end)
    dotsbutton.MouseButton2Click:Connect(function()
        categoryapi:Expand(true)
    end)
    pin.MouseButton1Click:Connect(function()
        categoryapi:Pin()
    end)
    window.MouseButton2Click:Connect(function()
        categoryapi:Expand(true)
    end)

    windowlist:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
        children.CanvasSize = UDim2.fromOffset(0, windowlist.AbsoluteContentSize.Y)
        if categoryapi.Expanded then
            window.Size = UDim2.fromOffset(
                window.Size.X.Offset,
                math.min(41 + windowlist.AbsoluteContentSize.Y, 601)
            )
        end
    end)

    -- Sync visibility with main GUI
    Library:GiveSignal(Library.ClickGui:GetPropertyChangedSignal('Visible'):Connect(function()
        categoryapi:Update()
    end))

    categoryapi:Update()
    categoryapi.Object = window
    categoryapi.Children = customchildren
    Library.Categories[categorysettings.Name] = categoryapi

    return categoryapi
end
