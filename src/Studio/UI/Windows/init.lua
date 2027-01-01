local Windows = {}
local WindowHandles = {}

function Windows.Init()
    local MainDock = Studio.UI:GetMainDock()

    local Explorer = Windows.CreateWindow("TestWindow") --"Explorer")
    local Viewport = Windows.CreateWindow("Viewport")
    local ToolBar = Windows.CreateWindow("ToolBar")
    local Plugins = Windows.CreateWindow("Plugins")
    local Inspector = Windows.CreateWindow("Inspector")
    local Debug = Windows.CreateWindow("Debug")

    local DockInspectors = Studio.UI:NewDock()
    DockInspectors.Direction = Enum.LayoutDirection.Vertical

    DockInspectors:Add(Explorer, 0.5)
    DockInspectors:Add(Inspector, 1)

    local DockMain = Studio.UI:NewDock()
    DockMain.Direction = Enum.LayoutDirection.Vertical

    local DockViewport = Studio.UI:NewDock()
    DockViewport.Direction = Enum.LayoutDirection.Horizontal

    DockViewport:Add(ToolBar,0.05)
    DockViewport:Add(Viewport,1)

    DockMain:Add(Plugins,0.1)
    DockMain:Add(DockViewport,0.8)
    DockMain:Add(Debug,1)

    MainDock:Add(DockMain, 0.85)
    MainDock:Add(DockInspectors, 1)

    Studio.UI:UpdateLayout() -- hack
end

function Windows.GetHandle(Namespace)
    return WindowHandles[Namespace]
end

function Windows.CreateWindow(Namespace)
    local Window = {}

    local Success, Module = pcall(require, "Studio.UI.Windows."..Namespace)

    if (not Success) then
        print("Failed to load window: "..Namespace)
        Module = {
            Configuration = {
                Name = "Unknown Window",
                Titlebar = true
            },
            Init = function(...) end
        }
    end
    
    local Config = Module.Configuration

    Window.Module = Module
    Window.Component = Studio.UI.Components:Window()

    if Module.Init then
        Module.Init(Window, Window.Component.Container)
    end

    if Config.Titlebar then
        Studio.UI.Components:WindowName(Config.Name, Window.Component)
    end

    function Window:SetTransform(Position, Size)
        Window.Component.Base:SetPosition(Pivot2D.FromOffset(Position))
        Window.Component.Base:SetSize(Pivot2D.FromOffset(Size))
    end

    WindowHandles[Namespace] = Window

    return Window
end

function Windows.Update()
    
end

return Windows