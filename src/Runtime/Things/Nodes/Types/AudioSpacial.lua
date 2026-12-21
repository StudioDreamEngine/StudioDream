local Node = Object:extend()
local Things = Runtime.Things

function Node:new(Thing)
    Node.super.new(self)

    Thing.SpacialVolume = 0
    self.Thing = Thing
end

function Node:GetTranformParent()

    local function LoopThoughParents(Object)
        if self.Thing.Parent:IsA("Transformable3D") then
            return self.Thing.Parent
        elseif self.Thing.Parent:IsA("Folder") then
            LoopThoughParents(self.Thing.Parent)
        else
            return nil
        end
    end

    return LoopThoughParents(self.Object)
end

function Node:GetCam()
    return Things.Root:GetEnvironment().Camera
end

function Node:CalculateSpacialVolume()
    local Transform = self:GetTranformParent()
    local WorkingCam = self:GetCam()

    if not WorkingCam then 
        self.Thing.SpacialVolume = 0
        return 
    end

    local Distance = (Transform.Position-WorkingCam.Position):Magnitude()
    self.Thing.SpacialVolume = math.clamp(1-Distance/self.Thing.SpaceMaxDistance,0,1)
end

function Node:CalculateAbsoluteVolume()
    return self.Thing.SpacialVolume*self.Thing.Volume
end

function Node:Render(dt)
    self:CalculateSpacialVolume()
    self.Thing:SetAbsoluteVolume(self:CalculateAbsoluteVolume()/100)
end

function Node:Destroy()
    table.clear(self)
end

return Node