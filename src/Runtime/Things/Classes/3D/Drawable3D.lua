local Things = Runtime.Things

---@class Drawable3D: Transformable3D
local Drawable3D = Things.Extend("Transformable3D")

function Drawable3D:new()
    Drawable3D.super.new(self)

    self.Outline = false
    self.Drawable = nil ---@class DreamObject
    self.Resource = nil

    self.BoundingSphere = Dream:newBoundingSphere()

    self.Collidable = true
    self.Dynamic = false

    self.PhysicalShape = Enum.PhysicsShape.Cube

    self.Physics = {
        Body = nil,
        Shape = nil
    }

    self.Mass = 1
    self.Velocity = Vector3.zero
    self.RotationalVelocity = Vector3.zero

    self.ContactStarted = Signal:New("OnContactStarted")
    self.ContactStopped = Signal:New("OnContactStopped")

    self.Transparency = 0
    self.Color = Color.new(1,1,1)

    self.MaterialDirty = true -- Previous dirty number for the material

    self.MaterialOverrides = {}
    self.Material = Runtime.Things.CreateTemplate("Material") ---@class Material

    self.MaterialList = {}
    printVerbose("Create reflection")
end

function Drawable3D:DefineAPI()
    Drawable3D.super.DefineAPI(self)
    
    self.Proxy.Property("Vector3 Scale")--, "boolean Outline")
    self.Proxy.Property("Thing Material","number Transparency","Color Color")
    self.Proxy.Property("Vector3 Velocity", "Vector3 RotationalVelocity", "boolean Collidable", "boolean Dynamic", "Enum.PhysicsShape PhysicalShape")

    self.Proxy.Group("Physics", "Dynamic", "Velocity", "RotationalVelocity", "Collidable", "PhysicalShape")
    self.Proxy.Group("Transform", "Scale")
    self.Proxy.Group("Visuals", "Material","Color","Transparency")
end

function Drawable3D:UpdateTransferValues()
    local SentColor = self.Color
    SentColor.A = 1-self.Transparency

    self:SetMaterialOverride("Color",SentColor)
end

function Drawable3D:SetColor(Colord)
    self.Color = Colord

    self:UpdateTransferValues()
end

function Drawable3D:SetTransparency(number)
    self:SetMaterialOverride("Alpha",true)

    self.Transparency = number

    self:UpdateTransferValues()
end

function Drawable3D:SetOutline(Toggle)
    self.Outline = Toggle
end

function Drawable3D:SetCollidable(New)
    self.Collidable = New

    self:UpdateBodyShape()
end

function Drawable3D:DestroyBody()
    if self.Physics.Body then
        Jolt.DestroyBody(self.Physics.Body)
        self.Physics.Body = nil
    end
end

function Drawable3D:DestroyShape()
    if self.Physics.Shape then
        Jolt.DestroyShape(self.Physics.Shape)
        self.Physics.Shape = nil
    end
end

function Drawable3D:OnRemove()
    self:DestroyBody() -- the fact we dont havent made this a thing until 0.9
    self:DestroyShape()

    self.Physics = {}
    self.World = nil

    self.Material = nil
    table.clear(self.MaterialList) -- for some insane reason this keeps enviornment 

    Drawable3D.super.OnRemove(self)
end

function Drawable3D:UpdateMaterial()
    self.MaterialDirty = true
end

function Drawable3D:SetMaterialOverride(Name, Value)
    self.MaterialOverrides[Name] = Value
    self:UpdateMaterial()
end

function Drawable3D:RemoveMaterialOverride(Name)
    self.MaterialOverrides[Name] = nil
    self:UpdateMaterial()
end

function Drawable3D:SetMaterial(NewMaterial)
    self.Material = NewMaterial
end

---@param NewVelocity Vector3
function Drawable3D:SetVelocity(NewVelocity)
    self.Velocity = NewVelocity

    if self.Physics.Body then
        self.Physics.Body:SetVelocity(NewVelocity)
    end
end

function Drawable3D:SetRotationalVelocity(NewVelocity)
    self.RotationalVelocity = NewVelocity

    if self.Physics.Body then
        self.Physics.Body:SetAngularVelocity(NewVelocity)
    end
end

-- Called when added to a new PhysicsSystem
function Drawable3D:WorldAdded()
    Drawable3D.super.WorldAdded(self)
    local PhysicsWorld = self.World.PhysicsWorld

    self.Physics.Body = Jolt.AddBody(PhysicsWorld)
    self.Physics.Body:SetIdentifier(self.UUID)

    self:UpdateBodyShape()
    self:UpdatePhysicsTransform()
