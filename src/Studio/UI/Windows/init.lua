local Windows = {}

function Windows.Init()
    Windows.CreateWindow(Configurations)
end

function Windows.CreateWindow(Configurations)
    local Window = {}

    Configurations = Configurations or {}

    Window.Style = Studio.UI.Styles:CreateWindowStyle()

    return Window
end

return Windows