local Node = {}
Node.__index = Node

local Things = Runtime.Things

function Node.new(Thing)
    local self = setmetatable({},Node)

    Thing.SpacialVolume = 0
    
    self.Thing = Thing

    return self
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
    print(self.Thing.AbsoluteVolume,self.Thing.SpacialVolume)
end

function Node:Destroy()
    table.clear(self)
end

return Node