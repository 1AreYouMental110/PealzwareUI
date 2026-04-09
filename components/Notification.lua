--[[
    PealzwareUI / components / Notification.lua
    Toast notification with slide-in animation and progress bar.
    Ported from modern.lua's CreateNotification.
]]

return function(Library)
    local Palette  = Library.Palette
    local Tween    = Library.Tween
    local Utility  = Library.Utility
    local Assets   = Library.Assets

    local notificationFolder = Instance.new('Folder')
    notificationFolder.Name = 'Notifications'

    local api = {}
    api.Enabled = true
    api.Folder = notificationFolder

    function api:Create(title, text, duration, notifType)
        if not self.Enabled then return end
        duration = duration or 3

        task.delay(0, function()
            local count = #notificationFolder:GetChildren() + 1
            local cleanText = Utility.RemoveTags and Utility.RemoveTags(text) or text

            local notification = Instance.new('ImageLabel')
            notification.Name = 'Notification'
            notification.Size = UDim2.fromOffset(
                math.max(Utility.GetTextSize(cleanText, 14, Palette.Font).X + 80, 266),
                75
            )
            notification.Position = UDim2.new(1, 0, 1, -(29 + (78 * count)))
            notification.ZIndex = 5
            notification.BackgroundTransparency = 1
            notification.Image = Assets.Get('notification')
            notification.ScaleType = Enum.ScaleType.Slice
            notification.SliceCenter = Rect.new(7, 7, 9, 9)
            notification.Parent = notificationFolder
            Utility.AddBlur(notification, true)

            -- Icon with shadow
            local iconshadow = Instance.new('ImageLabel')
            iconshadow.Name = 'Icon'
            iconshadow.Size = UDim2.fromOffset(60, 60)
            iconshadow.Position = UDim2.fromOffset(-5, -8)
            iconshadow.ZIndex = 5
            iconshadow.BackgroundTransparency = 1
            iconshadow.Image = Assets.Get(notifType or 'info')
            iconshadow.ImageColor3 = Color3.new()
            iconshadow.ImageTransparency = 0.5
            iconshadow.Parent = notification

            local icon = iconshadow:Clone()
            icon.Position = UDim2.fromOffset(-1, -1)
            icon.ImageColor3 = Color3.new(1, 1, 1)
            icon.ImageTransparency = 0
            icon.Parent = iconshadow

            -- Title
            local titleLabel = Instance.new('TextLabel')
            titleLabel.Name = 'Title'
            titleLabel.Size = UDim2.new(1, -56, 0, 20)
            titleLabel.Position = UDim2.fromOffset(46, 16)
            titleLabel.ZIndex = 5
            titleLabel.BackgroundTransparency = 1
            titleLabel.Text = "<stroke color='#FFFFFF' joins='round' thickness='0.3' transparency='0.5'>"
                .. title .. '</stroke>'
            titleLabel.TextXAlignment = Enum.TextXAlignment.Left
            titleLabel.TextYAlignment = Enum.TextYAlignment.Top
            titleLabel.TextColor3 = Color3.fromRGB(209, 209, 209)
            titleLabel.TextSize = 14
            titleLabel.RichText = true
            titleLabel.FontFace = Palette.FontSemiBold or Palette.Font
            titleLabel.Parent = notification

            -- Text with shadow
            local textShadow = titleLabel:Clone()
            textShadow.Name = 'Text'
            textShadow.Position = UDim2.fromOffset(47, 44)
            textShadow.Text = cleanText
            textShadow.TextColor3 = Color3.new()
            textShadow.TextTransparency = 0.5
            textShadow.RichText = false
            textShadow.FontFace = Palette.Font
            textShadow.Parent = notification

            local textLabel = textShadow:Clone()
            textLabel.Position = UDim2.fromOffset(-1, -1)
            textLabel.Text = text
            textLabel.TextColor3 = Color3.fromRGB(170, 170, 170)
            textLabel.TextTransparency = 0
            textLabel.RichText = true
            textLabel.Parent = textShadow

            -- Progress bar
            local progress = Instance.new('Frame')
            progress.Name = 'Progress'
            progress.Size = UDim2.new(1, -13, 0, 2)
            progress.Position = UDim2.new(0, 3, 1, -4)
            progress.ZIndex = 5
            progress.BackgroundColor3 = notifType == 'alert' and Color3.fromRGB(250, 50, 56)
                or notifType == 'warning' and Color3.fromRGB(236, 129, 43)
                or Color3.fromRGB(220, 220, 220)
            progress.BorderSizePixel = 0
            progress.Parent = notification

            -- Slide in
            Tween:Play(notification, TweenInfo.new(0.4, Enum.EasingStyle.Exponential), {
                AnchorPoint = Vector2.new(1, 0)
            })
            Tween:Play(progress, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
                Size = UDim2.fromOffset(0, 2)
            })

            -- Auto-dismiss
            task.delay(duration, function()
                Tween:Play(notification, TweenInfo.new(0.4, Enum.EasingStyle.Exponential), {
                    AnchorPoint = Vector2.new(0, 0)
                })
                task.wait(0.2)
                notification:ClearAllChildren()
                notification:Destroy()
            end)

            Library.Sound:Notify()
        end)
    end

    return api
end
