--[[
    PealzwareUI / Library.lua
    Entry point for the extracted multi-file Pealzware UI library.

    Usage:
        local repo = 'https://raw.githubusercontent.com/your/repo/main/'
        local Library = loadstring(game:HttpGet(repo .. 'Library.lua'))()(repo)
]]

local function normalizeRepo(repo)
    if not repo or repo == '' then
        return nil
    end
    if repo:sub(-1) ~= '/' then
        repo ..= '/'
    end
    return repo
end

return function(repoOrOptions)
    local sharedEnv = rawget(_G, 'shared')
    if type(sharedEnv) ~= 'table' then
        sharedEnv = {}
        rawset(_G, 'shared', sharedEnv)
    end

    if sharedEnv.PealzwareUI and sharedEnv.PealzwareUI.Uninject then
        pcall(function()
            sharedEnv.PealzwareUI:Uninject(true)
        end)
    end

    local options = type(repoOrOptions) == 'table' and repoOrOptions or {}
    local repo = normalizeRepo(type(repoOrOptions) == 'string' and repoOrOptions or options.Repo)
        or normalizeRepo(sharedEnv.PealzwareUIRepo)
        or normalizeRepo(getgenv and getgenv().PealzwareUIRepo)

    local function loadRemote(path)
        assert(repo, 'PealzwareUI requires a repo URL. Call Library.lua as ...(repo).')
        local source = game:HttpGet(repo .. path)
        local chunk, err = loadstring(source, '@PealzwareUI/' .. path)
        assert(chunk, err)
        return chunk()
    end

    local Services = loadRemote('core/Services.lua')
    local Assets = loadRemote('core/Assets.lua')
    local Palette = loadRemote('core/Palette.lua')
    local Color = loadRemote('core/Color.lua')
    local Tween = loadRemote('core/Tween.lua')

    Color.SetPalette(Palette)

    sharedEnv._PealzwareUI_Services = Services
    sharedEnv._PealzwareUI_Assets = Assets
    sharedEnv._PealzwareUI_Palette = Palette
    sharedEnv._PealzwareUI_Color = Color
    sharedEnv._PealzwareUI_Tween = Tween

    local Utility = loadRemote('core/Utility.lua')
    local Registry = loadRemote('core/Registry.lua')
    local Sound = loadRemote('core/Sound.lua')

    local rawControls = {
        Button = loadRemote('controls/Button.lua'),
        ColorSlider = loadRemote('controls/ColorSlider.lua'),
        Divider = loadRemote('controls/Divider.lua'),
        Dropdown = loadRemote('controls/Dropdown.lua'),
        KeyPicker = loadRemote('controls/KeyPicker.lua'),
        Label = loadRemote('controls/Label.lua'),
        Slider = loadRemote('controls/Slider.lua'),
        Targets = loadRemote('controls/Targets.lua'),
        TextBox = loadRemote('controls/TextBox.lua'),
        TextList = loadRemote('controls/TextList.lua'),
        Toggle = loadRemote('controls/Toggle.lua'),
        TwoSlider = loadRemote('controls/TwoSlider.lua'),
    }

    local Components = {
        Notification = loadRemote('components/Notification.lua'),
        Module = loadRemote('components/Module.lua'),
        Category = loadRemote('components/Category.lua'),
        Overlay = loadRemote('components/Overlay.lua'),
        CategoryList = loadRemote('components/CategoryList.lua'),
        Search = loadRemote('components/Search.lua'),
        Legit = loadRemote('components/Legit.lua'),
        Window = loadRemote('components/Window.lua'),
    }

    local Library = {
        Name = options.Name or 'Pealzware UI',
        Version = options.Version or '1.0.0',
        Repo = repo,
        ConfigFolder = options.ConfigFolder or 'PealzwareUISettings',
        Services = Services,
        Assets = Assets,
        Palette = Palette,
        Color = Color,
        Tween = Tween,
        Utility = Utility,
        Registry = Registry,
        Sound = Sound,
        Components = Components,
        Controls = {},
        Categories = {},
        Modules = {},
        Windows = {},
        Profiles = {{Name = 'default', Bind = {}}},
        Profile = 'default',
        Binding = nil,
        Loaded = false,
        Gui = nil,
        ScaledGui = nil,
        ClickGui = nil,
        Scale = nil,
        Notifications = nil,
        Watermark = nil,
        TextGUI = nil,
        Search = nil,
        Legit = nil,
        ModuleFavoriteCounter = 0,
        ScaleEnabled = true,
        BlurEnabled = true,
        TextGUIEnabled = true,
        FontColor = Palette.Text,
        MainColor = Palette.Main,
        AccentColor = Palette.AccentColor,
        BackgroundColor = Palette.BackgroundColor,
        OutlineColor = Palette.OutlineColor,
    }

    local env = getgenv and getgenv() or sharedEnv
    env.Options = env.Options or {}
    env.Toggles = env.Toggles or {}
    env.PealzwareUI = Library
    Library.Options = env.Options
    Library.Toggles = env.Toggles

    function Library:GiveSignal(signal)
        self.Registry:GiveSignal(signal)
        return signal
    end

    Library.Clean = Library.GiveSignal
    Library.GetTableSize = Utility.GetTableSize
    Library.Create = Utility.Create

    function Library:GetDarkerColor(col)
        return self.Color.GetDarker(col)
    end

    function Library:Notify(title, text, duration, notifType)
        self.Notifications:Create(title, text, duration, notifType)
    end

    function Library.HookCallback(callback, descriptor)
        if type(callback) ~= 'function' then
            return callback
        end

        return function(...)
            local ok, result = xpcall(callback, debug.traceback, ...)
            if not ok then
                warn(result)
                if Library.Notifications then
                    Library.Notifications:Create(
                        tostring((descriptor and descriptor.Name) or Library.Name),
                        tostring(result),
                        6,
                        'alert'
                    )
                end
                return nil
            end
            return result
        end
    end

    local function registerControl(name, factory)
        Library.Controls[name] = function(settings, children, api, lib)
            local option = factory(settings, children, api, lib)
            if option and settings and settings.Name then
                lib.Options[settings.Name] = option
                if option.Type == 'Toggle' then
                    lib.Toggles[settings.Name] = option
                end
            end
            -- OnChanged compatibility: wraps Function so callers
            -- can attach callbacks after creation (PealLib pattern).
            if option and not option.OnChanged then
                option.OnChanged = function(self, fn)
                    local prev = settings.Function or function() end
                    settings.Function = function(...)
                        prev(...)
                        fn(...)
                    end
                    return self
                end
            end
            return option
        end
    end

    for name, factory in rawControls do
        registerControl(name, factory)
    end

    local function ensureFolder(path)
        if not isfolder(path) then
            makefolder(path)
        end
    end

    function Library:EnsureConfigFolders()
        ensureFolder(self.ConfigFolder)
        ensureFolder(self.ConfigFolder .. '/themes')
        ensureFolder(self.ConfigFolder .. '/settings')
    end

    function Library:ShouldIgnoreOption(name)
        return self.SaveManager
            and self.SaveManager.Ignore
            and self.SaveManager.Ignore[name] == true
    end

    function Library:BuildRoot()
        local gui = Instance.new('ScreenGui')
        gui.Name = Utility.RandomString(12)
        gui.DisplayOrder = 9999999
        gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
        gui.IgnoreGuiInset = true
        pcall(function()
            gui.OnTopOfCoreBlur = true
        end)

        if gethui then
            gui.Parent = gethui()
        elseif Services.CoreGui then
            gui.Parent = Services.CoreGui
        else
            gui.Parent = Services.LocalPlayer:FindFirstChildOfClass('PlayerGui')
        end
        gui.ResetOnSpawn = false
        self.Gui = gui

        local scaledgui = Instance.new('Frame')
        scaledgui.Name = 'ScaledGui'
        scaledgui.Size = UDim2.fromScale(1, 1)
        scaledgui.BackgroundTransparency = 1
        scaledgui.Parent = gui
        self.ScaledGui = scaledgui

        local clickgui = Instance.new('Frame')
        clickgui.Name = 'ClickGui'
        clickgui.Size = UDim2.fromScale(1, 1)
        clickgui.BackgroundTransparency = 1
        clickgui.Visible = options.AutoShow ~= false
        clickgui.Parent = scaledgui
        self.ClickGui = clickgui

        local scale = Instance.new('UIScale')
        scale.Scale = options.Scale or math.max(gui.AbsoluteSize.X / 1920, Utility.IsMobile() and 0.5 or 0.68)
        scale.Parent = scaledgui
        self.Scale = scale

        local tooltip = Instance.new('TextLabel')
        tooltip.Name = 'Tooltip'
        tooltip.Position = UDim2.fromScale(-1, -1)
        tooltip.ZIndex = 5
        tooltip.BackgroundColor3 = Color.Dark(Palette.Main, 0.02)
        tooltip.Visible = false
        tooltip.Text = ''
        tooltip.TextColor3 = Color.Dark(Palette.Text, 0.16)
        tooltip.TextSize = 12
        tooltip.FontFace = Palette.Font
        tooltip.Parent = scaledgui
        local toolblur = Utility.AddBlur(tooltip)
        Utility.AddCorner(tooltip)
        self.Tooltip = tooltip
        self.ToolBlur = toolblur
        Utility.SetTooltipRefs(tooltip, toolblur, scale)

        Sound.SetParent(gui)

        local function updateScale()
            scaledgui.Size = UDim2.fromScale(1 / scale.Scale, 1 / scale.Scale)
        end

        updateScale()
        self:GiveSignal(gui:GetPropertyChangedSignal('AbsoluteSize'):Connect(function()
            if self.ScaleEnabled then
                scale.Scale = math.max(gui.AbsoluteSize.X / 1920, Utility.IsMobile() and 0.5 or 0.68)
            end
        end))
        self:GiveSignal(scale:GetPropertyChangedSignal('Scale'):Connect(updateScale))
    end

    function Library:CreateOverlayBar()
        if self.Overlays then
            return self.Overlays
        end

        local bar = Instance.new('Frame')
        bar.Name = 'OverlayBar'
        bar.Size = UDim2.new(0, 0, 0, 34)
        bar.Position = UDim2.new(1, -14, 1, -46)
        bar.AnchorPoint = Vector2.new(1, 1)
        bar.BackgroundColor3 = Color.Dark(Palette.Main, 0.02)
        bar.BackgroundTransparency = 0.15
        bar.Visible = self.ClickGui.Visible
        bar.Parent = self.ScaledGui
        Utility.AddBlur(bar)
        Utility.AddCorner(bar)

        local layout = Instance.new('UIListLayout')
        layout.FillDirection = Enum.FillDirection.Horizontal
        layout.VerticalAlignment = Enum.VerticalAlignment.Center
        layout.Padding = UDim.new(0, 6)
        layout.Parent = bar

        local padding = Instance.new('UIPadding')
        padding.PaddingLeft = UDim.new(0, 10)
        padding.PaddingRight = UDim.new(0, 10)
        padding.Parent = bar

        local overlays = {
            Object = bar,
            Options = {},
        }

        function overlays:CreateToggle(toggleSettings)
            local toggle = {
                Enabled = false,
                Name = toggleSettings.Name,
            }

            local button = Instance.new('TextButton')
            button.Name = toggleSettings.Name
            button.Size = UDim2.fromOffset(28, 28)
            button.BackgroundTransparency = 1
            button.AutoButtonColor = false
            button.Text = ''
            button.Parent = bar

            local scale = Instance.new('UIScale')
            scale.Scale = 1
            scale.Parent = button

            local background = Instance.new('Frame')
            background.Size = UDim2.fromOffset(24, 24)
            background.Position = UDim2.fromOffset(2, 2)
            background.BackgroundColor3 = Color.Light(Palette.Main, 0.05)
            background.BorderSizePixel = 0
            background.Parent = button
            Utility.AddCorner(background, UDim.new(0, 6))
            background:SendToBack()

            local icon = Instance.new('ImageLabel')
            icon.Size = toggleSettings.Size or UDim2.fromOffset(14, 14)
            icon.Position = toggleSettings.Position or UDim2.new(0.5, -7, 0.5, -7)
            icon.BackgroundTransparency = 1
            icon.Image = toggleSettings.Icon
            icon.ImageColor3 = Color.Dark(Palette.Text, 0.4)
            icon.Parent = button

            function toggle:Toggle()
                self.Enabled = not self.Enabled
                Tween:Play(background, Palette.TweenSmooth, {
                    BackgroundColor3 = self.Enabled and Palette.AccentColor or Color.Light(Palette.Main, 0.05),
                })
                Tween:Play(icon, Palette.TweenSmooth, {
                    ImageColor3 = self.Enabled and Palette.Text or Color.Dark(Palette.Text, 0.4),
                })
                if toggleSettings.Function then
                    task.spawn(toggleSettings.Function, self.Enabled)
                end
            end

            button.MouseEnter:Connect(function()
                Tween:Play(scale, Palette.TweenHover, {Scale = 1.05})
                if not toggle.Enabled then
                    Tween:Play(icon, Palette.TweenSmooth, {ImageColor3 = Palette.Text})
                end
            end)
            button.MouseLeave:Connect(function()
                Tween:Play(scale, Palette.TweenBounce, {Scale = 1})
                if not toggle.Enabled then
                    Tween:Play(icon, Palette.TweenSmooth, {
                        ImageColor3 = Color.Dark(Palette.Text, 0.4),
                    })
                end
            end)
            button.MouseButton1Click:Connect(function()
                toggle:Toggle()
            end)

            toggle.Object = button
            overlays.Options[toggleSettings.Name] = toggle
            return toggle
        end

        layout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
            bar.Size = UDim2.fromOffset(layout.AbsoluteContentSize.X + 20, 34)
        end)

        self:GiveSignal(self.ClickGui:GetPropertyChangedSignal('Visible'):Connect(function()
            bar.Visible = self.ClickGui.Visible
        end))

        self.Overlays = overlays
        return overlays
    end

    function Library:CreateGUI()
        if self.Categories.Main then
            return self.Categories.Main
        end

        local window = Components.Window(self)
        self.MainWindow = window
        return window
    end

    function Library:CreateCategory(categorysettings)
        return Components.Category(categorysettings, self)
    end

    function Library:CreateOverlay(categorysettings)
        return Components.Overlay(categorysettings, self)
    end

    function Library:CreateCategoryList(categorysettings)
        return Components.CategoryList(categorysettings, self)
    end

    function Library:CreateSearch()
        if self.Search then
            return self.Search
        end

        self.Search = Components.Search(self)
        return self.Search
    end

    function Library:CreateLegit()
        if self.Legit then
            return self.Legit
        end

        self.Legit = Components.Legit(self)
        return self.Legit
    end

    function Library:CreateNotification(title, text, duration, notifType)
        self.Notifications:Create(title, text, duration, notifType)
    end

    function Library:BuildTextGUI()
        if self.TextGUI then
            return self.TextGUI
        end

        local holder = Instance.new('Frame')
        holder.Name = 'TextGUI'
        holder.Size = UDim2.fromOffset(230, 30)
        holder.Position = UDim2.fromOffset(12, 56)
        holder.BackgroundTransparency = 1
        holder.Visible = self.TextGUIEnabled
        holder.Parent = self.ScaledGui

        local layout = Instance.new('UIListLayout')
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Padding = UDim.new(0, 2)
        layout.Parent = holder

        self.TextGUI = holder
        self.TextGUILayout = layout
        return holder
    end

    function Library:UpdateTextGUI()
        if not self.TextGUI then
            return
        end

        for _, child in self.TextGUI:GetChildren() do
            if child:IsA('TextLabel') then
                child:Destroy()
            end
        end

        local enabled = {}
        for name, module in self.Modules do
            if module.Enabled and not module.Hidden then
                table.insert(enabled, name)
            end
        end

        table.sort(enabled, function(a, b)
            return #a > #b
        end)

        self.TextGUI.Visible = self.TextGUIEnabled and #enabled > 0

        for index, name in enabled do
            local label = Instance.new('TextLabel')
            label.Name = name
            label.Size = UDim2.fromOffset(220, 16)
            label.BackgroundTransparency = 1
            label.Text = name
            label.TextColor3 = self.Palette.AccentColor
            label.TextSize = 13
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.FontFace = self.Palette.FontSemiBold or self.Palette.Font
            label.LayoutOrder = index
            label.Parent = self.TextGUI
        end
    end

    function Library:SetWatermark(text)
        if not self.Watermark then
            local frame = Instance.new('Frame')
            frame.Name = 'Watermark'
            frame.Size = UDim2.fromOffset(220, 28)
            frame.Position = UDim2.fromOffset(12, 14)
            frame.BackgroundColor3 = Color.Dark(self.Palette.Main, 0.02)
            frame.BackgroundTransparency = 0.1
            frame.Parent = self.ScaledGui
            Utility.AddBlur(frame)
            Utility.AddCorner(frame, UDim.new(0, 6))

            local dot = Instance.new('Frame')
            dot.Name = 'Dot'
            dot.Size = UDim2.fromOffset(8, 8)
            dot.Position = UDim2.fromOffset(10, 10)
            dot.BackgroundColor3 = self.Palette.AccentColor
            dot.BorderSizePixel = 0
            dot.Parent = frame
            Utility.AddCorner(dot, UDim.new(1, 0))

            local label = Instance.new('TextLabel')
            label.Name = 'Text'
            label.Size = UDim2.new(1, -28, 1, 0)
            label.Position = UDim2.fromOffset(24, 0)
            label.BackgroundTransparency = 1
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.TextColor3 = self.Palette.Text
            label.TextSize = 13
            label.FontFace = self.Palette.FontSemiBold or self.Palette.Font
            label.Parent = frame

            self.Watermark = frame
            self.WatermarkDot = dot
            self.WatermarkLabel = label
        end

        self.WatermarkLabel.Text = text or self.Name
        self.Watermark.Size = UDim2.fromOffset(
            Utility.GetTextSize(self.WatermarkLabel.Text, self.WatermarkLabel.TextSize, self.WatermarkLabel.FontFace).X + 36,
            28
        )
        return self.Watermark
    end

    function Library:SetWatermarkVisibility(state)
        if self.Watermark then
            self.Watermark.Visible = state
        end
    end

    local function inputToBind(input)
        if input.UserInputType == Enum.UserInputType.Keyboard then
            if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
                return {}
            end
            return {input.KeyCode.Name}
        end
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            return {'MB1'}
        end
        if input.UserInputType == Enum.UserInputType.MouseButton2 then
            return {'MB2'}
        end
        return nil
    end

    local function matchesBind(bind, input)
        if type(bind) ~= 'table' or #bind <= 0 then
            return false
        end

        local expected = bind[1]
        if expected == 'MB1' then
            return input.UserInputType == Enum.UserInputType.MouseButton1
        end
        if expected == 'MB2' then
            return input.UserInputType == Enum.UserInputType.MouseButton2
        end

        return input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode.Name == expected
    end

    function Library:ToggleMenu(forced)
        local nextState = forced
        if nextState == nil then
            nextState = not self.ClickGui.Visible
        end

        self.ClickGui.Visible = nextState
        self.Tooltip.Visible = false

        if nextState and self.Legit and self.Legit.Window then
            self.Legit.Window.Visible = false
        end
    end

    function Library:CaptureBind(input)
        local binding = self.Binding
        if not binding then
            return false
        end

        local bind = inputToBind(input)
        if not bind then
            return false
        end

        if type(binding.SetBind) == 'function' then
            binding:SetBind(bind, true)
        end
        binding.Bind = table.clone(bind)
        self.Binding = nil
        if self.Loaded then
            self:Save()
        end
        return true
    end

    function Library:BindInputs()
        self:GiveSignal(Services.InputService.InputBegan:Connect(function(input, processed)
            if processed then
                return
            end

            if self.Binding and self:CaptureBind(input) then
                return
            end

            if Services.InputService:GetFocusedTextBox() then
                return
            end

            if self.MenuKeybind and matchesBind({self.MenuKeybind.Value}, input) then
                self:ToggleMenu()
                return
            end

            for _, profile in self.Profiles do
                if matchesBind(profile.Bind, input) then
                    self:Load(false, profile.Name)
                    return
                end
            end

            for _, module in self.Modules do
                if matchesBind(module.Bind, input) then
                    module:Toggle()
                    return
                end
            end
        end))

        self:GiveSignal(Services.RunService.RenderStepped:Connect(function()
            if self.GUIColor and self.GUIColor.Rainbow then
                local hue = (tick() / 6) % 1
                self.GUIColor:Color(hue, self.GUIColor.Sat, self.GUIColor.Value, true)
                self:UpdateGUI(hue, self.GUIColor.Sat, self.GUIColor.Value, true)
            end
        end))
    end

    function Library:UpdateModuleSorting(categoryName)
        local modules = {}
        for _, module in self.Modules do
            if module.Category == categoryName and not module.Hidden then
                table.insert(modules, module)
            end
        end

        table.sort(modules, function(a, b)
            if a.Favorited ~= b.Favorited then
                return a.Favorited
            end
            if a.FavoriteOrder ~= b.FavoriteOrder then
                return a.FavoriteOrder < b.FavoriteOrder
            end
            return a.Name:lower() < b.Name:lower()
        end)

        for index, module in modules do
            if module.Object then
                module.Object.LayoutOrder = (index * 2) - 1
            end
            if module.Children then
                module.Children.LayoutOrder = index * 2
            end
        end
    end

    function Library:UpdateColorsUsingRegistry()
        self.Registry:UpdateAll(self.Palette)
    end

    function Library:RefreshTheme()
        self.FontColor = self.Palette.Text
        self.MainColor = self.Palette.Main
        self.BackgroundColor = self.Palette.BackgroundColor
        self.OutlineColor = self.Palette.OutlineColor
        self.AccentColor = self.Palette.AccentColor
        self.AccentColorDark = self:GetDarkerColor(self.Palette.AccentColor)

        if self.Tooltip then
            self.Tooltip.BackgroundColor3 = Color.Dark(self.Palette.Main, 0.02)
            self.Tooltip.TextColor3 = Color.Dark(self.Palette.Text, 0.16)
        end

        if self.Watermark then
            self.Watermark.BackgroundColor3 = Color.Dark(self.Palette.Main, 0.02)
            self.WatermarkLabel.TextColor3 = self.Palette.Text
            self.WatermarkDot.BackgroundColor3 = self.Palette.AccentColor
        end

        self:UpdateColorsUsingRegistry()
        if self.GUIColor then
            self:UpdateGUI(self.GUIColor.Hue, self.GUIColor.Sat, self.GUIColor.Value, true)
        end
    end

    function Library:UpdateGUI(hue, sat, val, defaultOnly)
        if self.GUIColor then
            if hue then self.GUIColor.Hue = hue end
            if sat then self.GUIColor.Sat = sat end
            if val then self.GUIColor.Value = val end
        end

        local currentHue = self.GUIColor and self.GUIColor.Hue or hue or 0.5833
        local currentSat = self.GUIColor and self.GUIColor.Sat or sat or 1
        local currentVal = self.GUIColor and self.GUIColor.Value or val or 1
        self.Palette.AccentColor = Color3.fromHSV(currentHue, currentSat, currentVal)
        self.AccentColor = self.Palette.AccentColor
        self.AccentColorDark = self:GetDarkerColor(self.Palette.AccentColor)

        local rainbowcheck = self.GUIColor
            and self.GUIColor.Rainbow
            and self.RainbowMode
            and self.RainbowMode.Value ~= 'Retro'

        if self.Categories.Main and self.Categories.Main.Buttons then
            for _, button in self.Categories.Main.Buttons do
                if button.Enabled and button.Object then
                    button.Object.TextColor3 = self.Palette.AccentColor
                    if button.Icon then
                        button.Icon.ImageColor3 = self.Palette.AccentColor
                    end
                end
            end
        end

        for _, category in self.Categories do
            if category.Options then
                for _, option in category.Options do
                    if option.Color then
                        option:Color(currentHue, currentSat, currentVal, rainbowcheck)
                    end
                end
            end
        end

        for _, module in self.Modules do
            if module.Object then
                local gradient = module.Object:FindFirstChildOfClass('UIGradient')
                if gradient then
                    gradient.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color.Lerp(self.Palette.AccentColor, self.Palette.Main, 0.2)),
                        ColorSequenceKeypoint.new(1, self.Palette.Main),
                    })
                end
            end
            if module.Options then
                for _, option in module.Options do
                    if option.Color then
                        option:Color(currentHue, currentSat, currentVal, rainbowcheck)
                    end
                end
            end
        end

        if self.Legit then
            for _, module in self.Legit.Modules do
                if module.Options then
                    for _, option in module.Options do
                        if option.Color then
                            option:Color(currentHue, currentSat, currentVal, rainbowcheck)
                        end
                    end
                end
            end
        end

        if self.WatermarkDot then
            self.WatermarkDot.BackgroundColor3 = self.Palette.AccentColor
        end

        if not defaultOnly then
            self:UpdateTextGUI()
        end
    end

    function Library:SaveOptions(object)
        local data = {}
        if not object or not object.Options then
            return data
        end

        for name, option in object.Options do
            if option.Save and not self:ShouldIgnoreOption(name) then
                option:Save(data)
            end
        end
        return data
    end

    function Library:LoadOptions(object, savedoptions)
        if not savedoptions then
            return
        end

        for name, data in savedoptions do
            local option = object.Options and object.Options[name]
            if option and option.Load then
                option:Load(data)
            end
        end
    end

    function Library:SerializeState(profileName)
        local state = {
            Name = self.Name,
            Version = self.Version,
            Profile = profileName or self.Profile,
            Profiles = self.Profiles,
            ModuleFavoriteCounter = self.ModuleFavoriteCounter,
            Main = {
                Options = self:SaveOptions(self.Categories.Main),
                Scale = self.Scale.Scale,
                TextGUIEnabled = self.TextGUIEnabled,
                BlurEnabled = self.BlurEnabled,
                Notifications = self.Notifications.Enabled,
                Sounds = self.Sound.Enabled,
                WatermarkVisible = self.Watermark and self.Watermark.Visible or false,
            },
            Categories = {},
            Modules = {},
            Legit = {},
        }

        for name, category in self.Categories do
            if name ~= 'Main' then
                state.Categories[name] = {
                    Enabled = category.Button and category.Button.Enabled or nil,
                    Expanded = category.Expanded,
                    Pinned = category.Pinned,
                    Position = category.Object and {
                        X = category.Object.Position.X.Offset,
                        Y = category.Object.Position.Y.Offset,
                    } or nil,
                    List = category.List,
                    ListEnabled = category.ListEnabled,
                    Options = self:SaveOptions(category),
                }
            end
        end

        for name, module in self.Modules do
            if not module.Hidden then
                state.Modules[name] = {
                    Enabled = module.Enabled,
                    Bind = module.Bind,
                    Favorited = module.Favorited,
                    FavoriteOrder = module.FavoriteOrder,
                    Options = self:SaveOptions(module),
                }
            end
        end

        if self.Legit then
            for name, module in self.Legit.Modules do
                state.Legit[name] = {
                    Enabled = module.Enabled,
                    Position = module.Children and {
                        X = module.Children.Position.X.Offset,
                        Y = module.Children.Position.Y.Offset,
                    } or nil,
                    Options = self:SaveOptions(module),
                }
            end
        end

        return state
    end

    function Library:Save(profileName)
        self:EnsureConfigFolders()

        local name = profileName or self.Profile or 'default'
        if not name or name:gsub('%s+', '') == '' then
            return false, 'invalid profile name'
        end

        local exists = false
        for _, profile in self.Profiles do
            if profile.Name == name then
                exists = true
                break
            end
        end
        if not exists then
            table.insert(self.Profiles, {Name = name, Bind = {}})
        end

        local state = self:SerializeState(name)
        local success, encoded = pcall(self.Services.HttpService.JSONEncode, self.Services.HttpService, state)
        if not success then
            return false, encoded
        end

        writefile(self.ConfigFolder .. '/settings/' .. name .. '.json', encoded)
        return true
    end

    function Library:Load(skipGui, profileName)
        self:EnsureConfigFolders()

        local name = profileName or self.Profile or 'default'
        local path = self.ConfigFolder .. '/settings/' .. name .. '.json'
        if not isfile(path) then
            if name == 'default' then
                return self:Save('default')
            end
            return false, 'invalid file'
        end

        local success, decoded = pcall(self.Services.HttpService.JSONDecode, self.Services.HttpService, readfile(path))
        if not success then
            return false, 'decode error'
        end

        self.Profile = decoded.Profile or name
        self.Profiles = decoded.Profiles or self.Profiles
        self.ModuleFavoriteCounter = decoded.ModuleFavoriteCounter or 0

        if not skipGui and decoded.Main and decoded.Main.Options then
            self:LoadOptions(self.Categories.Main, decoded.Main.Options)
            if decoded.Main.Scale then
                self.Scale.Scale = decoded.Main.Scale
            end
            self.TextGUIEnabled = decoded.Main.TextGUIEnabled ~= false
            self.BlurEnabled = decoded.Main.BlurEnabled ~= false
            self.Notifications.Enabled = decoded.Main.Notifications ~= false
            self.Sound.Enabled = decoded.Main.Sounds ~= false
            if self.Watermark then
                self.Watermark.Visible = decoded.Main.WatermarkVisible ~= false
            end
        end

        for categoryName, category in self.Categories do
            if categoryName ~= 'Main' then
                local saved = decoded.Categories and decoded.Categories[categoryName]
                if saved then
                    if saved.Options then
                        self:LoadOptions(category, saved.Options)
                    end
                    if saved.Position and category.Object then
                        category.Object.Position = UDim2.fromOffset(saved.Position.X, saved.Position.Y)
                    end
                    if category.List and saved.List then
                        category.List = saved.List
                        category.ListEnabled = saved.ListEnabled or {}
                        if category.ChangeValue then
                            category:ChangeValue()
                        end
                    end
                    if category.Pin and saved.Pinned ~= nil and saved.Pinned ~= category.Pinned then
                        category:Pin()
                    end
                    if category.Expand and saved.Expanded ~= nil and saved.Expanded ~= category.Expanded then
                        category:Expand()
                    end
                    if category.Button and saved.Enabled ~= nil and saved.Enabled ~= category.Button.Enabled then
                        category.Button:Toggle()
                    end
                end
            end
        end

        for moduleName, module in self.Modules do
            local saved = decoded.Modules and decoded.Modules[moduleName]
            if saved then
                if saved.Options then
                    self:LoadOptions(module, saved.Options)
                end
                if saved.Enabled ~= module.Enabled then
                    module:Toggle(true)
                end
                if saved.Bind then
                    module:SetBind(saved.Bind)
                end
                if saved.Favorited ~= nil then
                    module:SetFavorite(saved.Favorited, saved.FavoriteOrder or 0, true)
                end
            elseif module.Enabled then
                module:Toggle(true)
            end
        end

        if self.Legit then
            for moduleName, module in self.Legit.Modules do
                local saved = decoded.Legit and decoded.Legit[moduleName]
                if saved then
                    if saved.Options then
                        self:LoadOptions(module, saved.Options)
                    end
                    if saved.Enabled ~= module.Enabled then
                        module:Toggle()
                    end
                    if saved.Position and module.Children then
                        module.Children.Position = UDim2.fromOffset(saved.Position.X, saved.Position.Y)
                    end
                elseif module.Enabled then
                    module:Toggle()
                end
            end
        end

        self.Loaded = true
        if self.GUIColor then
            self:UpdateGUI(self.GUIColor.Hue, self.GUIColor.Sat, self.GUIColor.Value)
        end
        return true
    end

    function Library:Remove(objName)
        local sources = {
            self.Modules,
            self.Legit and self.Legit.Modules or nil,
            self.Categories,
        }

        for _, source in sources do
            if source and source[objName] then
                local object = source[objName]
                for _, field in {'Object', 'Children', 'Toggle', 'Button'} do
                    local childobj = type(object[field]) == 'table' and object[field].Object or object[field]
                    if typeof(childobj) == 'Instance' then
                        childobj:Destroy()
                    end
                end
                source[objName] = nil
                break
            end
        end
    end

    function Library:Uninject(skipSave)
        if not skipSave then
            pcall(function()
                self:Save()
            end)
        end

        self.Loaded = false
        self.Registry:Destroy()
        self.Sound:Destroy()
        if self.Gui then
            self.Gui:Destroy()
        end

        sharedEnv.PealzwareUI = nil
        env.PealzwareUI = nil
    end

    function Library:CreateHomeTab(settings)
        settings = settings or {}
        settings.Name = settings.Name or 'Home'
        settings.Icon = settings.Icon or Assets.Get('guivape')
        settings.Size = settings.Size or UDim2.fromOffset(16, 16)
        return self:CreateCategory(settings)
    end

    function Library:CreateToggleButton(settings)
        local button = Instance.new('TextButton')
        button.Size = settings.Size or UDim2.fromOffset(32, 32)
        button.Position = settings.Position or UDim2.new(1, -90, 0, 4)
        button.BackgroundColor3 = Color3.new()
        button.BackgroundTransparency = 0.5
        button.Text = ''
        button.Parent = self.Gui
        Utility.AddCorner(button, UDim.new(0, 6))

        local image = Instance.new('ImageLabel')
        image.Size = UDim2.fromOffset(26, 26)
        image.Position = UDim2.fromOffset(3, 3)
        image.BackgroundTransparency = 1
        image.Image = settings.Icon or Assets.Get('vape')
        image.Parent = button

        button.MouseButton1Click:Connect(function()
            if settings.Function then
                settings.Function()
            else
                self:ToggleMenu()
            end
        end)

        return button
    end

    function Library:CreateAlert(text, duration, kind)
        self:CreateNotification('Alert', text, duration or 3, kind or 'warning')
    end

    function Library:CreatePopout(title, text, buttons)
        local frame = Instance.new('TextButton')
        frame.Size = UDim2.fromOffset(320, 150)
        frame.Position = UDim2.new(0.5, -160, 0.5, -75)
        frame.BackgroundColor3 = Color.Dark(self.Palette.Main, 0.02)
        frame.AutoButtonColor = false
        frame.Text = ''
        frame.Parent = self.ScaledGui
        Utility.AddBlur(frame)
        Utility.AddCorner(frame, UDim.new(0, 8))
        Utility.MakeDraggable(frame)

        local header = Instance.new('TextLabel')
        header.Size = UDim2.new(1, -20, 0, 24)
        header.Position = UDim2.fromOffset(10, 8)
        header.BackgroundTransparency = 1
        header.Text = title
        header.TextColor3 = self.Palette.Text
        header.TextSize = 15
        header.FontFace = self.Palette.FontSemiBold or self.Palette.Font
        header.TextXAlignment = Enum.TextXAlignment.Left
        header.Parent = frame

        local body = Instance.new('TextLabel')
        body.Size = UDim2.new(1, -20, 1, -62)
        body.Position = UDim2.fromOffset(10, 34)
        body.BackgroundTransparency = 1
        body.TextWrapped = true
        body.TextYAlignment = Enum.TextYAlignment.Top
        body.TextXAlignment = Enum.TextXAlignment.Left
        body.Text = text
        body.TextColor3 = Color.Dark(self.Palette.Text, 0.15)
        body.TextSize = 13
        body.FontFace = self.Palette.Font
        body.Parent = frame

        local api = {Object = frame}
        function api:Destroy()
            frame:Destroy()
        end

        buttons = buttons or {{
            Text = 'Close',
            Func = function(popout)
                popout:Destroy()
            end,
        }}

        local x = 10
        for _, buttonData in buttons do
            local button = Instance.new('TextButton')
            button.Size = UDim2.fromOffset(90, 26)
            button.Position = UDim2.fromOffset(x, 114)
            button.BackgroundColor3 = Color.Light(self.Palette.Main, 0.08)
            button.Text = buttonData.Text
            button.TextColor3 = self.Palette.Text
            button.TextSize = 13
            button.FontFace = self.Palette.Font
            button.Parent = frame
            Utility.AddCorner(button, UDim.new(0, 6))

            button.MouseButton1Click:Connect(function()
                if buttonData.Func then
                    buttonData.Func(api)
                end
            end)

            x += 98
        end

        return api
    end

    function Library:CreateModal(options)
        options = options or {}
        return self:CreatePopout(
            options.Title or 'Modal',
            options.Content or options.Text or '',
            options.Buttons
        )
    end

    function Library:CreateLockOverlay(text)
        local overlay = Instance.new('TextButton')
        overlay.Size = UDim2.fromScale(1, 1)
        overlay.BackgroundColor3 = Color3.new()
        overlay.BackgroundTransparency = 0.35
        overlay.Text = ''
        overlay.AutoButtonColor = false
        overlay.Parent = self.ScaledGui

        local label = Instance.new('TextLabel')
        label.Size = UDim2.fromOffset(320, 32)
        label.Position = UDim2.new(0.5, -160, 0.5, -16)
        label.BackgroundTransparency = 1
        label.Text = text or 'Locked'
        label.TextColor3 = self.Palette.Text
        label.TextSize = 18
        label.FontFace = self.Palette.FontSemiBold or self.Palette.Font
        label.Parent = overlay

        return {
            Object = overlay,
            Show = function()
                overlay.Visible = true
            end,
            Hide = function()
                overlay.Visible = false
            end,
            Destroy = function()
                overlay:Destroy()
            end,
        }
    end

    function Library:CreateToolPanel(title)
        local panel = Instance.new('Frame')
        panel.Size = UDim2.fromOffset(260, 220)
        panel.Position = UDim2.new(1, -280, 0, 70)
        panel.BackgroundColor3 = Color.Dark(self.Palette.Main, 0.02)
        panel.Parent = self.ScaledGui
        Utility.AddBlur(panel)
        Utility.AddCorner(panel, UDim.new(0, 8))
        Utility.MakeDraggable(panel)

        local heading = Instance.new('TextLabel')
        heading.Size = UDim2.new(1, -20, 0, 24)
        heading.Position = UDim2.fromOffset(10, 8)
        heading.BackgroundTransparency = 1
        heading.Text = title or 'Tool Panel'
        heading.TextColor3 = self.Palette.Text
        heading.TextSize = 14
        heading.FontFace = self.Palette.FontSemiBold or self.Palette.Font
        heading.TextXAlignment = Enum.TextXAlignment.Left
        heading.Parent = panel

        local content = Instance.new('Frame')
        content.Size = UDim2.new(1, -20, 1, -44)
        content.Position = UDim2.fromOffset(10, 34)
        content.BackgroundTransparency = 1
        content.Parent = panel

        local layout = Instance.new('UIListLayout')
        layout.Padding = UDim.new(0, 6)
        layout.Parent = content

        local api = {
            Object = panel,
            Content = content,
        }

        function api:CreateLabel(labelText)
            local label = Instance.new('TextLabel')
            label.Size = UDim2.new(1, 0, 0, 18)
            label.BackgroundTransparency = 1
            label.Text = labelText
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.TextColor3 = Color.Dark(Library.Palette.Text, 0.15)
            label.TextSize = 13
            label.FontFace = Library.Palette.Font
            label.Parent = content
            return label
        end

        function api:CreateButton(buttonText, callback)
            local button = Instance.new('TextButton')
            button.Size = UDim2.new(1, 0, 0, 28)
            button.BackgroundColor3 = Color.Light(Library.Palette.Main, 0.08)
            button.Text = buttonText
            button.TextColor3 = Library.Palette.Text
            button.TextSize = 13
            button.FontFace = Library.Palette.Font
            button.Parent = content
            Utility.AddCorner(button, UDim.new(0, 6))
            button.MouseButton1Click:Connect(function()
                if callback then
                    callback(button)
                end
            end)
            return button
        end

        function api:CreateInput(placeholder, callback)
            local input = Instance.new('TextBox')
            input.Size = UDim2.new(1, 0, 0, 28)
            input.BackgroundColor3 = Color.Light(Library.Palette.Main, 0.08)
            input.PlaceholderText = placeholder or ''
            input.Text = ''
            input.TextColor3 = Library.Palette.Text
            input.TextSize = 13
            input.FontFace = Library.Palette.Font
            input.Parent = content
            Utility.AddCorner(input, UDim.new(0, 6))
            input.FocusLost:Connect(function(enter)
                if enter and callback then
                    callback(input.Text, input)
                end
            end)
            return input
        end

        function api:CreateImagePreview(image)
            local preview = Instance.new('ImageLabel')
            preview.Size = UDim2.new(1, 0, 0, 90)
            preview.BackgroundColor3 = Color.Light(Library.Palette.Main, 0.05)
            preview.BackgroundTransparency = 0.1
            preview.Image = image or ''
            preview.Parent = content
            Utility.AddCorner(preview, UDim.new(0, 6))
            return preview
        end

        return api
    end

    function Library:CreateToolInput(panel, ...)
        return panel:CreateInput(...)
    end

    function Library:CreateToolButton(panel, ...)
        return panel:CreateButton(...)
    end

    function Library:CreateToolLabel(panel, ...)
        return panel:CreateLabel(...)
    end

    function Library:CreateToolImagePreview(panel, ...)
        return panel:CreateImagePreview(...)
    end

    function Library:CreateImageInput(options)
        options = options or {}
        local panel = options.Panel or self:CreateToolPanel(options.Title or 'Image Input')
        local input = panel:CreateInput(options.Placeholder or 'Image asset / url', function(value)
            if options.Callback then
                options.Callback(value)
            end
        end)
        local preview = panel:CreateImagePreview(options.Image)
        return {
            Panel = panel,
            Input = input,
            Preview = preview,
        }
    end

    function Library:BuildDefaultSettings()
        local main = self:CreateGUI()
        self:CreateOverlayBar()

        local appearance = main:CreateSettingsPane({Name = 'Appearance'})
        local interface = main:CreateSettingsPane({Name = 'Interface'})
        local themes = main:CreateSettingsPane({Name = 'Themes'})
        local configs = main:CreateSettingsPane({Name = 'Configs'})

        self.GUIColor = appearance:CreateColorSlider({
            Name = 'GUIColor',
            Tooltip = 'Primary accent color used across modules and controls.',
            DefaultHue = 0.5833,
            DefaultSat = 1,
            DefaultValue = 1,
            Function = function(h, s, v)
                self:UpdateGUI(h, s, v)
            end,
        })

        appearance:CreateToggle({
            Name = 'RainbowAccent',
            Tooltip = 'Cycle the accent color automatically.',
            Default = false,
            Function = function(enabled)
                self.GUIColor.Rainbow = enabled
                self:UpdateGUI(self.GUIColor.Hue, self.GUIColor.Sat, self.GUIColor.Value)
            end,
        })

        self.RainbowMode = appearance:CreateDropdown({
            Name = 'RainbowMode',
            List = {'Normal', 'Retro'},
            Default = 'Normal',
            Tooltip = 'Normal uses the current accent palette. Retro shifts accents by control index.',
            Function = function()
                self:UpdateGUI(self.GUIColor.Hue, self.GUIColor.Sat, self.GUIColor.Value)
            end,
        })

        interface:CreateSlider({
            Name = 'UIScale',
            Min = 0.6,
            Max = 1.25,
            Increment = 0.01,
            Default = self.Scale.Scale,
            Tooltip = 'Scale the entire menu.',
            Function = function(value)
                self.Scale.Scale = value
            end,
        })

        interface:CreateToggle({
            Name = 'NotificationToggle',
            Default = true,
            Tooltip = 'Enable toast notifications.',
            Function = function(enabled)
                self.Notifications.Enabled = enabled
            end,
        })

        interface:CreateToggle({
            Name = 'SoundToggle',
            Default = true,
            Tooltip = 'Enable UI sounds.',
            Function = function(enabled)
                self.Sound.Enabled = enabled
            end,
        })

        interface:CreateToggle({
            Name = 'BlurToggle',
            Default = true,
            Tooltip = 'Enable blur sprites behind menu panels.',
            Function = function(enabled)
                self.BlurEnabled = enabled
                if self.ToolBlur then
                    self.ToolBlur.Visible = enabled
                end
            end,
        })

        interface:CreateToggle({
            Name = 'WatermarkToggle',
            Default = true,
            Tooltip = 'Show the watermark in the top-left corner.',
            Function = function(enabled)
                self:SetWatermarkVisibility(enabled)
            end,
        })

        interface:CreateToggle({
            Name = 'TextGuiToggle',
            Default = true,
            Tooltip = 'Show a list of enabled modules.',
            Function = function(enabled)
                self.TextGUIEnabled = enabled
                self:UpdateTextGUI()
            end,
        })

        self.MenuKeybind = interface:CreateKeyPicker({
            Name = 'MenuKeybind',
            Text = 'Menu Keybind',
            Default = 'RightShift',
            Mode = 'Toggle',
            Tooltip = 'Key used to open and close the menu.',
        })

        self.ThemeManager:BindToPane(themes)
        self.SaveManager:BindToPane(configs)
    end

    Library.ThemeManager = loadRemote('addons/ThemeManager.lua')(Library)
    Library.SaveManager = loadRemote('addons/SaveManager.lua')(Library)
    Library.SaveManager:SetFolder(Library.ConfigFolder)
    Library.ThemeManager:SetFolder(Library.ConfigFolder)

    Library:EnsureConfigFolders()
    Library:BuildRoot()
    Library.Notifications = Components.Notification(Library)
    Library.Notifications.Folder.Parent = Library.ScaledGui
    Library:BuildTextGUI()
    Library:SetWatermark(Library.Name .. ' [' .. Library.Version .. ']')
    Library:BuildDefaultSettings()
    Library:CreateLegit()
    Library:CreateSearch()
    Library:BindInputs()
    Library.Loaded = true
    Library:RefreshTheme()
    sharedEnv.PealzwareUI = Library

    return Library
end
