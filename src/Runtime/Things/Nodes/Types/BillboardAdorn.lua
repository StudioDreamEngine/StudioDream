local Adorn = Object:extend()
local BillboardNode = Runtime.Nodes.Get("Billboard")

function Adorn:new(Love2dImage,StartPos)
    self.Drawable, self.CanvasIdentifier = BillboardNode.CreateBillboard(Love2dImage)
    self.Drawable.material:UpdateMaterial()
    
    self.RenderType = "Default-Mode"

    self.Position = StartPos or Vector3.new(0,0,0)
    self.Rotation = 0

    self.UUID = CreateUUID()

    Runtime.Backend3D.RegisterAdorn(self.Drawable,self.UUID)
end

function Adorn:RenderTypes(Env)
    if self.RenderType == "Default-Mode" then
        BillboardNode.UpdateTransform(self, self.Position, Env, self.Rotation)
    elseif self.RenderType == "Y-Mode" then
        BillboardNode.UpdateTransformY(self, self.Position, Env, self.Rotation)
    end
end

function Adorn:SetColor(Color)
    self.Drawable.material.Color = Color
    self.Drawable.material:UpdateMaterial()
end

function Adorn:Update()
    local Env = Runtime.Things.Root:GetEnvironment()
    if Env then
        self:RenderTypes(Env)
    end
end

function Adorn:Destroy()
    Runtime.Backend3D.UnregisterAdorn(self.UUID)
    self.Drawable.material:Destroy()
    self.Drawable.material = nil
    table.clear(self)
    self = nil
end

function Adorn:ChangeImage(Image)
    BillboardNode.ChangeCanvas(self.Drawable,Image)
end

return Adorn