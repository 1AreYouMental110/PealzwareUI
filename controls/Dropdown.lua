--[[
    PealzwareUI / controls / Dropdown.lua
    Expandable dropdown selector. Supports single and multi-select modes.
    Ported from both modern.lua and LinoraLib with the best of both.
]]

return function(optionsettings, children, api, Library)
    local Palette  = Library.Palette
    local Color    = Library.Color
    local Tween    = Library.Tween
    local Utility  = Library.Utility
    local Sound    = Library.Sound

    optionsettings.Function = Library.HookCallback(optionsettings.Function, optionsettings)
    optionsettings.Function = optionsettings.Function or function() end

    local optionapi = {
        Type = 'Dropdown',
        Value = optionsettings.Multi and {} or (optionsettings.Default or ''),
        Values = optionsettings.List or optionsettings.Values or {},
        Multi = optionsettings.Multi or false,
        AllowNull = optionsettings.AllowNull or false,
        Index = 0,
        Expanded = false,
    }

    local dropdown = Instance.new('TextButton')
    dropdown.Name = optionsettings.Name .. 'Dropdown'
    dropdown.Size = UDim2.new(1, 0, 0, 36)
    dropdown.BackgroundColor3 = Color.Dark(children.BackgroundColor3, optionsettings.Darker and 0.02 or 0)
    dropdown.BorderSizePixel = 0
    dropdown.AutoButtonColor = false
    dropdown.Visible = optionsettings.Visible == nil or optionsettings.Visible
    dropdown.Text = ''
    dropdown.Parent = children
    Utility.AddTooltip(dropdown, Utility.ResolveTooltipText(optionsettings.Name, optionsettings.Tooltip, 'Dropdown'))

    local title = Instance.new('TextLabel')
    title.Name = 'Title'
    title.Size = UDim2.new(1, -40, 0, 16)
    title.Position = UDim2.fromOffset(10, 3)
    title.BackgroundTransparency = 1
    title.Text = optionsettings.Name
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = Color.Dark(Palette.Text, 0.16)
    title.TextSize = 12
    title.FontFace = Palette.Font
    title.Parent = dropdown

    local valueLabel = Instance.new('TextLabel')
    valueLabel.Name = 'Value'
    valueLabel.Size = UDim2.new(1, -20, 0, 16)
    valueLabel.Position = UDim2.fromOffset(10, 18)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Text = ''
    valueLabel.TextXAlignment = Enum.TextXAlignment.Left
    valueLabel.TextColor3 = Palette.Text
    valueLabel.TextSize = 13
    valueLabel.FontFace = Palette.Font
    valueLabel.TextTruncate = Enum.TextTruncate.AtEnd
    valueLabel.Parent = dropdown

    -- Arrow indicator
    local arrow = Instance.new('ImageLabel')
    arrow.Name = 'Arrow'
    arrow.Size = UDim2.fromOffset(9, 4)
    arrow.Position = UDim2.new(1, -20, 0, 16)
    arrow.BackgroundTransparency = 1
    arrow.Image = Library.Assets.Get('expandup')
    arrow.ImageColor3 = Color.Dark(Palette.Text, 0.4)
    arrow.Rotation = 180
    arrow.Parent = dropdown

    -- Dropdown list container
    local listFrame = Instance.new('Frame')
    listFrame.Name = 'List'
    listFrame.Size = UDim2.new(1, 0, 0, 0)
    listFrame.Position = UDim2.fromOffset(0, 36)
    listFrame.BackgroundColor3 = Color.Dark(Palette.Main, 0.02)
    listFrame.BorderSizePixel = 0
    listFrame.Visible = false
    listFrame.ClipsDescendants = true
    listFrame.Parent = dropdown

    local listLayout = Instance.new('UIListLayout')
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = listFrame

    local listScroll = Instance.new('ScrollingFrame')
    listScroll.Name = 'Scroll'
    listScroll.Size = UDim2.fromScale(1, 1)
    listScroll.BackgroundTransparency = 1
    listScroll.BorderSizePixel = 0
    listScroll.ScrollBarThickness = 2
    listScroll.ScrollBarImageTransparency = 0.7
    listScroll.CanvasSize = UDim2.new()
    listScroll.Parent = listFrame

    local scrollLayout = Instance.new('UIListLayout')
    scrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
    scrollLayout.Parent = listScroll

    -- ── Display logic ─────────────────────────
    local function displayValue()
        if optionapi.Multi then
            local selected = {}
            for val, enabled in optionapi.Value do
                if enabled then table.insert(selected, tostring(val)) end
            end
            valueLabel.Text = #selected > 0 and table.concat(selected, ', ') or 'None'
        else
            valueLabel.Text = optionapi.Value ~= '' and tostring(optionapi.Value) or 'None'
        end
    end

    local function buildList()
        for _, child in listScroll:GetChildren() do
            if child:IsA('TextButton') then child:Destroy() end
        end

        for i, val in optionapi.Values do
            local itemBtn = Instance.new('TextButton')
            itemBtn.Name = tostring(val)
            itemBtn.Size = UDim2.new(1, 0, 0, 24)
            itemBtn.BackgroundColor3 = Color.Dark(Palette.Main, 0.02)
            itemBtn.BorderSizePixel = 0
            itemBtn.AutoButtonColor = false
            itemBtn.Text = '    ' .. tostring(val)
            itemBtn.TextXAlignment = Enum.TextXAlignment.Left
            itemBtn.TextSize = 13
            itemBtn.FontFace = Palette.Font
            itemBtn.LayoutOrder = i
            itemBtn.Parent = listScroll

            local isSelected = optionapi.Multi
                and optionapi.Value[val] == true
                or optionapi.Value == val

            itemBtn.TextColor3 = isSelected and Palette.AccentColor or Color.Dark(Palette.Text, 0.16)

            itemBtn.MouseEnter:Connect(function()
                Tween:Play(itemBtn, Palette.TweenFast, {
                    BackgroundColor3 = Color.Light(Palette.Main, 0.08),
                    TextColor3 = Palette.Text
                })
            end)
            itemBtn.MouseLeave:Connect(function()
                local sel = optionapi.Multi and optionapi.Value[val] == true or optionapi.Value == val
                Tween:Play(itemBtn, Palette.TweenFast, {
                    BackgroundColor3 = Color.Dark(Palette.Main, 0.02),
                    TextColor3 = sel and Palette.AccentColor or Color.Dark(Palette.Text, 0.16)
                })
            end)
            itemBtn.MouseButton1Click:Connect(function()
                Sound:Click()
                if optionapi.Multi then
                    optionapi.Value[val] = not optionapi.Value[val]
                    if not optionapi.Value[val] then optionapi.Value[val] = nil end
                else
                    optionapi.Value = val
                    optionapi:Collapse()
                end
                displayValue()
                buildList()
                optionsettings.Function(optionapi.Value)
            end)
        end

        local count = math.min(#optionapi.Values, 6)
        listScroll.CanvasSize = UDim2.fromOffset(0, #optionapi.Values * 24)
        if optionapi.Expanded then
            listFrame.Size = UDim2.new(1, 0, 0, count * 24)
            dropdown.Size = UDim2.new(1, 0, 0, 36 + count * 24)
        end
    end

    function optionapi:Expand()
        self.Expanded = true
        listFrame.Visible = true
        local count = math.min(#self.Values, 6)
        Tween:Play(arrow, Palette.TI_DropdownArrow, {Rotation = 0})
        dropdown.Size = UDim2.new(1, 0, 0, 36 + count * 24)
        listFrame.Size = UDim2.new(1, 0, 0, count * 24)
    end

    function optionapi:Collapse()
        self.Expanded = false
        Tween:Play(arrow, Palette.TI_DropdownArrow, {Rotation = 180})
        dropdown.Size = UDim2.new(1, 0, 0, 36)
        listFrame.Visible = false
        listFrame.Size = UDim2.new(1, 0, 0, 0)
    end

    function optionapi:SetValue(val)
        if optionapi.Multi then
            if type(val) == 'table' then
                optionapi.Value = val
            end
        else
            optionapi.Value = val or ''
        end
        displayValue()
        buildList()
        optionsettings.Function(optionapi.Value)
    end

    function optionapi:SetValues(newValues)
        optionapi.Values = newValues or {}
        buildList()
    end

    function optionapi:Save(tab)
        tab[optionsettings.Name] = {Value = self.Value, Multi = self.Multi}
    end

    function optionapi:Load(tab)
        self:SetValue(tab.Value)
    end

    function optionapi:Change(list)
        self.Values = list
        buildList()
    end

    -- ── Click to expand/collapse ──────────────
    dropdown.MouseButton1Click:Connect(function()
        Sound:Click()
        if optionapi.Expanded then
            optionapi:Collapse()
        else
            optionapi:Expand()
        end
    end)

    -- Hover
    dropdown.MouseEnter:Connect(function()
        Tween:Play(title, Palette.TweenSmooth, {TextColor3 = Palette.Text})
        Tween:Play(arrow, Palette.TweenSmooth, {ImageColor3 = Palette.Text})
    end)
    dropdown.MouseLeave:Connect(function()
        Tween:Play(title, Palette.TweenSmooth, {TextColor3 = Color.Dark(Palette.Text, 0.16)})
        Tween:Play(arrow, Palette.TweenSmooth, {ImageColor3 = Color.Dark(Palette.Text, 0.4)})
    end)

    -- Init
    if optionsettings.Default then
        if optionapi.Multi and type(optionsettings.Default) == 'table' then
            for _, v in optionsettings.Default do
                optionapi.Value[v] = true
            end
        else
            optionapi.Value = optionsettings.Default
        end
    end
    buildList()
    displayValue()

    optionapi.Object = dropdown
    api.Options[optionsettings.Name] = optionapi
    return optionapi
end
