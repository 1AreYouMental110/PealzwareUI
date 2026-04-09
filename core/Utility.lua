--[[
    PealzwareUI / core / Utility.lua
    Shared UI helper functions: blur, corners, tooltips, dragging,
    hover groups, maid/cleanup, text measurement, input detection.
]]

local Shared = rawget(_G, 'shared') or {}
local Services = Shared._PealzwareUI_Services
local Assets   = Shared._PealzwareUI_Assets
local Palette  = Shared._PealzwareUI_Palette
local Color    = Shared._PealzwareUI_Color
local Tween    = Shared._PealzwareUI_Tween

local Utility = {}

-- ── Text measurement ──────────────────────────
local _fontSizeParams = Instance.new('GetTextBoundsParams')
_fontSizeParams.Width = math.huge

function Utility.GetTextSize(text, size, font)
    _fontSizeParams.Text = text
    _fontSizeParams.Size = size
    if typeof(font) == 'Font' then
        _fontSizeParams.Font = font
    else
        _fontSizeParams.Font = Palette.Font
    end
    return Services.TextService:GetTextBoundsAsync(_fontSizeParams)
end

function Utility.GetTextBounds(text, font, size, resolution)
    local bounds = Services.TextService:GetTextSize(text, size, font, resolution or Vector2.new(1920, 1080))
    return bounds.X, bounds.Y
end

-- ── UI element helpers ────────────────────────
function Utility.AddCorner(parent, radius)
    local corner = Instance.new('UICorner')
    corner.CornerRadius = radius or UDim.new(0, 5)
    corner.Parent = parent
    return corner
end

function Utility.AddBlur(parent, isNotif)
    local blur = Instance.new('ImageLabel')
    blur.Name = 'Blur'
    blur.Size = UDim2.new(1, 89, 1, 52)
    blur.Position = UDim2.fromOffset(-48, -31)
    blur.BackgroundTransparency = 1
    blur.Image = Assets.Get(isNotif and 'blurnotif' or 'blur')
    blur.ScaleType = Enum.ScaleType.Slice
    blur.SliceCenter = Rect.new(52, 31, 261, 502)
    blur.Parent = parent
    return blur
end

function Utility.AddCloseButton(parent, offset)
    local close = Instance.new('ImageButton')
    close.Name = 'Close'
    close.Size = UDim2.fromOffset(24, 24)
    close.Position = UDim2.new(1, -35, 0, offset or 9)
    close.BackgroundColor3 = Color3.new(1, 1, 1)
    close.BackgroundTransparency = 1
    close.AutoButtonColor = false
    close.Image = Assets.Get('close')
    close.ImageColor3 = Color.Light(Palette.Text, 0.2)
    close.ImageTransparency = 0.5
    close.Parent = parent
    Utility.AddCorner(close, UDim.new(1, 0))

    close.MouseEnter:Connect(function()
        close.ImageTransparency = 0.3
        Tween:Play(close, Palette.Tween, {
            BackgroundTransparency = 0.6
        })
    end)
    close.MouseLeave:Connect(function()
        close.ImageTransparency = 0.5
        Tween:Play(close, Palette.Tween, {
            BackgroundTransparency = 1
        })
    end)
    return close
end

-- ── Maid / cleanup system ─────────────────────
function Utility.AddMaid(object)
    object.Connections = {}
    function object:Clean(callback)
        if typeof(callback) == 'Instance' then
            table.insert(self.Connections, {
                Disconnect = function()
                    callback:ClearAllChildren()
                    callback:Destroy()
                end
            })
        elseif type(callback) == 'function' then
            table.insert(self.Connections, {Disconnect = callback})
        else
            table.insert(self.Connections, callback)
        end
    end
end

-- ── Tooltip system ────────────────────────────
local _tooltip
local _toolblur
local _scale

function Utility.SetTooltipRefs(tooltipLabel, blurFrame, scaleObj)
    _tooltip = tooltipLabel
    _toolblur = blurFrame
    _scale = scaleObj
end

function Utility.ResolveTooltipText(name, tooltipText, controlType)
    if tooltipText and tostring(tooltipText):gsub('%s', '') ~= '' then
        return tooltipText
    end
    local safeName = tostring(name or controlType or 'Setting')
    local tips = {
        Button = 'Run ' .. safeName .. '.',
        ColorSlider = 'Adjust ' .. safeName .. '.',
        Dropdown = 'Select ' .. safeName .. '.',
        Module = 'Toggle ' .. safeName .. ' and open its settings.',
        Slider = 'Adjust ' .. safeName .. '.',
        Targets = 'Choose targets for ' .. safeName .. '.',
        TargetsButton = 'Configure ' .. safeName .. '.',
        TextBox = 'Edit ' .. safeName .. '.',
        TextList = 'Manage ' .. safeName .. '.',
        Toggle = 'Toggle ' .. safeName .. '.',
        TwoSlider = 'Adjust ' .. safeName .. ' range.',
    }
    return tips[controlType] or safeName
end

