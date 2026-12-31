local Windows = {}

function Windows.Init()
    Windows.CreateWindow({
        Name = "Hello"
    })
end

function Windows.CreateWindow(Configurations)
    local Window = {}

    Configurations = Configurations or {}

    Window.Component = Studio.UI.Components:Window()

    if Configurations.Name then
        Studio.UI.Components:WindowName(Configurations.Name,Window.Component)
    end

    return Window
end

return Windows