local files = {
    'C:/tmp/PealzwareUI/Library.lua',
    'C:/tmp/PealzwareUI/Example.lua',
    'C:/tmp/PealzwareUI/addons/SaveManager.lua',
    'C:/tmp/PealzwareUI/addons/ThemeManager.lua',
    'C:/tmp/PealzwareUI/components/Category.lua',
    'C:/tmp/PealzwareUI/components/CategoryList.lua',
    'C:/tmp/PealzwareUI/components/Legit.lua',
    'C:/tmp/PealzwareUI/components/Module.lua',
    'C:/tmp/PealzwareUI/components/Notification.lua',
    'C:/tmp/PealzwareUI/components/Overlay.lua',
    'C:/tmp/PealzwareUI/components/Search.lua',
    'C:/tmp/PealzwareUI/components/Window.lua',
    'C:/tmp/PealzwareUI/controls/Button.lua',
    'C:/tmp/PealzwareUI/controls/ColorSlider.lua',
    'C:/tmp/PealzwareUI/controls/Divider.lua',
    'C:/tmp/PealzwareUI/controls/Dropdown.lua',
    'C:/tmp/PealzwareUI/controls/KeyPicker.lua',
    'C:/tmp/PealzwareUI/controls/Slider.lua',
    'C:/tmp/PealzwareUI/controls/Targets.lua',
    'C:/tmp/PealzwareUI/controls/TextBox.lua',
    'C:/tmp/PealzwareUI/controls/TextList.lua',
    'C:/tmp/PealzwareUI/controls/Toggle.lua',
    'C:/tmp/PealzwareUI/controls/TwoSlider.lua',
    'C:/tmp/PealzwareUI/core/Assets.lua',
    'C:/tmp/PealzwareUI/core/Color.lua',
    'C:/tmp/PealzwareUI/core/Palette.lua',
    'C:/tmp/PealzwareUI/core/Registry.lua',
    'C:/tmp/PealzwareUI/core/Services.lua',
    'C:/tmp/PealzwareUI/core/Sound.lua',
    'C:/tmp/PealzwareUI/core/Tween.lua',
    'C:/tmp/PealzwareUI/core/Utility.lua',
}

local compileFile
if loadfile then
    compileFile = loadfile
elseif readfile and (loadstring or load) then
    local loader = loadstring or load
    compileFile = function(path)
        return loader(readfile(path), '@' .. path)
    end
else
    print('Syntax checker unavailable in this Luau runtime: no loadfile or readfile+loader support.')
    return
end

local failures = 0

for _, path in ipairs(files) do
    local chunk, syntaxErr = compileFile(path)
    if not chunk then
        failures += 1
        print(('SYNTAX FAIL %s\n%s'):format(path, tostring(syntaxErr)))
    end
end

if failures > 0 then
    os.exit(1)
end

print(('Syntax OK: %d files'):format(#files))
