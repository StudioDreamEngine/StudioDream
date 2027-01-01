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

    function Window:SetTransform(Position, Size)
        Window.Component.Base:SetPosition(Pivot2D.FromOffset(Position))
        Window.Component.Base:SetSize(Pivot2D.FromOffset(Size))
    end

    return Window
end

return Windows