local Windows = {}

function Windows.Init()
    local MainDock = Studio.UI:GetMainDock()

    local Explorer = Windows.CreateWindow({
        Name = "Explorer"
    })

    local Game = Windows.CreateWindow({
        Name = "Game"
    })

    local ToolBar = Windows.CreateWindow({
        Name = "ToolBar"
    })

    local Plugins = Windows.CreateWindow({
        Name = "Plugins"
    })

    local Inspector = Windows.CreateWindow({
        Name = "Inspector"
    })

    local Debug = Windows.CreateWindow({
        Name = "Debug"
    })

    local DockInspectors = Studio.UI:NewDock()
    DockInspectors.Direction = Enum.LayoutDirection.Vertical

    DockInspectors:Add(Explorer, 0.5)
    DockInspectors:Add(Inspector, 1)

    local DockMain = Studio.UI:NewDock()
    DockMain.Direction = Enum.LayoutDirection.Vertical

    local DockViewport = Studio.UI:NewDock()
    DockViewport.Direction = Enum.LayoutDirection.Horizontal

    DockViewport:Add(ToolBar,0.05)
    DockViewport:Add(Game,1)

    DockMain:Add(Plugins,0.1)
    DockMain:Add(DockViewport,0.8)
    DockMain:Add(Debug,1)

    MainDock:Add(DockMain, 0.85)
    MainDock:Add(DockInspectors, 1)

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