end


-- Called when removed from a PhysicsSystem
function Drawable3D:WorldRemoved()
    Drawable3D.super.WorldRemoved(self)
    self:DestroyBody()
end

function Drawable3D:GetPhysicsTransform()
    return self.Physics.Body:GetTransform()
end

function Drawable3D:UpdatePhysicsTransform()
    -- MIGRATE TO JOLT
    self.Physics.Body:SetTransform(self.Transform)
    self.Physics.Body:SetDynamic(self.Dynamic, self)

    --self.PhysicsBody:setWorldTransform(Runtime.Phys:ToBullet(self.Transform))
    --self.PhysicsBody:activate()
end

function Drawable3D:UpdatePhysicsShape()
    local Data = {}
    Data.Size = self.Size
    Data.Mesh = self.Drawable

    self.Physics.Shape = Jolt.CreateShape(self.PhysicalShape, Data)
    self:UpdateBodyShape()
end

--[[function Drawable3D:GetMass()
    if self.Physics.Shape then
        return 0--self.Physics.Shape:GetMassProperties()
    end
end]]

-- Change the actual body shape of the jolt body if needed
function Drawable3D:UpdateBodyShape()
    print("Start update")
    if (not self.Physics.Body) then print("Cannot update body shape: no physics body found") return end

    local TargetShape = Jolt.GetEmptyShape()

    if self.Collidable then
        TargetShape = self.Physics.Shape or TargetShape
    end

    print("Change shape")
    Jolt.ChangeBodyShape(self.Physics.Body, TargetShape)
    print("Done")
end

function Drawable3D:SetScale(NewScale)
    Drawable3D.super.SetScale(self, NewScale)

    self.Size = self.Scale * self.Drawable:getBoundingBox()

    self:UpdatePhysicsShape()
    self:UpdateBounds()
end

function Drawable3D:SetDynamic(NewDynamic)
    self.Dynamic = NewDynamic

    self:UpdatePhysicsTransform()
end

function Drawable3D:UpdateMatrix()
    Drawable3D.super.UpdateMatrix(self)

    if self.Physics.Body then
        self:UpdatePhysicsTransform()
    end
end

-- Update bounding sphere of object
function Drawable3D:UpdateBounds()
    self.BoundingSphere = Dream:newBoundingSphere(self.Drawable:updateBoundingSphere(self.Scale:Magnitude()))
end

function Drawable3D:GetVelocity()
    return self.Physics.Body:GetVelocity()
end

function Drawable3D:GetRotationalVelocity()
    return self.Physics.Body:GetAngularVelocity()
end

function Drawable3D:AddTask()
    local Selected = Runtime.SelectionPriority.GetSelected()
    
    if table.find(Selected, self) then
        self.MaterialList.Stencil = true
        self.MaterialDirty = true
    end

    if Runtime.Backend3D.GlobalWireframe then
        self.MaterialList.Wireframe = true
        self.MaterialDirty = true
    end

    -- If theres ever a referencing issue, comment out this line and see if it fixes it because this line is a little bitch
    Dream:addMesh(self.Drawable, self.Matrix, self.MaterialList)
end

function Drawable3D:CheckAABB(Min, Max)
    local DrawableMin = self.Position - self.Size/2
    local DrawableMax = self.Position + self.Size/2

    return (DrawableMin.X < Min.X) and (DrawableMax.X > Max.X) 
        and (DrawableMin.Y < Min.Y) and (DrawableMax.Y > Max.Y) 
        and (DrawableMin.Z < Min.Z) and (DrawableMax.Z > Max.Z)
end

-- Hacky mesh resource system because dream loads an object directly from a file's contents
function Drawable3D:SetResource(NewResource)
    self.Drawable, self.Resource = Runtime.Backend3D.LoadMesh(NewResource, self.UUID)
    printVerbose("Set new resource:",self.Resource,self.Drawable)
    if (not self.Drawable) then return end
    
    self.Size = self.Scale * self.Drawable:getBoundingBox()

    self:UpdateBounds()
    self:UpdatePhysicsShape()
end

function Drawable3D:Update(dt)
    Drawable3D.super.Update(self, dt)

    if self.Material and self.Material.Dirty ~= self.MaterialDirty then
        self.MaterialDirty = self.Material.Dirty
        self.MaterialList = self.Material:CreateList(self.MaterialOverrides)
    end

    if (not self.Drawable) then return end

    self.Mass = 1    
    self.Drawable.reflection = self.Material and (self.Material.Reflective and self._Reflection or false) or false
end

return Drawable3D