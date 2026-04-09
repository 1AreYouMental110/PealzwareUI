--[[
    PealzwareUI / controls / Button.lua
    Clickable action button with press-squish and hover-lift animation.

    IMPROVED: Replaced flat color-change hover with scale + accent-line
    animation that feels more polished.
]]

return function(optionsettings, children, api, Library)
    local Palette = Library.Palette
    local Color   = Library.Color
    local Tween   = Library.Tween
    local Utility = Library.Utility
    local Sound   = Library.Sound

    optionsettings.Function = Library.HookCallback(optionsettings.Function, optionsettings)
    optionsettings.Function = optionsettings.Function or function() end

    local button = Instance.new('TextButton')
    button.Name = optionsettings.Name .. 'Button'
    button.Size = UDim2.new(1, 0, 0, 31)
    button.BackgroundColor3 = Color.Dark(children.BackgroundColor3, optionsettings.Darker and 0.02 or 0)
    button.BorderSizePixel = 0
    button.AutoButtonColor = false
    button.Visible = optionsettings.Visible == nil or optionsettings.Visible
    button.Text = ''
    button.Parent = children
    Utility.AddTooltip(button, Utility.ResolveTooltipText(optionsettings.Name, optionsettings.Tooltip, 'Button'))

    local bkg = Instance.new('Frame')
    bkg.Size = UDim2.fromOffset(200, 27)
    bkg.Position = UDim2.fromOffset(10, 2)
    bkg.BackgroundColor3 = Color.Light(Palette.Main, 0.05)
    bkg.ClipsDescendants = true
    bkg.Parent = button
    Utility.AddCorner(bkg)

    local stroke = Instance.new('UIStroke')
    stroke.Color = Palette.Text
    stroke.Thickness = 1
    stroke.Transparency = 1
    stroke.Parent = bkg

    -- IMPROVED: accent line on the left edge (shows on hover)
    local accentLine = Instance.new('Frame')
    accentLine.Name = 'AccentLine'
    accentLine.AnchorPoint = Vector2.new(0, 0.5)
    accentLine.Position = UDim2.new(0, 0, 0.5, 0)
    accentLine.Size = UDim2.fromOffset(0, 19)
    accentLine.BackgroundColor3 = Palette.AccentColor
    accentLine.BackgroundTransparency = 1
    accentLine.BorderSizePixel = 0
    accentLine.Parent = bkg
    Utility.AddCorner(accentLine, UDim.new(1, 0))

    local label = Instance.new('TextLabel')
    label.Size = UDim2.new(1, -4, 1, -4)
    label.Position = UDim2.fromOffset(2, 2)
    label.BackgroundColor3 = Palette.Main
    label.Text = optionsettings.Name
    label.TextColor3 = Color.Dark(Palette.Text, 0.16)
    label.TextSize = 14
    label.FontFace = Palette.Font
    label.Parent = bkg
    Utility.AddCorner(label, UDim.new(0, 4))

    -- Scale for press animation
    local btnScale = Instance.new('UIScale')
    btnScale.Scale = 1
    btnScale.Parent = button

    local hovered = false

    Utility.BindHoverGroup({button, bkg, label}, function()
        hovered = true
        Sound:Hover()
        -- IMPROVED: scale-lift + accent line slide-in
        Tween:Play(btnScale, Palette.TweenHover, {Scale = 1.02})
        Tween:Play(bkg, Palette.TweenSmooth, {
            BackgroundColor3 = Color.Light(Palette.Main, 0.18),
        })
        Tween:Play(label, Palette.TweenSmooth, {
            TextColor3 = Palette.Text,
            BackgroundColor3 = Color.Light(Palette.Main, 0.06)
        })
        Tween:Play(stroke, Palette.TweenSmooth, {
            Transparency = 0.85,
            Thickness = 1
        })
        Tween:Play(accentLine, Palette.TweenSmooth, {
            BackgroundTransparency = 0.15,
            Size = UDim2.fromOffset(3, 21)
        })
    end, function()
        hovered = false
        Tween:Play(btnScale, Palette.TweenBounce, {Scale = 1})
        Tween:Play(bkg, Palette.TweenSmooth, {
            BackgroundColor3 = Color.Light(Palette.Main, 0.05),
        })
        Tween:Play(label, Palette.TweenSmooth, {
            TextColor3 = Color.Dark(Palette.Text, 0.16),
            BackgroundColor3 = Palette.Main
        })
        Tween:Play(stroke, Palette.TweenSmooth, {
            Transparency = 1,
            Thickness = 1
        })
        Tween:Play(accentLine, Palette.TweenSmooth, {
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(0, 19)
        })
    end)

    -- Press: squish down
    button.MouseButton1Down:Connect(function()
        Tween:Play(btnScale, Palette.TI_BtnShrink, {Scale = 0.97})
    end)
    button.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            Tween:Play(btnScale, Palette.TI_BtnBounce, {Scale = hovered and 1.02 or 1})
        end
    end)
    button.MouseButton1Click:Connect(function()
        Sound:Click()
        optionsettings.Function()
    end)
end
