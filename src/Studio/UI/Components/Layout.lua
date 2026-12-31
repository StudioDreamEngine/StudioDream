-- General layout related components
local Layout = {}

function Layout:CreateWindow()
    local Window = {}

    Window.Base = Studio.UI.Components:Object("Square",{
        Size = Pivot2D.FromScale(0.5,0.5),
        BackgroundTransparency = 1,
        Parent = Studio.UI.MainContainer,
    })

    Window.Padding = Studio.UI.Components:Object("Padding",{
        Parent = Window.Base,
        PaddingX = 5,
        PaddingY = 5,
    })

    Window.Background = Studio.UI.Components:Object("Square",{
        Size = Pivot2D.FromScale(1,1),
        CornerRadius = Corners.new(2,2,0,0),
        BackgroundTransparency = 0,
        BackgroundColor = "Background",
        OutlineSize = 1,
        OutlineColor = "Outline",
        Parent = Window.Base,
    })

    Window.Padding = Studio.UI.Components:Object("Padding",{
        Parent = Window.Background,
        PaddingX = 10,
        PaddingY = 10,
    })

    Window.Container = Studio.UI.Components:Object("Square",{
        Size = Pivot2D.FromScale(1,1),
        CornerRadius = Corners.new(2,2,0,0),
        BackgroundTransparency = 0,
        Pivot = Vector2.new(0.5,1),
        Position = Pivot2D.FromScale(0.5,1),
        BackgroundColor = "Background",
        Parent = Window.Background,
    })

    function Window:Destroy()
        self.Base:Destroy()
        table.clear(self)
    end

    return Window
end

function Layout:WindowName(Name,Window)
    Window.Name = Studio.UI.Components:Object("Text",{
        Size = Pivot2D.new(1,0,0,25),
        Text = Name,
        BackgroundTransparency = 1,
        ForegroundColor = Color.FromHex("#FFFFFF"),
        Parent = Window.Background,
    })

    Window.Line = Studio.UI.Components:Object("Square",{
        Size = Pivot2D.new(1,10,0,2),
        BackgroundTransparency = 0,
        Pivot = Vector2.new(0.5,0),
        Position = Pivot2D.FromScale(0.5,1),
        BackgroundColor = Color.FromHex("#35335C"),
        Parent = Window.Name,
    })

    Window.Container:SetSize(Pivot2D.new(1,0,1,-25))
end

return Layout