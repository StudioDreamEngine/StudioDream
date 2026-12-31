local Styles = {}

function Styles:CreateWindowStyle()
    local Window = {}

    Window.Base = Studio.UI.CreateStyle("Square",{
        Size = Pivot2D.FromScale(0.5,0.5),
        BackgroundTransparency = 1,
        Parent = Studio.UI.MainContainer,
    })

    Window.Padding = Studio.UI.CreateStyle("Padding",{
        Parent = Window.Base,
        PaddingX = 5,
        PaddingY = 5,
    })

    Window.Container = Studio.UI.CreateStyle("Square",{
        Size = Pivot2D.FromScale(1,1),
        CornerRadius = Corners.new(2,2,2,2),
        BackgroundTransparency = 0,
        BackgroundColor = Color.FromHex("#0F091F"),
        OutlineSize = 1,
        OutlineColor = Color.FromHex("#35335C"),
        Parent = Window.Base,
    })

    function Window:Destroy()
        self.Base:Destroy()
        table.clear(self)
    end

    return Window
end

return Styles