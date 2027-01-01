local Windows = {}
local WindowHandles = {}

function Windows.GetDockFilter(Dock, SaveObject, Table)
    local Filtered = Table or {}

    for _, v in pairs(Dock.Children) do
        local Object = SaveObject and v.Object or nil
        local HasChildren = v.Object.Type=="Dock" and {} or nil
        local Child = {
            End = v.End,
            Object = Object,
            Child = HasChildren
        }
        
        table.insert(Filtered, Child)

        if HasChildren then
            Windows.GetDockFilter(v.Object, SaveObject, Child.Child)
        end
    end

    return Filtered
end

function Windows.SetByDockData(Table, Dock)
    local index = -1
    Dock = Dock or Studio.UI:GetMainDock()
    for i, v in ipairs(Table) do
        index += 1
        local Child = Dock.Children[index]
        Child.End = v.End

        if v.Child and Child.Object.Type == "Dock" then
            Windows.SetByDockData(v.Child, Child.Object)
            Child.Object:Update()
        end
    end
    Studio.UI:GetMainDock():Update()
end

function Windows.GetDockData()
    return Windows.GetDockFilter(Studio.UI:GetMainDock(), false)
    --Windows.SetByDockData(Filtered, Studio.UI:GetMainDock())
end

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

    DockMain:Add(Plugins,0.9)
    DockMain:Add(DockViewport,0.8)
    DockMain:Add(Debug,1)

    MainDock:Add(DockMain, 0.85)
    MainDock:Add(DockInspectors, 1)

    Studio.UI:UpdateLayout() -- hack
    Studio.Data.Misc.Docking:AssingSavedDockData(Windows.GetDockData())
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