local Things = Runtime.Things
local Components = Studio.Components

return function(Choice, Object, Parent)
    local Padding = Components.CreateStyle("Padding", {
        PaddingX = 2,
        PaddingY = 2,
        Parent = Parent,
    })
    local Button = Components.CreateStyle("TextButton", {
        Text = Choice.Text,
        Size = Pivot2D.FromScale(0.9,0.9),
        Position = Pivot2D.FromScale(0.5,0.5),
        Pivot = Vector2.new(0.5,0.5),
        Parent = Parent,
        BackgroundColor = "Outline",
        Font = "FontBold",
        Alignment = Enum.Alignment.MiddleLeft,
        CornerRadius = 100,
        HoverColorMultiplier = 0.5,
    })

    if Choice.Function then
        Button.Clicked:Connect(function()
            Object:Toggle(false)
            Choice.Function()
        end)
    end
end