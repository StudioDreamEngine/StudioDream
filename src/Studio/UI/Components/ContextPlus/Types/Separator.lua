return function(Func, Object, Parent)
    Parent:SetSize(Pivot2D.new(1,0,0,8))
    Components.CreateStyle("Square",{
        Size = Pivot2D.new(1,0,0,1),
        Position = Pivot2D.FromScale(0.5,0.5),
        Pivot = Vector2.new(0.5,0.5),
        BackgroundColor = "Primary",
        BackgroundTransparency = 0,
        Parent = Parent,
    })
end,