--[[
    PealzwareUI / core / Assets.lua
    Asset ID mapping for all UI icons. Provides fallback Roblox asset IDs
    when local files are unavailable.
]]

local ASSET_PREFIX = 'pealzwareui'

local AssetMap = {
    ['add']               = 'rbxassetid://14368300605',
    ['alert']             = 'rbxassetid://14368301329',
    ['allowedicon']       = 'rbxassetid://14368302000',
    ['allowedtab']        = 'rbxassetid://14368302875',
    ['arrowmodule']       = 'rbxassetid://14473354880',
    ['back']              = 'rbxassetid://14368303894',
    ['bind']              = 'rbxassetid://14368304734',
    ['bindbkg']           = 'rbxassetid://14368305655',
    ['blatanticon']       = 'rbxassetid://14368306745',
    ['blockedicon']       = 'rbxassetid://14385669108',
    ['blockedtab']        = 'rbxassetid://14385672881',
    ['blur']              = 'rbxassetid://14898786664',
    ['blurnotif']         = 'rbxassetid://16738720137',
    ['close']             = 'rbxassetid://14368309446',
    ['closemini']         = 'rbxassetid://14368310467',
    ['colorpreview']      = 'rbxassetid://14368311578',
    ['combaticon']        = 'rbxassetid://14368312652',
    ['customsettings']    = 'rbxassetid://14403726449',
    ['dots']              = 'rbxassetid://14368314459',
    ['edit']              = 'rbxassetid://14368315443',
    ['expandright']       = 'rbxassetid://14368316544',
    ['expandup']          = 'rbxassetid://14368317595',
    ['friendstab']        = 'rbxassetid://14397462778',
    ['guisettings']       = 'rbxassetid://14368318994',
    ['guislider']         = 'rbxassetid://14368320020',
    ['guisliderrain']     = 'rbxassetid://14368321228',
    ['guiv4']             = 'rbxassetid://14368322199',
    ['guivape']           = 'rbxassetid://14657521312',
    ['info']              = 'rbxassetid://14368324807',
    ['inventoryicon']     = 'rbxassetid://14928011633',
    ['legit']             = 'rbxassetid://14425650534',
    ['legittab']          = 'rbxassetid://14426740825',
    ['miniicon']          = 'rbxassetid://14368326029',
    ['notification']      = 'rbxassetid://16738721069',
    ['overlaysicon']      = 'rbxassetid://14368339581',
    ['overlaystab']       = 'rbxassetid://14397380433',
    ['pin']               = 'rbxassetid://14368342301',
    ['profilesicon']      = 'rbxassetid://14397465323',
    ['radaricon']         = 'rbxassetid://14368343291',
    ['rainbow_1']         = 'rbxassetid://14368344374',
    ['rainbow_2']         = 'rbxassetid://14368345149',
    ['rainbow_3']         = 'rbxassetid://14368345840',
    ['rainbow_4']         = 'rbxassetid://14368346696',
    ['range']             = 'rbxassetid://14368347435',
    ['rangearrow']        = 'rbxassetid://14368348640',
    ['rendericon']        = 'rbxassetid://14368350193',
    ['rendertab']         = 'rbxassetid://14397373458',
    ['search']            = 'rbxassetid://14425646684',
    ['expandicon']        = 'rbxassetid://14368353032',
    ['targetinfoicon']    = 'rbxassetid://14368354234',
    ['targetnpc1']        = 'rbxassetid://14497400332',
    ['targetnpc2']        = 'rbxassetid://14497402744',
    ['targetplayers1']    = 'rbxassetid://14497396015',
    ['targetplayers2']    = 'rbxassetid://14497397862',
    ['targetstab']        = 'rbxassetid://14497393895',
    ['textguiicon']       = 'rbxassetid://14368355456',
    ['textv4']            = 'rbxassetid://14368357095',
    ['textvape']          = 'rbxassetid://14368358200',
    ['utilityicon']       = 'rbxassetid://14368359107',
    ['vape']              = 'rbxassetid://14373395239',
    ['warning']           = 'rbxassetid://14368361552',
    ['worldicon']         = 'rbxassetid://14368362492',
    -- Color picker assets (from LinoraLib)
    ['satvibmap']         = 'rbxassetid://4155801252',
    ['cursor_ring']       = 'rbxassetid://9619665977',
    ['checker']           = 'rbxassetid://12977615774',
    ['transparency_bar']  = 'rbxassetid://12978095818',
}

local Assets = {}
Assets.Prefix = ASSET_PREFIX

local _getcustomasset = getcustomasset or function() return '' end
local _isfile = isfile or function() return false end

function Assets.Get(name)
    local localPath = ASSET_PREFIX .. '/assets/' .. name .. '.png'
    if _isfile(localPath) then
        local ok, result = pcall(_getcustomasset, localPath)
        if ok and result and result ~= '' then
            return result
        end
    end
    return AssetMap[name] or ''
end

function Assets.GetRaw(name)
    return AssetMap[name] or ''
end

function Assets.SetPrefix(prefix)
    ASSET_PREFIX = prefix
    Assets.Prefix = prefix
end

function Assets.Register(name, assetId)
    AssetMap[name] = assetId
end

return Assets
