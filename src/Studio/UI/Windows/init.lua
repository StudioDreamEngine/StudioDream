local Windows = {}

function Windows.Init()
    Windows.CreateWindow(Configurations)
end

function Windows.CreateWindow(Configurations)
    local Window = {}

    Window.Base = Studio.Components.CreateStyle("Square",{
        Size = Pivot2D.FromScale(0.5,0.5),
        BackgroundTransparency = 1,
        Parent = Studio.UI.MainContainer,
    })

    Window.Padding = Studio.Components.CreateStyle("Padding",{
        Parent = Window.Base,
        PaddingX = 5,
        PaddingY = 5,
    })

    Window.Container = Studio.Components.CreateStyle("Square",{
        Size = Pivot2D.FromScale(1,1),
        CornerRadius = Corners.new(2,2,2,2),
        BackgroundTransparency = 1,
        OutlineSize = 1,
        OutlineColor = Color.FromHex("#35335C"),
        Parent = Window.Base,
    })

    return Window
end

return Windows