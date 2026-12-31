-- Handle the management and application of themes to objects themself.
local Themer = {}

local ThemeManager = Studio.UI.ThemeManager
local ThemeRegistry = {}

function Themer.RegisterToTheme(Object, PropertyName, PaletteID)
    if (not ThemeRegistry[Object]) then ThemeRegistry[Object] = {} end

    Runtime.Things.SetProperty(Object, PropertyName, ThemeManager:GetPalette()[PaletteID])

    ThemeRegistry[Object][PropertyName] = PaletteID
end

function Themer.Refresh(Object)
    for _, v in pairs(ThemeRegistry[Object]) do
        Runtime.Things.SetProperty(Object, v.PropertyName, ThemeManager:GetPalette()[v.ColorName])
    end
end

function Themer.RefreshAll()
    for Object, _ in pairs(ThemeRegistry) do
        Themer.Refresh(Object)
    end
end

function Themer.RegisterLookup(Object, Lookup)
    ThemeRegistry[Object] = Lookup
end

function Themer.SetupTheme(Properties)
    local Lookup = {}
    local ThemeList = ThemeManager:GetThemeProperties()

    for Name, Value in pairs(Properties) do
        if table.find(ThemeList, Name) and table.find(ThemeManager:GetPaletteIndex(), Value) then
            Lookup[Name] = Value
            Properties[Name] = ThemeManager:GetPalette()[Value]
        end
    end

    return Lookup
end

return Themer