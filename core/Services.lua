--[[
    PealzwareUI / core / Services.lua
    Shared Roblox service references with cloneref safety.
]]

local cloneRef = cloneref or function(obj) return obj end

local Services = {
    TweenService   = cloneRef(game:GetService('TweenService')),
    InputService   = cloneRef(game:GetService('UserInputService')),
    TextService    = cloneRef(game:GetService('TextService')),
    GuiService     = cloneRef(game:GetService('GuiService')),
    RunService     = cloneRef(game:GetService('RunService')),
    HttpService    = cloneRef(game:GetService('HttpService')),
    CoreGui        = cloneRef(game:GetService('CoreGui')),
    Players        = cloneRef(game:GetService('Players')),
    Teams          = cloneRef(game:GetService('Teams')),
}

Services.LocalPlayer   = Services.Players.LocalPlayer
Services.Mouse         = Services.LocalPlayer:GetMouse()
Services.RenderStepped = Services.RunService.RenderStepped
Services.Heartbeat     = Services.RunService.Heartbeat

return Services
