local repo = 'https://raw.githubusercontent.com/1AreYouMental110/PealzwareUI/main/'

local loadLibrary = assert(loadstring(game:HttpGet(repo .. 'Library.lua')))
local Library = loadLibrary()(repo)

local combat = Library:CreateCategory({
    Name = 'Combat',
    Icon = Library.Assets.Get('combaticon'),
    Size = UDim2.fromOffset(16, 16),
})

local killaura = combat:CreateModule({
    Name = 'KillAura',
    Tooltip = 'Example combat module.',
    Function = function(enabled)
        print('KillAura:', enabled)
    end,
})

killaura:CreateToggle({
    Name = 'Auto Block',
    Tooltip = 'Example toggle option.',
})

killaura:CreateSlider({
    Name = 'Range',
    Min = 1,
    Max = 20,
    Default = 6,
    Increment = 0.5,
    Tooltip = 'Example slider option.',
})

killaura:CreateDropdown({
    Name = 'Target Mode',
    List = {'Closest', 'Lowest Health', 'Distance'},
    Default = 'Closest',
})

local render = Library:CreateCategory({
    Name = 'Render',
    Icon = Library.Assets.Get('rendericon'),
    Size = UDim2.fromOffset(16, 16),
})

render:CreateModule({
    Name = 'ESP',
    Tooltip = 'Example render module.',
    Function = function(enabled)
        print('ESP:', enabled)
    end,
})

local overlay = Library:CreateOverlay({
    Name = 'Target Info',
    Icon = Library.Assets.Get('targetinfoicon'),
    Size = UDim2.fromOffset(16, 16),
    Function = function(enabled)
        print('Target Info overlay:', enabled)
    end,
})

overlay:CreateTextBox({
    Name = 'Title',
    Default = 'Target Info',
})

Library:CreateCategoryList({
    Name = 'Friends',
    Icon = Library.Assets.Get('friendstab'),
    CategoryIcon = Library.Assets.Get('friendstab'),
    Size = UDim2.fromOffset(16, 16),
    CategorySize = UDim2.fromOffset(16, 16),
    Placeholder = 'Add friend...',
    List = {'Builderman'},
    ListEnabled = {'Builderman'},
    Color = Color3.fromRGB(5, 134, 105),
})

Library.ThemeManager:LoadDefault()
Library.SaveManager:LoadAutoloadConfig()
