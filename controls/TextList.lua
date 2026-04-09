--[[
    PealzwareUI / controls / TextList.lua
    Editable list of text entries with add/remove functionality.
    Ported from modern.lua's TextList component.
]]

return function(optionsettings, children, api, Library)
    local Palette = Library.Palette
    local Color   = Library.Color
    local Tween   = Library.Tween
    local Utility = Library.Utility
    local Assets  = Library.Assets

    optionsettings.Function = Library.HookCallback(optionsettings.Function, optionsettings)
    optionsettings.Function = optionsettings.Function or function() end

    local optionapi = {
        Type = 'TextList',
        Value = optionsettings.Default or {},
        Index = 0,
    }

    local container = Instance.new('TextButton')
    container.Name = optionsettings.Name .. 'TextList'
    container.Size = UDim2.new(1, 0, 0, 30)
    container.BackgroundColor3 = Color.Dark(children.BackgroundColor3, optionsettings.Darker and 0.02 or 0)
    container.BorderSizePixel = 0
    container.AutoButtonColor = false
    container.Visible = optionsettings.Visible == nil or optionsettings.Visible
    container.Text = '          ' .. (optionsettings.Name or 'List')
    container.TextXAlignment = Enum.TextXAlignment.Left
    container.TextColor3 = Color.Dark(Palette.Text, 0.16)
    container.TextSize = 13
    container.FontFace = Palette.Font
    container.Parent = children
    Utility.AddTooltip(container, Utility.ResolveTooltipText(optionsettings.Name, optionsettings.Tooltip, 'TextList'))

    local expandBtn = Instance.new('ImageLabel')
    expandBtn.Size = UDim2.fromOffset(9, 4)
    expandBtn.Position = UDim2.new(1, -20, 0, 13)
    expandBtn.BackgroundTransparency = 1
    expandBtn.Image = Assets.Get('expandup')
    expandBtn.ImageColor3 = Color.Dark(Palette.Text, 0.4)
    expandBtn.Rotation = 180
    expandBtn.Parent = container

    -- List frame
    local listFrame = Instance.new('Frame')
    listFrame.Name = 'Items'
    listFrame.Size = UDim2.new(1, 0, 0, 0)
    listFrame.BackgroundTransparency = 1
    listFrame.Visible = false
    listFrame.Parent = children

    local listLayout = Instance.new('UIListLayout')
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = listFrame

    -- Input row
    local inputRow = Instance.new('Frame')
    inputRow.Size = UDim2.new(1, 0, 0, 28)
    inputRow.BackgroundTransparency = 1
    inputRow.LayoutOrder = -1
    inputRow.Parent = listFrame

    local inputBox = Instance.new('TextBox')
    inputBox.Size = UDim2.new(1, -38, 0, 22)
    inputBox.Position = UDim2.fromOffset(10, 3)
    inputBox.BackgroundColor3 = Color.Light(Palette.Main, 0.06)
    inputBox.BorderSizePixel = 0
    inputBox.PlaceholderText = 'Add item...'
    inputBox.PlaceholderColor3 = Color.Dark(Palette.Text, 0.4)
    inputBox.Text = ''
    inputBox.TextColor3 = Palette.Text
    inputBox.TextSize = 12
    inputBox.FontFace = Palette.Font
    inputBox.TextXAlignment = Enum.TextXAlignment.Left
    inputBox.Parent = inputRow
    Utility.AddCorner(inputBox, UDim.new(0, 3))

    local addBtn = Instance.new('ImageButton')
    addBtn.Size = UDim2.fromOffset(16, 16)
    addBtn.Position = UDim2.new(1, -22, 0, 6)
    addBtn.BackgroundTransparency = 1
    addBtn.Image = Assets.Get('add')
    addBtn.ImageColor3 = Color.Dark(Palette.Text, 0.3)
    addBtn.Parent = inputRow

    local expanded = false

    -- ── Build list items ──────────────────────
    local function rebuildList()
        for _, child in listFrame:GetChildren() do
            if child:IsA('Frame') and child ~= inputRow then
                child:Destroy()
            end
        end

        for i, text in optionapi.Value do
            local item = Instance.new('Frame')
            item.Size = UDim2.new(1, 0, 0, 24)
            item.BackgroundTransparency = 1
            item.LayoutOrder = i
            item.Parent = listFrame

            local itemLabel = Instance.new('TextLabel')
            itemLabel.Size = UDim2.new(1, -38, 0, 24)
            itemLabel.Position = UDim2.fromOffset(14, 0)
            itemLabel.BackgroundTransparency = 1
            itemLabel.Text = text
            itemLabel.TextXAlignment = Enum.TextXAlignment.Left
            itemLabel.TextColor3 = Color.Dark(Palette.Text, 0.16)
            itemLabel.TextSize = 12
            itemLabel.FontFace = Palette.Font
            itemLabel.Parent = item

            local removeBtn = Instance.new('ImageButton')
            removeBtn.Size = UDim2.fromOffset(12, 12)
            removeBtn.Position = UDim2.new(1, -22, 0, 6)
            removeBtn.BackgroundTransparency = 1
            removeBtn.Image = Assets.Get('close')
            removeBtn.ImageColor3 = Color.Dark(Palette.Text, 0.4)
            removeBtn.Parent = item

            removeBtn.MouseButton1Click:Connect(function()
                table.remove(optionapi.Value, i)
                rebuildList()
                optionsettings.Function(optionapi.Value)
            end)
        end

        local total = (#optionapi.Value + 1) * 28
        listFrame.Size = UDim2.new(1, 0, 0, total)
    end

    -- ── API ───────────────────────────────────
    function optionapi:Save(tab)
        tab[optionsettings.Name] = {Value = self.Value}
    end

    function optionapi:Load(tab)
        self.Value = tab.Value or {}
        rebuildList()
    end

    function optionapi:SetValue(list)
        self.Value = list or {}
        rebuildList()
        optionsettings.Function(self.Value)
    end

    -- ── Events ────────────────────────────────
    local function addItem()
        local text = inputBox.Text:gsub('^%s+', ''):gsub('%s+$', '')
        if text == '' then return end
        table.insert(optionapi.Value, text)
        inputBox.Text = ''
        rebuildList()
        optionsettings.Function(optionapi.Value)
    end

    addBtn.MouseButton1Click:Connect(addItem)
    inputBox.FocusLost:Connect(function(enter)
        if enter then addItem() end
    end)

    container.MouseButton1Click:Connect(function()
        expanded = not expanded
        listFrame.Visible = expanded
        Tween:Play(expandBtn, Palette.TI_DropdownArrow, {
            Rotation = expanded and 0 or 180
        })
        if expanded then rebuildList() end
    end)

    container.MouseEnter:Connect(function()
        Tween:Play(container, Palette.TweenSmooth, {TextColor3 = Palette.Text})
    end)
    container.MouseLeave:Connect(function()
        Tween:Play(container, Palette.TweenSmooth, {TextColor3 = Color.Dark(Palette.Text, 0.16)})
    end)

    optionapi.Object = container
    api.Options[optionsettings.Name] = optionapi
    return optionapi
end
