local Components = {}
local Things = Runtime.Things

local Themer = require("Studio.UI.Components.Themer")

function Components:Object(Type, Properties)
    local Lookup = Themer.SetupTheme(Properties)

    ThingCreated = Things.Create(Type)(Properties)

    Themer.RegisterLookup(ThingCreated, Lookup)

    return ThingCreated
end

--[[
    Studio.
]]

function Components.Init()
    Studio.Data.Unpack:UnpackService(Components,"Studio.UI.Components.Layout") -- Will Unpack: Window, WindowName
end

function Components.Update(dt)

end

return Components