local Windows = {}

function Windows.Init()
    Windows.CreateWindow(Configurations)
end

function Windows.CreateWindow(Configurations)
    local Window = {}

    Configurations = Configurations or {}

    Window.Component = Studio.UI.Components:Window()

    return Window
end

return Windows