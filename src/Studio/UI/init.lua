local UI = {}

function UI.Setup()
    local GradientS = GradientSequence.NewSequence({GradientSequence.NewKey(1,Color.FromHex("#0F091F")),GradientSequence.NewKey(0,Color.FromHex("#1F192F"))},math.rad(90))

    UI.Background = UI.Components.CreateStyle("Square",{
        Size = Pivot2D.FromScale(1,1),
        --Gradient = GradientS,
        BackgroundColor = Color.FromHex("#0F091F"),
        Parent = UI.GetViewportInternal(),
    })

    UI.TopBar = UI.Components.CreateStyle("Square",{
        Size = Pivot2D.new(1,0,0,35),
        BackgroundTransparency = 1,
        Parent = UI.GetViewportInternal(),
    })

    UI.MainContainer = UI.Components.CreateStyle("Square",{
        Size = Pivot2D.new(1,0,0.915,35),
        Pivot = Vector2.new(0.5,0),
        BackgroundTransparency = 1,
        Position = Pivot2D.new(0.5,0,0,35),
        Parent = UI.GetViewportInternal(),
    })
end

function UI.DefineShortcuts()
    UI.CreateStyle = UI.Components.CreateStyle
    UI.Presets = UI.Components.Presets
end

function UI.Init()
    UI.Components = require("Studio.UI.Components")
    UI.Windows = require("Studio.UI.Windows")

    UI.Components.Init()

    UI.DefineShortcuts()
    UI.Setup()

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