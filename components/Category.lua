--[[
    PealzwareUI / components / Category.lua
    Expandable category window that contains modules.
    Extracted from modern.lua's CreateCategory (~line 4123).
]]

return function(categorysettings, Library)
    local Palette  = Library.Palette
    local Utility  = Library.Utility
    local Assets   = Library.Assets
    local Module   = Library.Components.Module

    local categoryapi = {
        Type = 'Category',
        Expanded = false,
    }

    local window = Instance.new('TextButton')
    window.Name = categorysettings.Name .. 'Category'
    window.Size = UDim2.fromOffset(220, 41)
    window.Position = UDim2.fromOffset(236, 60)
    window.BackgroundColor3 = Palette.Main
    window.AutoButtonColor = false
    window.Visible = false
    window.Text = ''
    window.Parent = Library.ClickGui
    Utility.AddBlur(window)
    Utility.AddCorner(window)
    Utility.MakeDraggable(window)

    local icon = Instance.new('ImageLabel')
    icon.Name = 'Icon'
    icon.Size = categorysettings.Size
    icon.Position = UDim2.fromOffset(12, (icon.Size.X.Offset > 20 and 14 or 13))
    icon.BackgroundTransparency = 1
    icon.Image = categorysettings.Icon
    icon.ImageColor3 = Palette.Text
    icon.Parent = window

    local title = Instance.new('TextLabel')
    title.Name = 'Title'
    title.Size = UDim2.new(1, -(categorysettings.Size.X.Offset > 18 and 40 or 33), 0, 41)
    title.Position = UDim2.fromOffset(math.abs(title.Size.X.Offset), 0)
    title.BackgroundTransparency = 1
    title.Text = categorysettings.Name
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = Palette.Text
    title.TextSize = 13
    title.FontFace = Palette.Font
    title.Parent = window

    -- Expand arrow
    local arrowbutton = Instance.new('TextButton')
    arrowbutton.Name = 'Arrow'
    arrowbutton.Size = UDim2.fromOffset(40, 40)
    arrowbutton.Position = UDim2.new(1, -40, 0, 0)
    arrowbutton.BackgroundTransparency = 1
    arrowbutton.Text = ''
    arrowbutton.Parent = window

    local arrow = Instance.new('ImageLabel')
    arrow.Name = 'Arrow'
    arrow.Size = UDim2.fromOffset(9, 4)
    arrow.Position = UDim2.fromOffset(20, 18)
    arrow.BackgroundTransparency = 1
    arrow.Image = Assets.Get('expandup')
    arrow.ImageColor3 = Color3.fromRGB(140, 140, 140)
    arrow.Rotation = 180
    arrow.Parent = arrowbutton

    -- Scrollable children frame
    local children = Instance.new('ScrollingFrame')
    children.Name = 'Children'
    children.Size = UDim2.new(1, 0, 1, -41)
    children.Position = UDim2.fromOffset(0, 37)
    children.BackgroundTransparency = 1
    children.BorderSizePixel = 0
    children.Visible = false
    children.ScrollBarThickness = 2
    children.ScrollBarImageTransparency = 0.75
    children.CanvasSize = UDim2.new()
    children.Parent = window

    local topDivider = Instance.new('Frame')
    topDivider.Name = 'Divider'
    topDivider.Size = UDim2.new(1, 0, 0, 1)
    topDivider.Position = UDim2.fromOffset(0, 37)
    topDivider.BackgroundColor3 = Color3.new(1, 1, 1)
    topDivider.BackgroundTransparency = 0.928
    topDivider.BorderSizePixel = 0
    topDivider.Visible = false
    topDivider.Parent = window

    local windowlist = Instance.new('UIListLayout')
    windowlist.SortOrder = Enum.SortOrder.LayoutOrder
    windowlist.HorizontalAlignment = Enum.HorizontalAlignment.Center
    windowlist.Parent = children

    -- ── CreateModule ─────────────────────────
    function categoryapi:CreateModule(modulesettings)
        return Module(modulesettings, children, categorysettings.Name, Library)
    end

    -- ── Expand / Collapse ────────────────────
    function categoryapi:Expand()
        self.Expanded = not self.Expanded
        children.Visible = self.Expanded
        arrow.Rotation = self.Expanded and 0 or 180
        window.Size = UDim2.fromOffset(
            220,
            self.Expanded and math.min(41 + windowlist.AbsoluteContentSize.Y, 601) or 41
        )
        topDivider.Visible = children.CanvasPosition.Y > 10 and children.Visible
    end

    -- ── Events ───────────────────────────────
    arrowbutton.MouseButton1Click:Connect(function()
        categoryapi:Expand()
    end)
    arrowbutton.MouseButton2Click:Connect(function()
        categoryapi:Expand()
    end)
    arrowbutton.MouseEnter:Connect(function()
        arrow.ImageColor3 = Color3.fromRGB(220, 220, 220)
    end)
    arrowbutton.MouseLeave:Connect(function()
        arrow.ImageColor3 = Color3.fromRGB(140, 140, 140)
    end)

    children:GetPropertyChangedSignal('CanvasPosition'):Connect(function()
        topDivider.Visible = children.CanvasPosition.Y > 10 and children.Visible
    end)

    window.InputBegan:Connect(function(inputObj)
        if inputObj.Position.Y < window.AbsolutePosition.Y + 41
            and inputObj.UserInputType == Enum.UserInputType.MouseButton2 then
            categoryapi:Expand()
        end
    end)

    windowlist:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
        children.CanvasSize = UDim2.fromOffset(0, windowlist.AbsoluteContentSize.Y)
        if categoryapi.Expanded then
            window.Size = UDim2.fromOffset(220, math.min(41 + windowlist.AbsoluteContentSize.Y, 601))
        end
    end)

    -- Register with the main window's button list
    if Library.Categories and Library.Categories.Main then
        categoryapi.Button = Library.Categories.Main:CreateButton({
            Name = categorysettings.Name,
            Icon = categorysettings.Icon,
            Size = categorysettings.Size,
            Window = window,
        })
    end

    categoryapi.Object = window
    Library.Categories[categorysettings.Name] = categoryapi

    return categoryapi
end
