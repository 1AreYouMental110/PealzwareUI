--[[
    PealzwareUI / addons / ThemeManager.lua
    Built-in and custom theme support for the extracted library.
]]

local HttpService = game:GetService('HttpService')

return function(Library)
    local ThemeManager = {
        Folder = 'PealzwareUISettings',
        Library = Library,
        BuiltInThemes = {
            ['Default'] = {
                Main = '000000',
                Text = 'ffffff',
                AccentColor = '0055ff',
                BackgroundColor = '141414',
                OutlineColor = '323232',
            },
            ['Mint'] = {
                Main = '242424',
                Text = 'ffffff',
                AccentColor = '3db488',
                BackgroundColor = '1c1c1c',
                OutlineColor = '373737',
            },
            ['Tokyo Night'] = {
                Main = '191925',
                Text = 'ffffff',
                AccentColor = '6759b3',
                BackgroundColor = '16161f',
                OutlineColor = '323232',
            },
            ['Quartz'] = {
                Main = '232330',
                Text = 'ffffff',
                AccentColor = '426e87',
                BackgroundColor = '1d1b26',
                OutlineColor = '27232f',
            },
        },
    }

    function ThemeManager:SetLibrary(library)
        self.Library = library
    end

    function ThemeManager:SetFolder(folder)
        self.Folder = folder
        self:BuildFolderTree()
    end

    function ThemeManager:BuildFolderTree()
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

    function ThemeManager:GetThemePath(name)
        return self.Folder .. '/themes/' .. name .. '.json'
    end

    function ThemeManager:GetCustomTheme(name)
        local path = self:GetThemePath(name)
        if not isfile(path) then
            return nil
        end

        local success, decoded = pcall(HttpService.JSONDecode, HttpService, readfile(path))
        if not success then
            return nil
        end

        return decoded
    end

    function ThemeManager:ReloadCustomThemes()
        local list = listfiles(self.Folder .. '/themes')
        local out = {}

        for _, file in list do
            if file:sub(-5) == '.json' then
                local pos = file:find('.json', 1, true)
                local char = file:sub(pos, pos)

                while char ~= '/' and char ~= '\\' and char ~= '' do
                    pos -= 1
                    char = file:sub(pos, pos)
                end

                if char == '/' or char == '\\' then
                    table.insert(out, file:sub(pos + 1, -6))
                end
            end
        end

        table.sort(out)
        return out
    end

    function ThemeManager:CaptureTheme()
        local palette = self.Library.Palette
        local accent = self.Library.GUIColor
            and Color3.fromHSV(self.Library.GUIColor.Hue, self.Library.GUIColor.Sat, self.Library.GUIColor.Value)
            or palette.AccentColor

        return {
            Main = palette.Main:ToHex(),
            Text = palette.Text:ToHex(),
            AccentColor = accent:ToHex(),
            BackgroundColor = palette.BackgroundColor:ToHex(),
            OutlineColor = palette.OutlineColor:ToHex(),
        }
    end

    function ThemeManager:ApplyTheme(name)
        local data = self:GetCustomTheme(name) or self.BuiltInThemes[name]
        if not data then
            return false, 'theme not found'
        end

        local palette = self.Library.Palette
        if data.Main then
            palette.Main = Color3.fromHex(data.Main)
        end
        if data.Text then
            palette.Text = Color3.fromHex(data.Text)
        end
        if data.BackgroundColor then
            palette.BackgroundColor = Color3.fromHex(data.BackgroundColor)
        end
        if data.OutlineColor then
            palette.OutlineColor = Color3.fromHex(data.OutlineColor)
        end
        if data.AccentColor then
            local accent = Color3.fromHex(data.AccentColor)
            local h, s, v = Color3.toHSV(accent)
            if self.Library.GUIColor then
                self.Library.GUIColor:SetValue(h, s, v)
            else
                palette.AccentColor = accent
            end
        end

        self.Library:RefreshTheme()
        return true
    end

    function ThemeManager:SaveCustomTheme(name)
        if not name or name:gsub('%s+', '') == '' then
            return false, 'invalid file name for theme'
        end

        writefile(self:GetThemePath(name), HttpService:JSONEncode(self:CaptureTheme()))
        return true
    end

    function ThemeManager:SaveDefault(name)
        if not name or name:gsub('%s+', '') == '' then
            return false, 'no theme provided'
        end

        writefile(self.Folder .. '/themes/default.txt', name)
        return true
    end

    function ThemeManager:LoadDefault()
        local path = self.Folder .. '/themes/default.txt'
        if not isfile(path) then
            return false
        end

        local theme = readfile(path)
        if theme and theme ~= '' then
            return self:ApplyTheme(theme)
        end
        return false
    end

    function ThemeManager:BindToPane(pane)
        local builtinList = {}
        for name in self.BuiltInThemes do
            table.insert(builtinList, name)
        end
        table.sort(builtinList)

        local builtins = pane:CreateDropdown({
            Name = 'ThemeManager_BuiltinThemeList',
            List = builtinList,
            Tooltip = 'Built-in themes bundled with PealzwareUI.',
        })
        local customName = pane:CreateTextBox({
            Name = 'ThemeManager_CustomThemeName',
            Placeholder = 'Custom theme name',
            Tooltip = 'Name used when saving a custom theme.',
        })
        local customs = pane:CreateDropdown({
            Name = 'ThemeManager_CustomThemeList',
            List = self:ReloadCustomThemes(),
            Tooltip = 'Custom themes saved on disk.',
        })

        pane:CreateButton({
            Name = 'Apply Builtin Theme',
            Function = function()
                local success, err = self:ApplyTheme(builtins.Value)
                if success then
                    self.Library:Notify('Themes', 'Applied ' .. builtins.Value, 2)
                else
                    self.Library:Notify('Themes', 'Apply failed: ' .. tostring(err), 3, 'alert')
                end
            end,
        })

        pane:CreateButton({
            Name = 'Save Custom Theme',
            Function = function()
                local success, err = self:SaveCustomTheme(customName.Value)
                if success then
                    self.Library:Notify('Themes', 'Saved ' .. customName.Value, 2)
                    customs:SetValues(self:ReloadCustomThemes())
                else
                    self.Library:Notify('Themes', 'Save failed: ' .. tostring(err), 3, 'alert')
                end
            end,
        })

        pane:CreateButton({
            Name = 'Apply Custom Theme',
            Function = function()
                local success, err = self:ApplyTheme(customs.Value)
                if success then
                    self.Library:Notify('Themes', 'Applied ' .. customs.Value, 2)
                else
                    self.Library:Notify('Themes', 'Apply failed: ' .. tostring(err), 3, 'alert')
                end
            end,
        })

        pane:CreateButton({
            Name = 'Refresh Theme List',
            Function = function()
                customs:SetValues(self:ReloadCustomThemes())
            end,
        })

        pane:CreateButton({
            Name = 'Set Theme Default',
            Function = function()
                local themeName = customs.Value ~= '' and customs.Value or builtins.Value
                local success, err = self:SaveDefault(themeName)
                if success then
                    self.Library:Notify('Themes', 'Default theme set to ' .. themeName, 2)
                else
                    self.Library:Notify('Themes', 'Default failed: ' .. tostring(err), 3, 'alert')
                end
            end,
        })
    end

    ThemeManager:BuildFolderTree()

    return ThemeManager
end
