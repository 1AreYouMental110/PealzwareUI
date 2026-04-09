--[[
    PealzwareUI / components / CategoryList.lua
    Generic expandable list manager used for profiles, friends, targets,
    and other named collections.
]]

return function(categorysettings, Library)
    local Palette  = Library.Palette
    local Color    = Library.Color
    local Tween    = Library.Tween
    local Utility  = Library.Utility
    local Assets   = Library.Assets
    local Controls = Library.Controls

    categorysettings.Function = Library.HookCallback(categorysettings.Function, categorysettings)
    categorysettings.Function = categorysettings.Function or function() end
    categorysettings.Color = categorysettings.Color or Palette.AccentColor

    local categoryapi = {
        Type = 'CategoryList',
        Expanded = false,
        Profiles = categorysettings.Profiles == true,
        List = table.clone(categorysettings.List or {}),
        ListEnabled = table.clone(categorysettings.ListEnabled or categorysettings.List or {}),
        Objects = {},
        Options = {},
    }

    local function getProfileList()
        Library.Profiles = Library.Profiles or {{Name = 'default', Bind = {}}}
        return Library.Profiles
    end

    local window = Instance.new('TextButton')
    window.Name = categorysettings.Name .. 'CategoryList'
    window.Size = UDim2.fromOffset(220, 45)
    window.Position = UDim2.fromOffset(240, 46)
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
    icon.Position = categorysettings.Position or UDim2.fromOffset(12, (categorysettings.Size.X.Offset > 20 and 13 or 12))
    icon.BackgroundTransparency = 1
    icon.Image = categorysettings.Icon
    icon.ImageColor3 = Palette.Text
    icon.Parent = window

    local title = Instance.new('TextLabel')
    title.Name = 'Title'
    title.Size = UDim2.new(1, -(categorysettings.Size.X.Offset > 20 and 44 or 36), 0, 20)
    title.Position = UDim2.fromOffset(math.abs(title.Size.X.Offset), 12)
    title.BackgroundTransparency = 1
    title.Text = categorysettings.Name
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = Palette.Text
    title.TextSize = 13
    title.FontFace = Palette.Font
    title.Parent = window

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
    arrow.Position = UDim2.fromOffset(20, 19)
    arrow.BackgroundTransparency = 1
    arrow.Image = Assets.Get('expandup')
    arrow.ImageColor3 = Color3.fromRGB(140, 140, 140)
    arrow.Rotation = 180
    arrow.Parent = arrowbutton

    local settingsbutton = Instance.new('ImageButton')
    settingsbutton.Name = 'Settings'
    settingsbutton.Size = UDim2.fromOffset(16, 16)
    settingsbutton.Position = UDim2.new(1, -52, 0, 13)
    settingsbutton.BackgroundTransparency = 1
    settingsbutton.AutoButtonColor = false
    settingsbutton.Image = Assets.Get('customsettings')
    settingsbutton.ImageColor3 = Color.Dark(Palette.Text, 0.43)
    settingsbutton.Parent = window

    local children = Instance.new('ScrollingFrame')
    children.Name = 'Children'
    children.Size = UDim2.new(1, 0, 1, -45)
    children.Position = UDim2.fromOffset(0, 45)
    children.BackgroundTransparency = 1
    children.BorderSizePixel = 0
    children.Visible = false
    children.ScrollBarThickness = 2
    children.ScrollBarImageTransparency = 0.75
    children.CanvasSize = UDim2.new()
    children.Parent = window

    local divider = Instance.new('Frame')
    divider.Name = 'Divider'
    divider.Size = UDim2.new(1, 0, 0, 1)
    divider.Position = UDim2.fromOffset(0, 41)
    divider.BorderSizePixel = 0
    divider.Visible = false
    divider.BackgroundColor3 = Color3.new(1, 1, 1)
    divider.BackgroundTransparency = 0.928
    divider.Parent = window

    local windowlist = Instance.new('UIListLayout')
    windowlist.SortOrder = Enum.SortOrder.LayoutOrder
    windowlist.HorizontalAlignment = Enum.HorizontalAlignment.Center
    windowlist.Padding = UDim.new(0, 3)
    windowlist.Parent = children

    local addbkg = Instance.new('Frame')
    addbkg.Name = 'Add'
    addbkg.Size = UDim2.fromOffset(200, 31)
    addbkg.BackgroundColor3 = Color.Light(Palette.Main, 0.02)
    addbkg.Parent = children
    Utility.AddCorner(addbkg)

    local addinner = Instance.new('Frame')
    addinner.Size = UDim2.new(1, -2, 1, -2)
    addinner.Position = UDim2.fromOffset(1, 1)
    addinner.BackgroundColor3 = Color.Dark(Palette.Main, 0.02)
    addinner.BorderSizePixel = 0
    addinner.Parent = addbkg
    Utility.AddCorner(addinner)

    local addvalue = Instance.new('TextBox')
    addvalue.Size = UDim2.new(1, -35, 1, 0)
    addvalue.Position = UDim2.fromOffset(10, 0)
    addvalue.BackgroundTransparency = 1
    addvalue.Text = ''
    addvalue.PlaceholderText = categorysettings.Placeholder or 'Add entry...'
    addvalue.TextXAlignment = Enum.TextXAlignment.Left
    addvalue.TextColor3 = Palette.Text
    addvalue.TextSize = 14
    addvalue.FontFace = Palette.Font
    addvalue.ClearTextOnFocus = false
    addvalue.Parent = addbkg

    local addbutton = Instance.new('ImageButton')
    addbutton.Name = 'AddButton'
    addbutton.Size = UDim2.fromOffset(16, 16)
    addbutton.Position = UDim2.new(1, -26, 0, 8)
    addbutton.BackgroundTransparency = 1
    addbutton.Image = Assets.Get('add')
    addbutton.ImageColor3 = categorysettings.Color
    addbutton.ImageTransparency = 0.3
    addbutton.Parent = addbkg

    local settingschildren = Instance.new('Frame')
    settingschildren.Name = 'SettingsChildren'
    settingschildren.Size = UDim2.new(1, 0, 0, 0)
    settingschildren.BackgroundTransparency = 1
    settingschildren.Visible = false
    settingschildren.Parent = children

    local settingslist = Instance.new('UIListLayout')
    settingslist.SortOrder = Enum.SortOrder.LayoutOrder
    settingslist.HorizontalAlignment = Enum.HorizontalAlignment.Center
    settingslist.Parent = settingschildren

    local function contains(list, value)
        return table.find(list, value) ~= nil
    end

    function categoryapi:GetValue(name)
        if not self.Profiles then
            return table.find(self.List, name)
        end

        for i, profile in getProfileList() do
            if profile.Name == name then
                return i
            end
        end

        return nil
    end

    local function updateWindowSize()
        local targetHeight = 45
        if categoryapi.Expanded then
            targetHeight += math.min(windowlist.AbsoluteContentSize.Y, 566)
        end
        window.Size = UDim2.fromOffset(220, targetHeight)
    end

    local function buildProfileBind(parent, profile)
        local bind = Instance.new('TextButton')
        bind.Name = 'Bind'
        bind.Size = UDim2.fromOffset(20, 21)
        bind.Position = UDim2.new(1, -32, 0, 6)
        bind.AnchorPoint = Vector2.new(1, 0)
        bind.BackgroundColor3 = Color3.new(1, 1, 1)
        bind.BackgroundTransparency = 0.92
        bind.BorderSizePixel = 0
        bind.AutoButtonColor = false
        bind.Visible = #profile.Bind > 0
        bind.Text = ''
        bind.Parent = parent
        Utility.AddCorner(bind, UDim.new(0, 4))
        Utility.AddTooltip(bind, 'Click to bind this profile')

        local bindicon = Instance.new('ImageLabel')
        bindicon.Name = 'Icon'
        bindicon.Size = UDim2.fromOffset(12, 12)
        bindicon.Position = UDim2.new(0.5, -6, 0, 5)
        bindicon.BackgroundTransparency = 1
        bindicon.Image = Assets.Get('bind')
        bindicon.ImageColor3 = Color.Dark(Palette.Text, 0.43)
        bindicon.Parent = bind

        local bindtext = Instance.new('TextLabel')
        bindtext.Size = UDim2.fromScale(1, 1)
        bindtext.Position = UDim2.fromOffset(0, 1)
        bindtext.BackgroundTransparency = 1
        bindtext.Visible = false
        bindtext.Text = ''
        bindtext.TextColor3 = Color.Dark(Palette.Text, 0.43)
        bindtext.TextSize = 12
        bindtext.FontFace = Palette.Font
        bindtext.Parent = bind

        local function refresh()
            if #profile.Bind <= 0 then
                bind.Size = UDim2.fromOffset(20, 21)
                bind.Visible = false
                bindicon.Visible = true
                bindtext.Visible = false
                return
            end

            bind.Visible = true
            bindtext.Visible = true
            bindicon.Visible = false
            bindtext.Text = table.concat(profile.Bind, ' + '):upper()
            bind.Size = UDim2.fromOffset(
                math.max(Utility.GetTextSize(bindtext.Text, bindtext.TextSize, bindtext.FontFace).X + 10, 20),
                21
            )
        end

        bind.MouseEnter:Connect(function()
            bindtext.Visible = false
            bindicon.Visible = true
            bindicon.Image = Assets.Get('edit')
            bindicon.ImageColor3 = Palette.Text
            bind.Visible = true
        end)

        bind.MouseLeave:Connect(function()
            bindicon.Image = Assets.Get('bind')
            bindicon.ImageColor3 = Color.Dark(Palette.Text, 0.43)
            refresh()
        end)

        bind.MouseButton1Click:Connect(function()
            Library.Binding = {
                Bind = profile.Bind,
                SetBind = function(self, newBind, fromUser)
                    profile.Bind = table.clone(newBind)
                    self.Bind = profile.Bind
                    refresh()
                    if fromUser then
                        Library:Notify('Profiles', (#newBind <= 0 and 'Removed bind for ' or 'Bound ') .. profile.Name, 2)
                    end
                end,
            }
            bind.Visible = true
            bindicon.Visible = true
            bindtext.Visible = false
            bindicon.Image = Assets.Get('edit')
            bindicon.ImageColor3 = Palette.Text
        end)

        refresh()
        return bind, refresh
    end

    local function rebuild()
        for _, object in categoryapi.Objects do
            object:Destroy()
        end
        table.clear(categoryapi.Objects)

        local source = categoryapi.Profiles and getProfileList() or categoryapi.List
        for index, entry in source do
            if categoryapi.Profiles then
                local profile = entry
                local object = Instance.new('TextButton')
                object.Name = profile.Name
                object.Size = UDim2.fromOffset(200, 33)
                object.BackgroundColor3 = Color.Light(Palette.Main, 0.02)
                object.AutoButtonColor = false
                object.Text = ''
                object.LayoutOrder = index + 1
                object.Parent = children
                Utility.AddCorner(object)

                local stroke = Instance.new('UIStroke')
                stroke.Color = Color.Light(Palette.Main, 0.1)
                stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                stroke.Enabled = profile.Name == Library.Profile
                stroke.Parent = object

                local objecttitle = Instance.new('TextLabel')
                objecttitle.Name = 'Title'
                objecttitle.Size = UDim2.new(1, -10, 1, 0)
                objecttitle.Position = UDim2.fromOffset(10, 0)
                objecttitle.BackgroundTransparency = 1
                objecttitle.Text = profile.Name
                objecttitle.TextXAlignment = Enum.TextXAlignment.Left
                objecttitle.TextColor3 = profile.Name == Library.Profile and Palette.Text or Color.Dark(Palette.Text, 0.4)
                objecttitle.TextSize = 15
                objecttitle.FontFace = Palette.Font
                objecttitle.Parent = object

                local delete = Instance.new('ImageButton')
                delete.Size = UDim2.fromOffset(14, 14)
                delete.Position = UDim2.new(1, -20, 0, 9)
                delete.BackgroundTransparency = 1
                delete.Image = Assets.Get('closemini')
                delete.ImageColor3 = Color.Dark(Palette.Text, 0.3)
                delete.Visible = profile.Name ~= 'default'
                delete.Parent = object

                local bind, refreshBind = buildProfileBind(object, profile)

                object.MouseEnter:Connect(function()
                    stroke.Enabled = true
                    objecttitle.TextColor3 = Palette.Text
                    bind.Visible = true
                end)

                object.MouseLeave:Connect(function()
                    stroke.Enabled = profile.Name == Library.Profile
                    objecttitle.TextColor3 = profile.Name == Library.Profile and Palette.Text or Color.Dark(Palette.Text, 0.4)
                    refreshBind()
                end)

                object.MouseButton1Click:Connect(function()
                    if Library.Profile ~= profile.Name then
                        Library:Save()
                        Library:Load(false, profile.Name)
                    end
                end)

                delete.MouseButton1Click:Connect(function()
                    if profile.Name == 'default' then
                        return
                    end

                    if Library.SaveManager then
                        Library.SaveManager:Delete(profile.Name)
                    end

                    local profileIndex = categoryapi:GetValue(profile.Name)
                    if profileIndex then
                        table.remove(getProfileList(), profileIndex)
                    end
                    if Library.Profile == profile.Name then
                        Library.Profile = 'default'
                    end
                    rebuild()
                end)

                table.insert(categoryapi.Objects, object)
            else
                local value = entry
                local enabled = contains(categoryapi.ListEnabled, value)

                local object = Instance.new('TextButton')
                object.Name = value
                object.Size = UDim2.fromOffset(200, 32)
                object.BackgroundColor3 = Color.Light(Palette.Main, 0.02)
                object.AutoButtonColor = false
                object.Text = ''
                object.LayoutOrder = index + 1
                object.Parent = children
                Utility.AddCorner(object)

                local objectbkg = Instance.new('Frame')
                objectbkg.Name = 'BKG'
                objectbkg.Size = UDim2.new(1, -2, 1, -2)
                objectbkg.Position = UDim2.fromOffset(1, 1)
                objectbkg.BackgroundColor3 = Palette.Main
                objectbkg.Visible = false
                objectbkg.BorderSizePixel = 0
                objectbkg.Parent = object
                Utility.AddCorner(objectbkg)

                local objectdot = Instance.new('Frame')
                objectdot.Name = 'Dot'
                objectdot.Size = UDim2.fromOffset(10, 11)
                objectdot.Position = UDim2.fromOffset(10, 10)
                objectdot.BackgroundColor3 = enabled and categorysettings.Color or Color.Light(Palette.Main, 0.37)
                objectdot.BorderSizePixel = 0
                objectdot.Parent = object
                Utility.AddCorner(objectdot, UDim.new(1, 0))

                local objectdotin = Instance.new('Frame')
                objectdotin.Size = UDim2.fromOffset(8, 9)
                objectdotin.Position = UDim2.fromOffset(1, 1)
                objectdotin.BackgroundColor3 = enabled and categorysettings.Color or Color.Light(Palette.Main, 0.02)
                objectdotin.BorderSizePixel = 0
                objectdotin.Parent = objectdot
                Utility.AddCorner(objectdotin, UDim.new(1, 0))

                local objecttitle = Instance.new('TextLabel')
                objecttitle.Name = 'Title'
                objecttitle.Size = UDim2.new(1, -30, 1, 0)
                objecttitle.Position = UDim2.fromOffset(30, 0)
                objecttitle.BackgroundTransparency = 1
                objecttitle.Text = value
                objecttitle.TextXAlignment = Enum.TextXAlignment.Left
                objecttitle.TextColor3 = Color.Dark(Palette.Text, 0.16)
                objecttitle.TextSize = 15
                objecttitle.FontFace = Palette.Font
                objecttitle.Parent = object

                local close = Instance.new('ImageButton')
                close.Name = 'Close'
                close.Size = UDim2.fromOffset(16, 16)
                close.Position = UDim2.new(1, -23, 0, 8)
                close.BackgroundColor3 = Color3.new(1, 1, 1)
                close.BackgroundTransparency = 1
                close.AutoButtonColor = false
                close.Image = Assets.Get('closemini')
                close.ImageColor3 = Color.Light(Palette.Text, 0.2)
                close.ImageTransparency = 0.5
                close.Parent = object
                Utility.AddCorner(close, UDim.new(1, 0))

                close.MouseEnter:Connect(function()
                    close.ImageTransparency = 0.3
                    Tween:Play(close, Palette.Tween, {BackgroundTransparency = 0.6})
                end)
                close.MouseLeave:Connect(function()
                    close.ImageTransparency = 0.5
                    Tween:Play(close, Palette.Tween, {BackgroundTransparency = 1})
                end)
                close.MouseButton1Click:Connect(function()
                    categoryapi:ChangeValue(value)
                end)

                object.MouseEnter:Connect(function()
                    objectbkg.Visible = true
                end)
                object.MouseLeave:Connect(function()
                    objectbkg.Visible = false
                end)
                object.MouseButton1Click:Connect(function()
                    local enabledIndex = table.find(categoryapi.ListEnabled, value)
                    if enabledIndex then
                        table.remove(categoryapi.ListEnabled, enabledIndex)
                    else
                        table.insert(categoryapi.ListEnabled, value)
                    end
                    categorysettings.Function(categoryapi.ListEnabled, categoryapi.List)
                    rebuild()
                end)

                table.insert(categoryapi.Objects, object)
            end
        end

        updateWindowSize()
        children.CanvasSize = UDim2.fromOffset(0, windowlist.AbsoluteContentSize.Y)
        if Library.Loaded then
            Library:Save()
        end
    end

    function categoryapi:ChangeValue(val)
        if self.Profiles then
            if val and val:gsub('%s+', '') ~= '' then
                local existing = self:GetValue(val)
                if existing then
                    if val ~= 'default' then
                        table.remove(getProfileList(), existing)
                    end
                else
                    table.insert(getProfileList(), {Name = val, Bind = {}})
                end
            end
        elseif val and val:gsub('%s+', '') ~= '' then
            local existing = table.find(self.List, val)
            if existing then
                table.remove(self.List, existing)
                local enabledIndex = table.find(self.ListEnabled, val)
                if enabledIndex then
                    table.remove(self.ListEnabled, enabledIndex)
                end
            else
                table.insert(self.List, val)
                table.insert(self.ListEnabled, val)
            end
        end

        categorysettings.Function(self.Profiles and getProfileList() or self.ListEnabled, self.List)
        rebuild()
    end

    function categoryapi:Expand()
        self.Expanded = not self.Expanded
        children.Visible = self.Expanded
        arrow.Rotation = self.Expanded and 0 or 180
        divider.Visible = children.CanvasPosition.Y > 10 and children.Visible
        updateWindowSize()
    end

    for controlName, controlFactory in Controls do
        categoryapi['Create' .. controlName] = function(self, optionsettings)
            return controlFactory(optionsettings, settingschildren, categoryapi, Library)
        end
    end

    local function addItem()
        local text = addvalue.Text:gsub('^%s+', ''):gsub('%s+$', '')
        if text == '' then
            return
        end

        categoryapi:ChangeValue(text)
        addvalue.Text = ''
    end

    addbutton.MouseEnter:Connect(function()
        addbutton.ImageTransparency = 0
    end)
    addbutton.MouseLeave:Connect(function()
        addbutton.ImageTransparency = 0.3
    end)
    addbutton.MouseButton1Click:Connect(addItem)

    arrowbutton.MouseEnter:Connect(function()
        arrow.ImageColor3 = Color3.fromRGB(220, 220, 220)
    end)
    arrowbutton.MouseLeave:Connect(function()
        arrow.ImageColor3 = Color3.fromRGB(140, 140, 140)
    end)
    arrowbutton.MouseButton1Click:Connect(function()
        categoryapi:Expand()
    end)
    arrowbutton.MouseButton2Click:Connect(function()
        categoryapi:Expand()
    end)

    addvalue.FocusLost:Connect(function(enter)
        if enter then
            addItem()
        end
    end)

    addvalue.MouseEnter:Connect(function()
        Tween:Play(addbkg, Palette.Tween, {
            BackgroundColor3 = Color.Light(Palette.Main, 0.14)
        })
    end)
    addvalue.MouseLeave:Connect(function()
        Tween:Play(addbkg, Palette.Tween, {
            BackgroundColor3 = Color.Light(Palette.Main, 0.02)
        })
    end)

    settingsbutton.MouseEnter:Connect(function()
        settingsbutton.ImageColor3 = Palette.Text
    end)
    settingsbutton.MouseLeave:Connect(function()
        settingsbutton.ImageColor3 = Color.Dark(Palette.Text, 0.43)
    end)
    settingsbutton.MouseButton1Click:Connect(function()
        settingschildren.Visible = not settingschildren.Visible
        updateWindowSize()
    end)

    children:GetPropertyChangedSignal('CanvasPosition'):Connect(function()
        divider.Visible = children.CanvasPosition.Y > 10 and children.Visible
    end)
    windowlist:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
        children.CanvasSize = UDim2.fromOffset(0, windowlist.AbsoluteContentSize.Y)
        updateWindowSize()
    end)
    settingslist:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
        settingschildren.Size = UDim2.fromOffset(220, settingslist.AbsoluteContentSize.Y)
        updateWindowSize()
    end)

    if Library.Categories and Library.Categories.Main then
        categoryapi.Button = Library.Categories.Main:CreateButton({
            Name = categorysettings.Name,
            Icon = categorysettings.CategoryIcon or categorysettings.Icon,
            Size = categorysettings.CategorySize or categorysettings.Size,
            Window = window,
        })
    end

    categoryapi.Object = window
    Library.Categories[categorysettings.Name] = categoryapi

    rebuild()

    return categoryapi
end
