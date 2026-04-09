--[[
    PealzwareUI / controls / Toggle.lua
    iOS-style toggle switch with knob animation.

    BUG FIX: Previous version had hover overriding the enabled accent color
    on the knob holder. Now the enabled state is always preserved visually.

    IMPROVED: Hover uses scale+glow animation instead of simple color change.
]]

return function(optionsettings, children, api, Library)
    local Palette  = Library.Palette
    local Color    = Library.Color
    local Tween    = Library.Tween
    local Utility  = Library.Utility
    local Sound    = Library.Sound

    optionsettings.Function = Library.HookCallback(optionsettings.Function, optionsettings)
    local optionapi = {
        Type = 'Toggle',
        Enabled = false,
        Index = Library.GetTableSize(api.Options),
    }

    local toggle = Instance.new('TextButton')
    toggle.Name = optionsettings.Name .. 'Toggle'
    toggle.Size = UDim2.new(1, 0, 0, 30)
    toggle.BackgroundColor3 = Color.Dark(children.BackgroundColor3, optionsettings.Darker and 0.02 or 0)
    toggle.BorderSizePixel = 0
    toggle.AutoButtonColor = false
    toggle.Visible = optionsettings.Visible == nil or optionsettings.Visible
    toggle.Text = '          ' .. optionsettings.Name
    toggle.TextXAlignment = Enum.TextXAlignment.Left
    toggle.TextColor3 = Color.Dark(Palette.Text, 0.16)
    toggle.TextSize = 14
    toggle.FontFace = Palette.Font
    toggle.Parent = children
    Utility.AddTooltip(toggle, Utility.ResolveTooltipText(optionsettings.Name, optionsettings.Tooltip, 'Toggle'))

    -- Knob track
    local knobholder = Instance.new('Frame')
    knobholder.Name = 'Knob'
    knobholder.Size = UDim2.fromOffset(22, 12)
    knobholder.Position = UDim2.new(1, -30, 0, 9)
    knobholder.BackgroundColor3 = Color.Light(Palette.Main, 0.14)
    knobholder.Parent = toggle
    Utility.AddCorner(knobholder, UDim.new(1, 0))

    -- Knob circle
    local knob = Instance.new('Frame')
    knob.Name = 'Knob'
    knob.Size = UDim2.fromOffset(8, 8)
    knob.Position = UDim2.fromOffset(2, 2)
    knob.BackgroundColor3 = Palette.Main
    knob.Parent = knobholder
    Utility.AddCorner(knob, UDim.new(1, 0))

    -- Scale container for hover animation
    local toggleScale = Instance.new('UIScale')
    toggleScale.Scale = 1
    toggleScale.Parent = toggle

    local hovered = false
    local pressed = false
    optionsettings.Function = optionsettings.Function or function() end

    -- ── Accent color for enabled state ────────
    local function getAccentColor()
        local guiColor = Library.GUIColor
        if not guiColor then
            return Palette.AccentColor
        end
        local rainbowCheck = guiColor.Rainbow and Library.RainbowMode and Library.RainbowMode.Value ~= 'Retro'
        if rainbowCheck then
            return Color3.fromHSV(Color.AccentFromHue((guiColor.Hue - (optionapi.Index * 0.075)) % 1))
        end
        return Color3.fromHSV(guiColor.Hue, guiColor.Sat, guiColor.Value)
    end

    -- ── Save / Load ───────────────────────────
    function optionapi:Save(tab)
        tab[optionsettings.Name] = {Enabled = self.Enabled}
    end

    function optionapi:Load(tab)
        if self.Enabled ~= tab.Enabled then
            self:Toggle()
        end
    end

    function optionapi:Color(hue, sat, val, rainbowcheck)
        if self.Enabled then
            Tween:Cancel(knobholder)
            knobholder.BackgroundColor3 = rainbowcheck
                and Color3.fromHSV(Color.AccentFromHue((hue - (self.Index * 0.075)) % 1))
                or Color3.fromHSV(hue, sat, val)
        end
    end

    function optionapi:SetValue(enabled)
        if self.Enabled ~= enabled then
            self:Toggle()
        end
    end

    function optionapi:Toggle()
        self.Enabled = not self.Enabled

        -- BUG FIX: Always use accent color when enabled, regardless of hover state
        local targetTrackColor
        if self.Enabled then
            targetTrackColor = getAccentColor()
        else
            targetTrackColor = hovered and Color.Light(Palette.Main, 0.37) or Color.Light(Palette.Main, 0.14)
        end

        Tween:Play(knobholder, Palette.TweenSmooth, {
            BackgroundColor3 = targetTrackColor
        })
        Tween:Play(knob, Palette.TweenBounce, {
            Position = UDim2.fromOffset(self.Enabled and 12 or 2, 2),
            BackgroundColor3 = self.Enabled and Color3.new(1, 1, 1) or Palette.Main,
        })
        Tween:Play(toggle, Palette.TweenSmooth, {
            TextColor3 = self.Enabled and Palette.Text or (hovered and Palette.Text or Color.Dark(Palette.Text, 0.16))
        })

        Sound:Toggle()
        optionsettings.Function(self.Enabled)
    end

    optionapi.ToggleButton = function()
        optionapi:Toggle()
    end

    -- ── Hover: scale + knob grow animation ────
    toggle.MouseEnter:Connect(function()
        hovered = true
        -- IMPROVED: subtle scale-up instead of just color change
        Tween:Play(toggleScale, Palette.TweenHover, {Scale = 1.015})

        if not optionapi.Enabled then
            Tween:Play(knobholder, Palette.TweenSmooth, {
                BackgroundColor3 = Color.Light(Palette.Main, 0.37)
            })
        end
        Tween:Play(toggle, Palette.TweenSmooth, {
            TextColor3 = Palette.Text
        })
        Tween:Play(knob, Palette.TweenSmooth, {
            Size = UDim2.fromOffset(10, 10),
            Position = UDim2.fromOffset(optionapi.Enabled and 11 or 1, 1)
        })
    end)

    toggle.MouseLeave:Connect(function()
        hovered = false
        Tween:Play(toggleScale, Palette.TweenBounce, {Scale = 1})

        -- BUG FIX: When enabled, keep accent color on leave (not dim gray)
        if not optionapi.Enabled then
            Tween:Play(knobholder, Palette.TweenSmooth, {
                BackgroundColor3 = Color.Light(Palette.Main, 0.14)
            })
        end
        Tween:Play(toggle, Palette.TweenSmooth, {
            TextColor3 = optionapi.Enabled and Palette.Text or Color.Dark(Palette.Text, 0.16)
        })
        Tween:Play(knob, Palette.TweenSmooth, {
            Size = UDim2.fromOffset(8, 8),
            Position = UDim2.fromOffset(optionapi.Enabled and 12 or 2, 2)
        })
        pressed = false
    end)

    -- ── Press: squish animation ───────────────
    toggle.MouseButton1Down:Connect(function()
        pressed = true
        Tween:Play(toggleScale, Palette.TI_BtnShrink, {Scale = 0.98})
        Tween:Play(knob, Palette.TweenClick, {
            Size = UDim2.fromOffset(7, 7),
            Position = UDim2.fromOffset(optionapi.Enabled and 13 or 3, 3)
        })
    end)

    toggle.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 and pressed then
            pressed = false
            Tween:Play(toggleScale, Palette.TI_BtnBounce, {Scale = hovered and 1.015 or 1})
            Tween:Play(knob, Palette.TweenBounce, {
                Size = UDim2.fromOffset(hovered and 10 or 8, hovered and 10 or 8),
                Position = UDim2.fromOffset(
                    optionapi.Enabled and (hovered and 11 or 12) or (hovered and 1 or 2),
                    hovered and 1 or 2
                )
            })
        end
    end)

    toggle.MouseButton1Click:Connect(function()
        optionapi:Toggle()
    end)

    -- ── Default value ─────────────────────────
    if optionsettings.Default then
        optionapi:Toggle()
    end

    optionapi.Object = toggle
    api.Options[optionsettings.Name] = optionapi
    return optionapi
end
