local Adorn = Object:extend()

function Adorn:new(Identifier)
    self.Material = Runtime.Things.New("Material")
    self.Drawable = Runtime.Backend3D.LoadAdorn(Identifier)
    self.Drawable.material = self.Material
    print(self.Drawable)
    Runtime.Backend3D.RegisterAdorn(self.Drawable, self.Drawable.UUID)

    self.Drawable.transform = Transform3D.FromPosition(0,0,0):GetMatrix()
end

function Adorn:SetTransform(Transform)
    self.Drawable.transform = Transform:GetMatrix()
end

return Adorn