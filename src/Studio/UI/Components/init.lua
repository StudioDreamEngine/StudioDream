local Components = {}
local Things = Runtime.Things

function Components.CreateStyle(Type, Properties, Style)
    ThingCreated = Things.Create(Type)(Properties)

    return ThingCreated
end

function Components.Init()
    Components.Styles = require("Studio.UI.Components.Styles")
end

function Components.Update(dt)

end

return Components