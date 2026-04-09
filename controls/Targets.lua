--[[
    PealzwareUI / controls / Targets.lua
    Target selection control (Players/NPCs toggle).
    Ported from modern.lua's Targets and TargetsButton components.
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
        Type = 'Targets',
        Players = optionsettings.DefaultPlayers ~= false,
        NPCs = optionsettings.DefaultNPCs or false,
        Index = 0,
    }

    local container = Instance.new('TextButton')
    container.Name = optionsettings.Name .. 'Targets'
    container.Size = UDim2.new(1, 0, 0, 30)
    container.BackgroundColor3 = Color.Dark(children.BackgroundColor3, optionsettings.Darker and 0.02 or 0)
    container.BorderSizePixel = 0
    container.AutoButtonColor = false
    container.Visible = optionsettings.Visible == nil or optionsettings.Visible
    container.Text = ''
    container.Parent = children
    Utility.AddTooltip(container, Utility.ResolveTooltipText(optionsettings.Name, optionsettings.Tooltip, 'Targets'))

    local title = Instance.new('TextLabel')
    title.Size = UDim2.new(0.5, 0, 0, 30)
    title.Position = UDim2.fromOffset(10, 0)
    title.BackgroundTransparency = 1
    title.Text = optionsettings.Name or 'Targets'
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = Color.Dark(Palette.Text, 0.16)
    title.TextSize = 13
    title.FontFace = Palette.Font
    title.Parent = container

    -- Players toggle icon
    local playersBtn = Instance.new('ImageButton')
    playersBtn.Size = UDim2.fromOffset(18, 18)
    playersBtn.Position = UDim2.new(1, -50, 0, 6)
    playersBtn.BackgroundTransparency = 1
    playersBtn.Image = Assets.Get(optionapi.Players and 'targetplayers2' or 'targetplayers1')
    playersBtn.ImageColor3 = optionapi.Players and Palette.AccentColor or Color.Dark(Palette.Text, 0.4)
    playersBtn.Parent = container

    -- NPCs toggle icon
    local npcsBtn = Instance.new('ImageButton')
    npcsBtn.Size = UDim2.fromOffset(18, 18)
    npcsBtn.Position = UDim2.new(1, -26, 0, 6)
    npcsBtn.BackgroundTransparency = 1
    npcsBtn.Image = Assets.Get(optionapi.NPCs and 'targetnpc2' or 'targetnpc1')
    npcsBtn.ImageColor3 = optionapi.NPCs and Palette.AccentColor or Color.Dark(Palette.Text, 0.4)
    npcsBtn.Parent = container

    local function updateVisuals()
        playersBtn.Image = Assets.Get(optionapi.Players and 'targetplayers2' or 'targetplayers1')
        playersBtn.ImageColor3 = optionapi.Players and Palette.AccentColor or Color.Dark(Palette.Text, 0.4)
        npcsBtn.Image = Assets.Get(optionapi.NPCs and 'targetnpc2' or 'targetnpc1')
        npcsBtn.ImageColor3 = optionapi.NPCs and Palette.AccentColor or Color.Dark(Palette.Text, 0.4)
    end

    function optionapi:Save(tab)
        tab[optionsettings.Name] = {Players = self.Players, NPCs = self.NPCs}
    end

    function optionapi:Load(tab)
        self.Players = tab.Players ~= false
        self.NPCs = tab.NPCs or false
        updateVisuals()
    end

    function optionapi:Toggle()
        -- cycle: players → npcs → both → players
    end

    function optionapi:Color(hue, sat, val, rainbowcheck)
        local col = rainbowcheck
            and Color3.fromHSV(Color.AccentFromHue((hue - (self.Index * 0.075)) % 1))
            or Color3.fromHSV(hue, sat, val)
        if optionapi.Players then playersBtn.ImageColor3 = col end
        if optionapi.NPCs then npcsBtn.ImageColor3 = col end
    end

    playersBtn.MouseButton1Click:Connect(function()
        Library.Sound:Click()
        optionapi.Players = not optionapi.Players
        updateVisuals()
        optionsettings.Function(optionapi.Players, optionapi.NPCs)
    end)

    npcsBtn.MouseButton1Click:Connect(function()
        Library.Sound:Click()
        optionapi.NPCs = not optionapi.NPCs
        updateVisuals()
        optionsettings.Function(optionapi.Players, optionapi.NPCs)
    end)

    container.MouseEnter:Connect(function()
        Tween:Play(title, Palette.TweenSmooth, {TextColor3 = Palette.Text})
    end)
    container.MouseLeave:Connect(function()
        Tween:Play(title, Palette.TweenSmooth, {TextColor3 = Color.Dark(Palette.Text, 0.16)})
    end)

    optionapi.Object = container
    api.Options[optionsettings.Name] = optionapi
    return optionapi
end