function Utility.AddTooltip(gui, text)
    if not text or tostring(text):gsub('%s', '') == '' then return end
    if not _tooltip then return end

    local function moved(x, y)
        local scaleVal = _scale and _scale.Scale or 1
        local right = x + 16 + _tooltip.Size.X.Offset > (scaleVal * 1920)
        _tooltip.Position = UDim2.fromOffset(
            (right and x - (_tooltip.Size.X.Offset * scaleVal) - 16 or x + 16) / scaleVal,
            ((y + 11) - (_tooltip.Size.Y.Offset / 2)) / scaleVal
        )
        _tooltip.Visible = _toolblur and _toolblur.Visible or true
    end

    gui.MouseEnter:Connect(function(x, y)
        local size = Utility.GetTextSize(text, _tooltip.TextSize, Palette.Font)
        _tooltip.Size = UDim2.fromOffset(size.X + 10, size.Y + 10)
        _tooltip.Text = text
        moved(x, y)
    end)
    gui.MouseMoved:Connect(moved)
    gui.MouseLeave:Connect(function()
        _tooltip.Visible = false
    end)
end

-- ── Dragging ──────────────────────────────────
function Utility.MakeDraggable(gui, cutoff)
    gui.Active = true
    gui.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end

        local startX, startY = input.Position.X, input.Position.Y
        local objPos = Vector2.new(startX - gui.AbsolutePosition.X, startY - gui.AbsolutePosition.Y)

        if objPos.Y > (cutoff or 40) then return end

        local dragging = true
        local lastPos = Vector2.new(startX, startY)

        local moveConn = Services.InputService.InputChanged:Connect(function(changed)
            if changed.UserInputType == Enum.UserInputType.MouseMovement
                or changed.UserInputType == Enum.UserInputType.Touch then
                lastPos = Vector2.new(changed.Position.X, changed.Position.Y)
            end
        end)

        local endConn = Services.InputService.InputEnded:Connect(function(endInput)
            if endInput == input then dragging = false end
        end)

        while dragging do
            gui.Position = UDim2.fromOffset(
                lastPos.X - objPos.X,
                lastPos.Y - objPos.Y
            )
            Services.RenderStepped:Wait()
        end

        moveConn:Disconnect()
        endConn:Disconnect()
    end)
end

-- ── Mouse detection ───────────────────────────
function Utility.MouseWithin(objects)
    local mouse = Services.InputService:GetMouseLocation()
    for _, object in objects do
        if object and object.Parent and object.Visible then
            local pos = object.AbsolutePosition
            local size = object.AbsoluteSize
            if mouse.X >= pos.X and mouse.X <= (pos.X + size.X)
                and mouse.Y >= pos.Y and mouse.Y <= (pos.Y + size.Y) then
                return true
            end
        end
    end
    return false
end

function Utility.IsMouseOverFrame(frame)
    local mouse = Services.InputService:GetMouseLocation()
    local pos, size = frame.AbsolutePosition, frame.AbsoluteSize
    return mouse.X >= pos.X and mouse.X <= pos.X + size.X
        and mouse.Y >= pos.Y and mouse.Y <= pos.Y + size.Y
end

-- ── Hover group binding ───────────────────────
--- Binds hover enter/leave to a group of overlapping objects.
--- Returns a function that checks current hover state.
function Utility.BindHoverGroup(objects, onEnter, onLeave)
    local hovering = false
    local function setHover(state)
        if hovering == state then return end
        hovering = state
        if state then onEnter() else onLeave() end
    end
    local function scheduleLeave()
        task.defer(function()
            if not Utility.MouseWithin(objects) then
                setHover(false)
            end
        end)
    end
    for _, object in objects do
        object.MouseEnter:Connect(function() setHover(true) end)
        object.MouseLeave:Connect(scheduleLeave)
    end
    return function() return hovering end
end

-- ── Device detection ──────────────────────────
function Utility.IsMobile()
    local ok, lastInput = pcall(function()
        return Services.InputService:GetLastInputType()
    end)
    if ok and lastInput == Enum.UserInputType.Touch then return true end
    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
    return (vp and vp.X < 600) or false
end

function Utility.GetMousePosition()
    local ok, lastType = pcall(function()
        return Services.InputService:GetLastInputType()
    end)
    if ok and lastType == Enum.UserInputType.Touch then
        return Services.InputService:GetMouseLocation().X, Services.InputService:GetMouseLocation().Y
    end
    return Services.Mouse.X, Services.Mouse.Y
end

-- ── Misc ──────────────────────────────────────
function Utility.RandomString(length)
    length = length or 16
    local chars = {}
    for i = 1, length do
        chars[i] = string.char(math.random(65, 90) + (math.random(0, 1) * 32))
    end
    return table.concat(chars)
end

function Utility.RemoveTags(str)
    str = str:gsub('<br%s*/>', '\n')
    return str:gsub('<[^<>]->', '')
end

function Utility.LoadJson(path)
    local ok, result = pcall(function()
        return Services.HttpService:JSONDecode(readfile(path))
    end)
    return ok and result or nil
end

function Utility.SaveJson(path, data)
    pcall(function()
        writefile(path, Services.HttpService:JSONEncode(data))
    end)
end

function Utility.GetTableSize(tbl)
    local count = 0
    for _ in tbl do
        count += 1
    end
    return count
end

--- Library:Create compatible helper (LinoraLib pattern).
function Utility.Create(class, properties)
    local inst = class
    if type(class) == 'string' then
        inst = Instance.new(class)
    end
    for prop, val in properties do
        inst[prop] = val
    end
    return inst
end

return Utility
