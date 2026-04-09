--[[
    PealzwareUI / core / Tween.lua
    Managed tween engine with automatic cancellation of conflicting tweens.
    Prevents tween pile-up that causes visual glitches and performance issues.
]]

local TweenService = game:GetService('TweenService')

local Tween = {}
Tween._active = {}
Tween._secondary = {}

--- Play a tween on an object, cancelling any previous tween on the same object.
--- @param obj Instance - the object to tween
--- @param tweenInfo TweenInfo - the tween parameters
--- @param goal table - property goals
--- @param pool string? - optional pool name for separate tween tracking
function Tween:Play(obj, tweenInfo, goal, pool)
    local tab = pool and self._secondary or self._active
    if tab[obj] then
        tab[obj]:Cancel()
    end

    if obj.Parent and obj.Visible ~= false then
        local tw = TweenService:Create(obj, tweenInfo, goal)
        tab[obj] = tw
        tw.Completed:Once(function()
            if tab[obj] == tw then
                tab[obj] = nil
            end
        end)
        tw:Play()
        return tw
    else
        for prop, val in goal do
            obj[prop] = val
        end
        return nil
    end
end

--- Cancel any active tween on an object.
function Tween:Cancel(obj)
    if self._active[obj] then
        self._active[obj]:Cancel()
        self._active[obj] = nil
    end
    if self._secondary[obj] then
        self._secondary[obj]:Cancel()
        self._secondary[obj] = nil
    end
end

--- Cancel all active tweens.
function Tween:CancelAll()
    for obj, tw in self._active do
        tw:Cancel()
    end
    table.clear(self._active)
    for obj, tw in self._secondary do
        tw:Cancel()
    end
    table.clear(self._secondary)
end

--- Direct shortcut: create and play a tween without cancellation tracking.
function Tween:Quick(obj, tweenInfo, goal)
    local tw = TweenService:Create(obj, tweenInfo, goal)
    tw:Play()
    return tw
end

return Tween
