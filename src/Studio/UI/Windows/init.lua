local Windows = {}

function Windows.Init()
    local MainDock = Studio.UI:GetMainDock()

    local Window1 = Windows.CreateWindow({
        Name = "Window 1"
    })

    local Window2 = Windows.CreateWindow({
        Name = "Window 2"
    })

    local Window3 = Windows.CreateWindow({
        Name = "Window 3"
    })

    local Window4 = Windows.CreateWindow({
        Name = "Window 4"
    })

    local Dock = Studio.UI:NewDock()
    Dock.Direction = Enum.LayoutDirection.Vertical

    Dock:Add(Window1, 0.5)
    Dock:Add(Window4, 1)

    MainDock:Add(Dock, 0.2)
    MainDock:Add(Window2, 0.8)
    MainDock:Add(Window3, 1)

    Studio.UI:UpdateLayout()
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