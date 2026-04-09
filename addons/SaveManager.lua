--[[
    PealzwareUI / addons / SaveManager.lua
    Lightweight config manager adapted to the PealzwareUI save/load model.
]]

return function(Library)
    local SaveManager = {
        Folder = 'PealzwareUISettings',
        Ignore = {
            SaveManager_ConfigList = true,
            SaveManager_ConfigName = true,
            ThemeManager_BuiltinThemeList = true,
            ThemeManager_CustomThemeList = true,
            ThemeManager_CustomThemeName = true,
        },
        Library = Library,
    }

    function SaveManager:SetIgnoreIndexes(list)
        for _, key in list do
            self.Ignore[key] = true
        end
    end

    function SaveManager:SetFolder(folder)
        self.Folder = folder
        self.Library.ConfigFolder = folder
        self:BuildFolderTree()
    end

    function SaveManager:BuildFolderTree()
        local paths = {
            self.Folder,
            self.Folder .. '/themes',
            self.Folder .. '/settings',
        }

        for _, path in paths do
            if not isfolder(path) then
                makefolder(path)
            end
        end
    end

    function SaveManager:RefreshConfigList()
        local list = listfiles(self.Folder .. '/settings')
        local out = {}

        for _, file in list do
            if file:sub(-5) == '.json' then
                local pos = file:find('.json', 1, true)
                local start = pos
                local char = file:sub(pos, pos)
                while char ~= '/' and char ~= '\\' and char ~= '' do
                    pos -= 1
                    char = file:sub(pos, pos)
                end
                if char == '/' or char == '\\' then
                    table.insert(out, file:sub(pos + 1, start - 1))
                end
            end
        end

        table.sort(out)
        return out
    end

    function SaveManager:Delete(name)
        if not name or name == '' then
            return false, 'no config file is selected'
        end

        local path = self.Folder .. '/settings/' .. name .. '.json'
        if not isfile(path) then
            return false, 'invalid file'
        end

        delfile(path)
        local autoloadPath = self.Folder .. '/settings/autoload.txt'
        if isfile(autoloadPath) and readfile(autoloadPath) == name then
            delfile(autoloadPath)
        end
        return true
    end

    function SaveManager:SetLibrary(library)
        self.Library = library
    end

    function SaveManager:Save(name)
        if not name or name:gsub('%s+', '') == '' then
            return false, 'no config file is selected'
        end
        return self.Library:Save(name)
    end

    function SaveManager:Load(name)
        if not name or name:gsub('%s+', '') == '' then
            return false, 'no config file is selected'
        end
        return self.Library:Load(false, name)
    end

    function SaveManager:SetAutoload(name)
        if not name or name:gsub('%s+', '') == '' then
            return false, 'no config file is selected'
        end

        writefile(self.Folder .. '/settings/autoload.txt', name)
        return true
    end

    function SaveManager:GetAutoload()
        local path = self.Folder .. '/settings/autoload.txt'
        if isfile(path) then
            return readfile(path)
        end
        return nil
    end

    function SaveManager:LoadAutoloadConfig()
        local name = self:GetAutoload()
        if not name or name == '' then
            return false, 'autoload is not configured'
        end

        local success, err = self:Load(name)
        if not success then
            return false, err
        end

        return true
    end

    function SaveManager:BindToPane(pane)
        local nameBox = pane:CreateTextBox({
            Name = 'SaveManager_ConfigName',
            Placeholder = 'Config name',
            Tooltip = 'Name used when saving a new config.',
        })
        local configList = pane:CreateDropdown({
            Name = 'SaveManager_ConfigList',
            List = self:RefreshConfigList(),
            Tooltip = 'Saved configs in this folder.',
        })

        pane:CreateButton({
            Name = 'Save Config',
            Function = function()
                local success, err = self:Save(nameBox.Value)
                if success then
                    self.Library:Notify('Config', 'Saved ' .. nameBox.Value, 2)
                    configList:SetValues(self:RefreshConfigList())
                else
                    self.Library:Notify('Config', 'Save failed: ' .. tostring(err), 3, 'alert')
                end
            end,
        })

        pane:CreateButton({
            Name = 'Load Config',
            Function = function()
                local success, err = self:Load(configList.Value)
                if success then
                    self.Library:Notify('Config', 'Loaded ' .. configList.Value, 2)
                else
                    self.Library:Notify('Config', 'Load failed: ' .. tostring(err), 3, 'alert')
                end
            end,
        })

        pane:CreateButton({
            Name = 'Delete Config',
            Function = function()
                local success, err = self:Delete(configList.Value)
                if success then
                    self.Library:Notify('Config', 'Deleted ' .. configList.Value, 2)
                    configList:SetValues(self:RefreshConfigList())
                    configList:SetValue('')
                else
                    self.Library:Notify('Config', 'Delete failed: ' .. tostring(err), 3, 'alert')
                end
            end,
        })

        pane:CreateButton({
            Name = 'Refresh Configs',
            Function = function()
                configList:SetValues(self:RefreshConfigList())
                self.Library:Notify('Config', 'Refreshed config list.', 2)
            end,
        })

        pane:CreateButton({
            Name = 'Set Autoload',
            Function = function()
                local success, err = self:SetAutoload(configList.Value)
                if success then
                    self.Library:Notify('Config', 'Autoload set to ' .. configList.Value, 2)
                else
                    self.Library:Notify('Config', 'Autoload failed: ' .. tostring(err), 3, 'alert')
                end
            end,
        })
    end

    SaveManager:BuildFolderTree()

    return SaveManager
end
