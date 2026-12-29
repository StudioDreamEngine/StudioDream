local Utils = {}

function Utils.Init()
    Utils.CreateWindow(Configurations)
end

function Utils.CreateWindow(Configurations)
    local Window = {}

    Window.Base = Studio.UI.Scenes.Create("Square",{
        Size = Pivot2D.FromScale(0.5,0.5),
        BackgroundTransparency = 1,
        Parent = Studio.UI.MainContainer,
    })

    Window.Padding = Studio.UI.Scenes.Create("Padding",{
        Parent = Window.Base,
        PaddingX = 5,
        PaddingY = 5,
    })

    Window.Container = Studio.UI.Scenes.Create("Square",{
        Size = Pivot2D.FromScale(1,1),
        CornerRadius = Corners.new(2,2,2,2),
        BackgroundTransparency = 1,
        OutlineSize = 1,
        OutlineColor = Color.FromHex("#35335C"),
        Parent = Window.Base,
    })

    return Window
end

return Utils