local Components = {}
local Things = Runtime.Things

function Components:Object(Type, Properties, Style)
    ThingCreated = Things.Create(Type)(Properties)

    return ThingCreated
end

--[[
    Studio.
]]

function Components.Init()
    local Layout = require("Studio.UI.Components.Layout")

    Components.Window = Layout.CreateWindow
end

function Components.Update(dt)

end

return Components