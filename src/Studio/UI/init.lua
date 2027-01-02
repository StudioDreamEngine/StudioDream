local UI = {}

function UI.Setup()
    UI.Background = UI.Components:Object("Square",{
        Size = Pivot2D.FromScale(1,1),
        Gradient = "BackGradient",
        Parent = UI.GetViewportInternal(),
    })

    UI.TopBar = UI.Components:Object("Square",{
        Size = Pivot2D.new(1,0,0,35),
        BackgroundTransparency = 1,
        Parent = UI.GetViewportInternal(),
    })

    UI.MainContainer = UI.Components:Object("Square",{
        Size = Pivot2D.new(1,0,1,-35),
        Pivot = Vector2.new(0.5,0),
        BackgroundTransparency = 1,
        Position = Pivot2D.new(0.5,0,0,35),
        Parent = UI.GetViewportInternal(),
    })
end

function UI.DefineShortcuts()
    UI.NewDock = UI.LayoutManager.NewDock
    UI.UpdateLayout = UI.LayoutManager.UpdateLayoutNow
end

function UI:GetWindowHandle(Namespace)
    return UI.Windows.GetHandle(Namespace)
end

function UI:GetMainDock()
    return UI.LayoutManager.MainDock
end

function UI.Init()
    UI.ThemeManager = require("Studio.UI.ThemeManager")
    UI.ThemeManager.Init()

    UI.Components = require("Studio.UI.Components")
    UI.Windows = require("Studio.UI.Windows")

    UI.Components.Init()

    UI.Setup()

    UI.LayoutManager = require("Studio.UI.LayoutManager")
    UI.LayoutManager.Init(UI.MainContainer)

    UI.DefineShortcuts()

    UI.Windows.Init()
end

function UI.GetViewportInternal()
    return Runtime.Things.RenderRoot
end

function UI.Update(dt)
    UI.Components.Update(dt)
    --UI.Windows.Update(dt)
end

return UI