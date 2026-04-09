--[[
    PealzwareUI / core / Registry.lua
    Instance-to-color registry for live theme switching.
    Ported from LinoraLib's registry system — when theme colors change,
    all registered instances update automatically.
]]

local Registry = {}
Registry._entries = {}
Registry._map = {}
Registry._hudEntries = {}
Registry._signals = {}

--- Register an instance with color property bindings.
--- @param inst Instance
--- @param properties table - {PropertyName = 'PaletteFieldName' or function}
--- @param isHud boolean? - mark as HUD element (persists when menu is hidden)
function Registry:Add(inst, properties, isHud)
    local data = {
        Instance = inst,
        Properties = properties,
    }
    table.insert(self._entries, data)
    self._map[inst] = data
    if isHud then
        table.insert(self._hudEntries, data)
    end
end

--- Remove an instance from the registry.
function Registry:Remove(inst)
    local data = self._map[inst]
    if not data then return end

    local idx = table.find(self._entries, data)
    if idx then
        local last = #self._entries
        if idx ~= last then
            self._entries[idx] = self._entries[last]
        end
        self._entries[last] = nil
    end

    local hudIdx = table.find(self._hudEntries, data)
    if hudIdx then
        local last = #self._hudEntries
        if hudIdx ~= last then
            self._hudEntries[hudIdx] = self._hudEntries[last]
        end
        self._hudEntries[last] = nil
    end

    self._map[inst] = nil
end

--- Refresh all registered instances from current palette values.
--- @param palette table - the Palette module with current colors
function Registry:UpdateAll(palette)
    for i = 1, #self._entries do
        local entry = self._entries[i]
        if entry then
            local inst = entry.Instance
            if inst and inst.Parent then
                for prop, colorIdx in entry.Properties do
                    local t = type(colorIdx)
                    if t == 'string' then
                        local val = palette[colorIdx]
                        if val then inst[prop] = val end
                    elseif t == 'function' then
                        local ok, val = pcall(colorIdx)
                        if ok then inst[prop] = val end
                    end
                end
            end
        end
    end
end

--- Track a signal for cleanup on unload.
function Registry:GiveSignal(signal)
    table.insert(self._signals, signal)
end

--- Disconnect all tracked signals and clear the registry.
function Registry:Destroy()
    for i = #self._signals, 1, -1 do
        local conn = table.remove(self._signals, i)
        pcall(function() conn:Disconnect() end)
    end
    table.clear(self._entries)
    table.clear(self._map)
    table.clear(self._hudEntries)
end

return Registry
