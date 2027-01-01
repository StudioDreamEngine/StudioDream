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
    local Layout = require("Studio.UI.Components.Layout") -- TODO: Component merge system of some kind?

    Studio.Data.Unpack:UnpackService(Components,Layout) -- Will Unpack: Window, WindowName
end

function Components.Update(dt)

end

return Components