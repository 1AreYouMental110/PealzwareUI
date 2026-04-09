--[[
    PealzwareUI / components / Module.lua
    Toggleable module button with keybind, favorite pin, expand children,
    and the fixed hover/enabled color handling.
    Extracted from modern.lua's CreateModule (~line 4206).
]]

return function(modulesettings, children, categoryName, Library)
    local Palette  = Library.Palette
    local Color    = Library.Color
    local Tween    = Library.Tween
    local Utility  = Library.Utility
    local Assets   = Library.Assets
    local Controls = Library.Controls

    modulesettings.Function = Library.HookCallback(modulesettings.Function, modulesettings)
    modulesettings.Function = modulesettings.Function or function() end

    Library:Remove(modulesettings.Name)

    local moduleapi = {
        Enabled = false,
        Options = {},
        Bind = {},
        Index = Utility.GetTableSize(Library.Modules),
        ExtraText = modulesettings.ExtraText,
        Favorited = false,
        FavoriteOrder = 0,
        Hidden = modulesettings.Visible == false or modulesettings.Hidden == true,
        Name = modulesettings.Name,
        Category = categoryName,
    }

    -- ── Main button ──────────────────────────
    local modulebutton = Instance.new('TextButton')
    modulebutton.Name = modulesettings.Name
    modulebutton.Size = UDim2.fromOffset(220, 40)
    modulebutton.BackgroundColor3 = Palette.Main
    modulebutton.BorderSizePixel = 0
    modulebutton.AutoButtonColor = false
    modulebutton.ClipsDescendants = true
    modulebutton.Visible = not moduleapi.Hidden
    modulebutton.Text = '            ' .. modulesettings.Name
    modulebutton.TextXAlignment = Enum.TextXAlignment.Left
    modulebutton.TextColor3 = Color.Dark(Palette.Text, 0.16)
    modulebutton.TextSize = 14
    modulebutton.FontFace = Palette.Font
    modulebutton.Parent = children
    Utility.AddTooltip(modulebutton, Utility.ResolveTooltipText(modulesettings.Name, modulesettings.Tooltip, 'Module'))

    local modulestroke = Instance.new('UIStroke')
    modulestroke.Color = Palette.Text
    modulestroke.Thickness = 1
    modulestroke.Transparency = 1
    modulestroke.Parent = modulebutton

    -- Accent hover line (left edge)
    local hoverline = Instance.new('Frame')
    hoverline.Name = 'HoverLine'
    hoverline.AnchorPoint = Vector2.new(0, 0.5)
    hoverline.Position = UDim2.new(0, 0, 0.5, 0)
    hoverline.Size = UDim2.fromOffset(0, 24)
    hoverline.BackgroundColor3 = Palette.Text
    hoverline.BackgroundTransparency = 1
    hoverline.BorderSizePixel = 0
    hoverline.Parent = modulebutton
    Utility.AddCorner(hoverline, UDim.new(1, 0))

    -- Gradient for enabled state
    local gradient = Instance.new('UIGradient')
    gradient.Rotation = 90
    gradient.Enabled = false
    gradient.Parent = modulebutton

    -- Children frame (expanded settings)
    local modulechildren = Instance.new('Frame')
    modulechildren.Name = modulesettings.Name .. 'Children'
    modulechildren.Size = UDim2.new(1, 0, 0, 0)
    modulechildren.BackgroundColor3 = Color.Dark(Palette.Main, 0.02)
    modulechildren.BorderSizePixel = 0
    modulechildren.Visible = false
    modulechildren.Parent = children
    moduleapi.Children = modulechildren

    local childLayout = Instance.new('UIListLayout')
    childLayout.SortOrder = Enum.SortOrder.LayoutOrder
    childLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    childLayout.Parent = modulechildren

    -- Bottom divider (visible when enabled)
    local divider = Instance.new('Frame')
    divider.Name = 'Divider'
    divider.Size = UDim2.new(1, 0, 0, 1)
    divider.Position = UDim2.new(0, 0, 1, -1)
    divider.BackgroundColor3 = Color3.fromRGB(48, 48, 48)
    divider.BackgroundTransparency = 0.52
    divider.BorderSizePixel = 0
    divider.Visible = false
    divider.Parent = modulebutton

    -- ── Keybind display ──────────────────────
    local bind = Instance.new('TextButton')
    bind.Name = 'Bind'
    bind.Size = UDim2.fromOffset(20, 21)
    bind.Position = UDim2.new(1, -36, 0, 9)
    bind.AnchorPoint = Vector2.new(1, 0)
    bind.BackgroundColor3 = Color3.new(1, 1, 1)
    bind.BackgroundTransparency = 0.92
    bind.BorderSizePixel = 0
    bind.AutoButtonColor = false
    bind.Visible = false
    bind.Text = ''
    bind.Parent = modulebutton
    Utility.AddCorner(bind, UDim.new(0, 4))
    Utility.AddTooltip(bind, 'Click to bind')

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

    local bindcover = Instance.new('ImageLabel')
    bindcover.Name = 'Cover'
    bindcover.Size = UDim2.fromOffset(154, 40)
    bindcover.BackgroundTransparency = 1
    bindcover.Visible = false
    bindcover.Image = Assets.Get('bindbkg')
    bindcover.ScaleType = Enum.ScaleType.Slice
    bindcover.SliceCenter = Rect.new(0, 0, 141, 40)
    bindcover.Parent = modulebutton

    local bindcovertext = Instance.new('TextLabel')
    bindcovertext.Name = 'Text'
    bindcovertext.Size = UDim2.new(1, -10, 1, -3)
    bindcovertext.BackgroundTransparency = 1
    bindcovertext.Text = 'PRESS A KEY TO BIND'
    bindcovertext.TextColor3 = Palette.Text
    bindcovertext.TextSize = 11
    bindcovertext.FontFace = Palette.Font
    bindcovertext.Parent = bindcover

    -- ── Favorite pin ─────────────────────────
    local favorite = Instance.new('ImageButton')
    favorite.Name = 'Favorite'
    favorite.Size = UDim2.fromOffset(16, 16)
    favorite.Position = UDim2.fromOffset(11, 12)
    favorite.BackgroundTransparency = 1
    favorite.AutoButtonColor = false
    favorite.Image = Assets.Get('pin')
    favorite.ImageColor3 = Color.Dark(Palette.Text, 0.43)
    favorite.ImageTransparency = 0.15
    favorite.Visible = false
    favorite.Parent = modulebutton
    Utility.AddTooltip(favorite, 'Pin this module to the top of the tab')

    -- ── Dots (expand) ────────────────────────
    local dotsbutton = Instance.new('TextButton')
    dotsbutton.Name = 'Dots'
    dotsbutton.Size = UDim2.fromOffset(25, 40)
    dotsbutton.Position = UDim2.new(1, -25, 0, 0)
    dotsbutton.BackgroundTransparency = 1
    dotsbutton.Text = ''
    dotsbutton.Parent = modulebutton

    local dots = Instance.new('ImageLabel')
    dots.Name = 'Dots'
    dots.Size = UDim2.fromOffset(3, 16)
    dots.Position = UDim2.fromOffset(4, 12)
    dots.BackgroundTransparency = 1
    dots.Image = Assets.Get('dots')
    dots.ImageColor3 = Color.Light(Palette.Main, 0.37)
    dots.Parent = dotsbutton

    -- ── Maid (connection cleanup) ────────────
    Utility.AddMaid(moduleapi)

    local hovered = false
    local pressed = false
    local favoriteHovered = false

    -- ── Favorite visual helper ───────────────
    local function updateFavoriteVisual(instant)
        local targetColor = moduleapi.Favorited and Palette.Text
            or ((favoriteHovered or hovered) and Palette.Text or Color.Dark(Palette.Text, 0.43))
        local targetTransparency = moduleapi.Favorited and 0 or (favoriteHovered and 0 or 0.15)
        local targetSize = UDim2.fromOffset(favoriteHovered and 17 or 16, favoriteHovered and 17 or 16)

        if instant then
            favorite.ImageColor3 = targetColor
            favorite.ImageTransparency = targetTransparency
            favorite.Size = targetSize
            return
        end

        Tween:Play(favorite, Palette.TweenSmooth, {
            ImageColor3 = targetColor,
            ImageTransparency = targetTransparency,
        })
        Tween:Play(favorite, favoriteHovered and Palette.TweenBounce or Palette.TweenSmooth, {
            Size = targetSize,
        })
    end

    -- ── API ──────────────────────────────────
    local function showBindFeedback(text)
        bindcovertext.Text = text
        bindcover.Size = UDim2.fromOffset(
            Utility.GetTextSize(bindcovertext.Text, bindcovertext.TextSize, bindcovertext.FontFace).X + 20,
            40
        )
        bindcover.Visible = true
        task.delay(1, function()
            if bindcover.Parent and Library.Binding ~= moduleapi then
                bindcover.Visible = false
            end
        end)
    end

    function moduleapi:SetBind(tab, fromUser)
        self.Bind = table.clone(tab)

        if #tab <= 0 then
            bindtext.Visible = false
            bindicon.Visible = true
            bind.Size = UDim2.fromOffset(20, 21)
        else
            bind.Visible = true
            bindtext.Visible = true
            bindicon.Visible = false
            bindtext.Text = table.concat(tab, ' + '):upper()
            bind.Size = UDim2.fromOffset(
                math.max(Utility.GetTextSize(bindtext.Text, bindtext.TextSize, bindtext.FontFace).X + 10, 20),
                21
            )
        end

        bind.Visible = #tab > 0 or hovered or modulechildren.Visible

        if fromUser then
            showBindFeedback(#tab <= 0 and 'BIND REMOVED' or ('BOUND TO ' .. table.concat(tab, ' + '):upper()))
        end
    end

    function moduleapi:SetFavorite(state, order, skipSave)
        local nextState = state
        if nextState == nil then
            nextState = not self.Favorited
        end
        if nextState then
            if order == nil then
                Library.ModuleFavoriteCounter = (Library.ModuleFavoriteCounter or 0) + 1
                order = Library.ModuleFavoriteCounter
            else
                Library.ModuleFavoriteCounter = math.max(Library.ModuleFavoriteCounter or 0, order)
            end
        else
            order = 0
        end
        self.Favorited = nextState
        self.FavoriteOrder = order
        favorite.Visible = hovered or favoriteHovered or self.Favorited
        updateFavoriteVisual()
        if Library.UpdateModuleSorting then
            Library:UpdateModuleSorting(self.Category)
        end
        if not skipSave and Library.Loaded then
            Library:Save()
        end
    end

    function moduleapi:Toggle(multiple)
        self.Enabled = not self.Enabled
        divider.Visible = self.Enabled
        gradient.Enabled = self.Enabled

        -- ── BUG FIX: Correct color handling for enabled+hovered states ──
        -- Previously, hovering then leaving an enabled module would reset
        -- the background to near-disabled color. Now we keep accent tint.
        local targetTextColor = (hovered or modulechildren.Visible) and Palette.Text
            or Color.Dark(Palette.Text, 0.16)
        local targetBkgColor = hovered
            and Color.Light(Palette.Main, 0.16)
            or (modulechildren.Visible and Color.Light(Palette.Main, 0.02) or Palette.Main)
        local targetDotsColor = self.Enabled
            and Color3.fromRGB(50, 50, 50)
            or Color.Light(Palette.Main, 0.37)

        Tween:Play(modulebutton, Palette.TweenSmooth, {
            TextColor3 = targetTextColor,
            BackgroundColor3 = targetBkgColor,
        })
        Tween:Play(dots, Palette.TweenSmooth, {
            ImageColor3 = targetDotsColor,
        })

        bindicon.ImageColor3 = Color.Dark(Palette.Text, 0.43)
        bindtext.TextColor3 = Color.Dark(Palette.Text, 0.43)

        -- Disconnect all maid connections when disabled
        if not self.Enabled then
            for _, v in self.Connections do
                v:Disconnect()
            end
            table.clear(self.Connections)
        end

        if not multiple and Library.UpdateTextGUI then
            Library:UpdateTextGUI()
        end

        task.spawn(modulesettings.Function, self.Enabled)
    end

    moduleapi.ToggleButton = function()
        moduleapi:Toggle()
    end

    -- Attach all control factory methods
    for controlName, controlFactory in Controls do
        moduleapi['Create' .. controlName] = function(_, optionsettings)
            return controlFactory(optionsettings, modulechildren, moduleapi, Library)
        end
    end

    -- ── Bind interactions ────────────────────
    bind.MouseEnter:Connect(function()
        bindtext.Visible = false
        bindicon.Visible = true
        bindicon.Image = Assets.Get('edit')
        if not moduleapi.Enabled then
            bindicon.ImageColor3 = Color.Dark(Palette.Text, 0.16)
        end
    end)
    bind.MouseLeave:Connect(function()
        bindtext.Visible = #moduleapi.Bind > 0
        bindicon.Visible = not bindtext.Visible
        bindicon.Image = Assets.Get('bind')
        if not moduleapi.Enabled then
            bindicon.ImageColor3 = Color.Dark(Palette.Text, 0.43)
        end
    end)
    bind.MouseButton1Click:Connect(function()
        bindcovertext.Text = 'PRESS A KEY TO BIND'
        bindcover.Size = UDim2.fromOffset(
            Utility.GetTextSize(bindcovertext.Text, bindcovertext.TextSize).X + 20, 40
        )
        bindcover.Visible = true
        Library.Binding = moduleapi
    end)

    -- ── Favorite interactions ────────────────
    favorite.MouseEnter:Connect(function()
        favoriteHovered = true
        updateFavoriteVisual()
    end)
    favorite.MouseLeave:Connect(function()
        favoriteHovered = false
        updateFavoriteVisual()
        favorite.Visible = hovered or moduleapi.Favorited
    end)
    favorite.MouseButton1Down:Connect(function()
        Tween:Play(favorite, Palette.TweenClick, {
            Size = UDim2.fromOffset(14, 14),
        })
    end)
    favorite.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            Tween:Play(favorite, Palette.TweenBounce, {
                Size = UDim2.fromOffset(favoriteHovered and 17 or 16, favoriteHovered and 17 or 16),
            })
        end
    end)
    favorite.MouseButton1Click:Connect(function()
        moduleapi:SetFavorite()
    end)

    -- ── Dots (expand settings) ───────────────
    dotsbutton.MouseEnter:Connect(function()
        if not moduleapi.Enabled then
            dots.ImageColor3 = Palette.Text
        end
    end)
    dotsbutton.MouseLeave:Connect(function()
        if not moduleapi.Enabled then
            dots.ImageColor3 = Color.Light(Palette.Main, 0.37)
        end
    end)
    dotsbutton.MouseButton1Click:Connect(function()
        modulechildren.Visible = not modulechildren.Visible
    end)
    dotsbutton.MouseButton2Click:Connect(function()
        modulechildren.Visible = not modulechildren.Visible
    end)

    -- ── Hover group ──────────────────────────
    -- BUG FIX: The leave handler now correctly preserves enabled accent color.
    Utility.BindHoverGroup({modulebutton, bind, favorite, dotsbutton, bindcover}, function()
        -- ENTER
        hovered = true
        Tween:Play(modulebutton, Palette.TweenSmooth, {
            TextColor3 = Palette.Text,
            BackgroundColor3 = moduleapi.Enabled
                and Color.Light(Palette.Main, 0.14)
                or Color.Light(Palette.Main, 0.16),
        })
        Tween:Play(modulestroke, Palette.TweenSmooth, {
            Transparency = 0.18,
            Thickness = 1.35,
        })
        Tween:Play(hoverline, Palette.TweenSmooth, {
            BackgroundTransparency = 0.08,
            Size = UDim2.fromOffset(4, 26),
        })
        Tween:Play(bind, Palette.TweenSmooth, {
            BackgroundTransparency = 0.74,
        })
        bind.Visible = #moduleapi.Bind > 0 or hovered or modulechildren.Visible
        favorite.Visible = true
        updateFavoriteVisual()
    end, function()
        -- LEAVE
        hovered = false

        -- ── THE FIX: When enabled, keep a visible accent tint on leave ──
        if not moduleapi.Enabled and not modulechildren.Visible then
            Tween:Play(modulebutton, Palette.TweenSmooth, {
                TextColor3 = Color.Dark(Palette.Text, 0.16),
                BackgroundColor3 = Palette.Main,
            })
        else
            Tween:Play(modulebutton, Palette.TweenSmooth, {
                TextColor3 = Palette.Text,
                BackgroundColor3 = Color.Light(Palette.Main, 0.02),
            })
        end

        Tween:Play(modulestroke, Palette.TweenSmooth, {
            Transparency = 1,
            Thickness = 1,
        })
        Tween:Play(hoverline, Palette.TweenSmooth, {
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(0, 24),
        })
        Tween:Play(bind, Palette.TweenSmooth, {
            BackgroundTransparency = 0.92,
        })
        bind.Visible = #moduleapi.Bind > 0 or hovered or modulechildren.Visible
        favorite.Visible = favoriteHovered or moduleapi.Favorited
        updateFavoriteVisual()

        if pressed then
            pressed = false
            Tween:Play(modulebutton, Palette.TweenBounce, {
                Size = UDim2.fromOffset(220, 40),
            })
        end
    end)

    -- ── Press animation ──────────────────────
    modulebutton.MouseButton1Down:Connect(function()
        pressed = true
        Tween:Play(modulebutton, Palette.TweenFast, {
            Size = UDim2.fromOffset(216, 38),
            BackgroundColor3 = Color.Light(Palette.Main, 0.05),
        })
    end)
    modulebutton.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 and pressed then
            pressed = false
            Tween:Play(modulebutton, Palette.TweenBounce, {
                Size = UDim2.fromOffset(220, 40),
            })
        end
    end)
    modulebutton.MouseButton1Click:Connect(function()
        moduleapi:Toggle()
    end)
    modulebutton.MouseButton2Click:Connect(function()
        modulechildren.Visible = not modulechildren.Visible
    end)

    -- ── Auto-resize children ─────────────────
    childLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
        modulechildren.Size = UDim2.new(1, 0, 0, childLayout.AbsoluteContentSize.Y)
    end)

    moduleapi.Object = modulebutton
    Library.Modules[modulesettings.Name] = moduleapi
    updateFavoriteVisual(true)

    if Library.UpdateModuleSorting then
        Library:UpdateModuleSorting(categoryName)
    end

    return moduleapi
end
