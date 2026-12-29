local Components = {}
local Things = Runtime.Things

function Components.CreateStyle(Type, Properties, Style)
    ThingCreated = Things.Create(Type)(Properties)

    return ThingCreated
end

function Components.Init()

end

function Components.Update(dt)

end

return Components