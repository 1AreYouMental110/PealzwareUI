--[[
    PealzwareUI / components / Search.lua
    Top search bar for quickly finding and toggling modules.
]]

return function(Library)
    local Palette = Library.Palette
    local Color = Library.Color
    local Tween = Library.Tween
    local Utility = Library.Utility
    local Assets = Library.Assets

    local searchbkg = Instance.new('Frame')
    searchbkg.Name = 'Search'
    searchbkg.Size = UDim2.fromOffset(220, 37)
    searchbkg.Position = UDim2.new(0.5, 0, 0, 13)
    searchbkg.AnchorPoint = Vector2.new(0.5, 0)
    searchbkg.BackgroundColor3 = Color.Dark(Palette.Main, 0.02)
    searchbkg.Parent = Library.ScaledGui
    searchbkg.Visible = Library.ClickGui.Visible
    Utility.AddBlur(searchbkg)
    Utility.AddCorner(searchbkg)

    local searchicon = Instance.new('ImageLabel')
    searchicon.Name = 'Icon'
    searchicon.Size = UDim2.fromOffset(14, 14)
    searchicon.Position = UDim2.new(1, -23, 0, 11)
    searchicon.BackgroundTransparency = 1
    searchicon.Image = Assets.Get('search')
    searchicon.ImageColor3 = Color.Light(Palette.Main, 0.37)
    searchicon.Parent = searchbkg

    local legiticon = Instance.new('ImageButton')
    legiticon.Name = 'Legit'
    legiticon.Size = UDim2.fromOffset(29, 16)
    legiticon.Position = UDim2.fromOffset(8, 11)
    legiticon.BackgroundTransparency = 1
    legiticon.Image = Assets.Get('legit')
    legiticon.Parent = searchbkg

    local legitdivider = Instance.new('Frame')
    legitdivider.Name = 'LegitDivider'
    legitdivider.Size = UDim2.fromOffset(2, 12)
    legitdivider.Position = UDim2.fromOffset(43, 13)
    legitdivider.BackgroundColor3 = Color.Light(Palette.Main, 0.14)
    legitdivider.BorderSizePixel = 0
    legitdivider.Parent = searchbkg

    local search = Instance.new('TextBox')
    search.Size = UDim2.new(1, -50, 0, 37)
    search.Position = UDim2.fromOffset(50, 0)
    search.BackgroundTransparency = 1
    search.Text = ''
    search.PlaceholderText = 'Search modules...'
    search.PlaceholderColor3 = Color.Dark(Palette.Text, 0.4)
    search.TextXAlignment = Enum.TextXAlignment.Left
    search.TextColor3 = Palette.Text
    search.TextSize = 12
    search.FontFace = Palette.Font
    search.ClearTextOnFocus = false
    search.Parent = searchbkg

    local children = Instance.new('ScrollingFrame')
    children.Name = 'Children'
    children.Size = UDim2.new(1, 0, 1, -37)
    children.Position = UDim2.fromOffset(0, 34)
    children.BackgroundTransparency = 1
    children.BorderSizePixel = 0
    children.ScrollBarThickness = 2
    children.ScrollBarImageTransparency = 0.75
    children.CanvasSize = UDim2.new()
    children.Parent = searchbkg

    local divider = Instance.new('Frame')
    divider.Name = 'Divider'
    divider.Size = UDim2.new(1, 0, 0, 1)
    divider.Position = UDim2.fromOffset(0, 33)
    divider.BackgroundColor3 = Color3.new(1, 1, 1)
    divider.BackgroundTransparency = 0.928
    divider.BorderSizePixel = 0
    divider.Visible = false
    divider.Parent = searchbkg

    local windowlist = Instance.new('UIListLayout')
    windowlist.SortOrder = Enum.SortOrder.LayoutOrder
    windowlist.HorizontalAlignment = Enum.HorizontalAlignment.Center
    windowlist.Parent = children

    local api = {
        Object = searchbkg,
        Input = search,
    }

    local function clearResults()
        for _, child in children:GetChildren() do
            if child:IsA('TextButton') then
                child:Destroy()
            end
        end
    end

    function api:Refresh()
        clearResults()
        local query = search.Text:lower()
        if query == '' then
            searchbkg.Size = UDim2.fromOffset(220, 37)
            children.CanvasSize = UDim2.new()
            return
        end

        local names = {}
        for name, module in Library.Modules do
            if not module.Hidden and name:lower():find(query, 1, true) then
                table.insert(names, name)
            end
        end
        table.sort(names)

        for index, name in names do
            local module = Library.Modules[name]

            local button = Instance.new('TextButton')
            button.Name = name
            button.Size = UDim2.fromOffset(200, 34)
            button.BackgroundColor3 = Color.Light(Palette.Main, 0.02)
            button.AutoButtonColor = false
            button.Text = ''
            button.LayoutOrder = index
            button.Parent = children
            Utility.AddCorner(button)

            local label = Instance.new('TextLabel')
            label.Size = UDim2.new(1, -42, 1, 0)
            label.Position = UDim2.fromOffset(12, 0)
            label.BackgroundTransparency = 1
            label.Text = name
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.TextColor3 = module.Enabled and Palette.Text or Color.Dark(Palette.Text, 0.2)
            label.TextSize = 13
            label.FontFace = Palette.Font
            label.Parent = button

            local status = Instance.new('Frame')
            status.Size = UDim2.fromOffset(8, 8)
            status.Position = UDim2.fromOffset(10, 13)
            status.BackgroundColor3 = module.Enabled and Palette.AccentColor or Color.Light(Palette.Main, 0.2)
            status.BorderSizePixel = 0
            status.Parent = button
            Utility.AddCorner(status, UDim.new(1, 0))

            local info = Instance.new('TextLabel')
            info.Size = UDim2.fromOffset(48, 16)
            info.Position = UDim2.new(1, -58, 0, 9)
            info.BackgroundTransparency = 1
            info.Text = module.Category
            info.TextColor3 = Color.Dark(Palette.Text, 0.4)
            info.TextSize = 11
            info.FontFace = Palette.Font
            info.TextXAlignment = Enum.TextXAlignment.Right
            info.Parent = button

            button.MouseEnter:Connect(function()
                Tween:Play(button, Palette.TweenSmooth, {
                    BackgroundColor3 = Color.Light(Palette.Main, 0.06),
                })
                Tween:Play(label, Palette.TweenSmooth, {
                    TextColor3 = Palette.Text,
                })
            end)

            button.MouseLeave:Connect(function()
                Tween:Play(button, Palette.TweenSmooth, {
                    BackgroundColor3 = Color.Light(Palette.Main, 0.02),
                })
                Tween:Play(label, Palette.TweenSmooth, {
                    TextColor3 = module.Enabled and Palette.Text or Color.Dark(Palette.Text, 0.2),
                })
            end)

            button.MouseButton1Click:Connect(function()
                module:Toggle()
                task.defer(function()
                    api:Refresh()
                end)
            end)

            button.MouseButton2Click:Connect(function()
                if module.Children then
                    module.Children.Visible = not module.Children.Visible
                end
            end)
        end
    end

    search:GetPropertyChangedSignal('Text'):Connect(function()
        api:Refresh()
    end)

    children:GetPropertyChangedSignal('CanvasPosition'):Connect(function()
        divider.Visible = children.CanvasPosition.Y > 10 and children.Visible
    end)

    windowlist:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
        children.CanvasSize = UDim2.fromOffset(0, windowlist.AbsoluteContentSize.Y)
        searchbkg.Size = UDim2.fromOffset(220, math.min(37 + windowlist.AbsoluteContentSize.Y, 437))
    end)

    legiticon.MouseButton1Click:Connect(function()
        if not Library.Legit then
            Library:CreateLegit()
        end
        Library.ClickGui.Visible = false
        if Library.Legit and Library.Legit.Window then
            Library.Legit.Window.Visible = true
            Library.Legit.Window.Position = UDim2.new(0.5, -350, 0.5, -194)
        end
    end)

    Library:GiveSignal(Library.ClickGui:GetPropertyChangedSignal('Visible'):Connect(function()
        searchbkg.Visible = Library.ClickGui.Visible
        if not Library.ClickGui.Visible then
            search.Text = ''
            api:Refresh()
        end
    end))

    return api
end
