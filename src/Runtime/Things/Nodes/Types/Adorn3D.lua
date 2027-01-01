local Adorn = Object:extend()

function Adorn:new(Identifier)
    self.Material = Runtime.Things.New("Material")

    self.Drawable = Runtime.Backend3D.LoadAdorn(Identifier)
    self.Material.DepthTest = false
    self.Drawable.material = self.Material

    Runtime.Backend3D.RegisterAdorn(self.Drawable, self.Drawable.UUID)

    self.Drawable.transform = Transform3D.FromPosition(0,0,0):GetMatrix()
    
    self.Scale = Vector3.new(1,1,1)
    self.Transform = Transform3D.FromPosition(0,0,0)
end

function Adorn:UpdateTransforms()
    self.Drawable:resetTransform()
    self.Drawable.transform = self.Transform:GetMatrix()
    self.Drawable:scale(self.Scale.X,self.Scale.Y,self.Scale.Z)
end

function Adorn:SetScale(Vec)
    self.Scale = Vec
    
    self:UpdateTransforms()
end

function Adorn:SetColor(Color)
    self.Material.Color = Color
    self.Material:UpdateMaterial()
end

function Adorn:SetTransform(Transform)
    self.Transform = Transform

    self:UpdateTransforms()
end

return Adorn