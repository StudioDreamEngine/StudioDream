local Things = Runtime.Things

---@module 'Thing'
---@class Model
local Model = Things.Extend("Folder")

function Model:new() 
    Model.super.new(self)

end

function Model:DefineAPI()
    Model.super.DefineAPI(self)

    self.Proxy.Icon("Model")
end

function Model:OnRemove()
    Model.super.OnRemove(self)

end

function Model:GetPivot()
    local positionSum = Vector3.new(0,0,0)
    local numParts = 0
    local Rotation

    for i, part in pairs(self:GetDescendants()) do
        if part:IsA("Transformable3D") then
            numParts += 1
            positionSum += part.Position

            if not Rotation then
                Rotation = part.Transform
            end
        end
    end

    if numParts == 0 then
        return Transform3D.Identity
    end

    local RotOnly = Transform3D.FromPosition(-Rotation.Position)*Rotation

    return Transform3D.FromPosition(positionSum / numParts) * RotOnly
end

function Model:PivotTo(Transform)
    Utils.AssertType(Transform,"Transform3D")

    local Delta = Transform*self:GetPivot():Inverse()

    for i,v in pairs(self:GetDescendants()) do
        if v:IsA("Transformable3D") then
            v:SetTransform(Delta*v.Transform)
        end
    end
end

function Model:Update(dt)

end

return Model