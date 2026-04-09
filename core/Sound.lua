--[[
    PealzwareUI / core / Sound.lua
    Shared sound pool for UI feedback. Reuses sound instances
    to avoid creating new ones on every interaction.
    Ported from LinoraLib's sound system.
]]

local Sound = {}
Sound._pool = {}
Sound._parent = nil
Sound.Enabled = true

function Sound.SetParent(parent)
    Sound._parent = parent
end

--- Play a sound by asset ID. Reuses pooled instances.
function Sound:Play(soundId, volume)
    if not Sound.Enabled or not Sound._parent then return end

    volume = volume or 0.2
    local key = soundId .. '_' .. tostring(volume)
    local snd = self._pool[key]

    if not snd then
        snd = Instance.new('Sound')
        snd.SoundId = soundId
        snd.Volume = volume
        snd.RollOffMaxDistance = 0
        snd.Parent = Sound._parent
        self._pool[key] = snd
    end

    pcall(function() snd:Play() end)
end

function Sound:Click()
    self:Play('rbxassetid://6895079853', 0.18)
end

function Sound:Hover()
    self:Play('rbxassetid://6026984224', 0.1)
end

function Sound:Toggle()
    self:Play('rbxassetid://6895079853', 0.12)
end

function Sound:Notify()
    self:Play('rbxassetid://6026984224', 0.15)
end

--- Destroy all pooled sounds.
function Sound:Destroy()
    for key, snd in self._pool do
        snd:Destroy()
        self._pool[key] = nil
    end
end

return Sound
