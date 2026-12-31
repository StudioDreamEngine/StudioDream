local Windows = {}

function Windows.Init()
    Windows.CreateWindow(Configurations)
end

function Windows.CreateWindow(Configurations)
    local Window = {}

    Configurations = Configurations or {}

    Window.Preset = Studio.UI.Presets:CreateWindowStyle()

    return Window
end

return Windows