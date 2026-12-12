local Things = Runtime.Things
local Backend3D = Runtime.Backend3D
local SpatialService = Runtime.Services.Service("SpatialService") ---@class SpatialService
local RuntimeService = Runtime.Services.Service("RuntimeService") ---@class RuntimeService

---@class Environment: ViewportContainer
local Environment = Things.Extend("ViewportContainer")

function Environment:new()
    Environment.super.new(self)

    self.Explorer = {
        Visible = true,
        Icon = "Environment"
    }

    self.Camera = nil

    self.StepPhysics = false
    self.PausePhysics = false

    self.CollisionSteps = 1
    self.Gravity = Vector3.new(0,-10,0)

    self.Objects = {}
    self.Lights = {}
    self.DisplayList = ThingGroup.new()

    self.PhysicsWorld = Jolt.NewPhysicsWorld()
    self.PhysicsWorld:SetGravity(self.Gravity)

    RuntimeService.OnRunning:ConnectOnce(function()
        self.StepPhysics = true
    end)

    self.PhysicsBodies = {}
end

function Environment:DefineAPI()
    Environment.super.DefineAPI(self)

    self.Proxy.Icon("Environment")
    self.Proxy.Property("Vector3 Gravity", "boolean PausePhysics", "Thing Camera")
    
    self.Proxy.Group("Physics", "Gravity", "PausePhysics")
    self.Proxy.Group("Rendering", "Camera")
    
    self.Proxy.MakeCreatable()
end

--[[function Environment:AddLight(Obj)
    table.insert(self.Lights,Obj)
end]]

function Environment:SetGravity(NewGravity)
    self.Gravity = NewGravity
    self.PhysicsWorld:SetGravity(NewGravity)
end

function Environment:Raycast(origin, direction, FilterInformation)
    return SpatialService:Raycast(origin, direction, self.Objects, FilterInformation)
end

function Environment:HandlePhysicsHierachy(Child)
    if (not self.PhysicsBodies[Child]) then -- Add new body
        self.PhysicsBodies[Child] = true

        Child.World = self
        Child:WorldAdded()
    end
end

function Environment:Clear()
    self.PhysicsBodies = {}
    
    table.clear(self.Objects)
    table.clear(self.Lights)
    self.DisplayList:Destroy()
end

function Environment:ManageWorldChildren(Children)
    for _, Child in pairs(Children) do
        if Child:IsA("Drawable3D") then
            self.Objects[Child.UUID] = Child
            self:HandlePhysicsHierachy(Child)
        elseif Child:IsA("Light") then
            table.insert(self.Lights, Child.Light)
        elseif Child:IsA("Line") then
            self.DisplayList:AddThing(Child)
        end
    end

    for Child, _ in pairs(self.PhysicsBodies) do
        if (not self.Objects[Child.UUID]) then -- Remove from physics world
            self.PhysicsBodies[Child] = nil

            Child.World = nil
            Child:WorldRemoved()
        end
    end
end

-- Manages how the world is displayed to external packages such as 3DreamEngine and Bullet
function Environment:ManageWorldHierachy()
    table.clear(self.Objects)
    table.clear(self.Lights)

    self:ManageWorldChildren(self:GetDescendants(), Dream.mat4.getIdentity())

    return self.Objects
end

function Environment:PhysicsPostStep(Descendants)
    ---@param Child Drawable3D
    for _, Child in pairs(Descendants) do
        Child.Transform = Child:GetPhysicsTransform()
        Child.Velocity = Child:GetVelocity()
        Child.RotationalVelocity = Child:GetRotationalVelocity()
        Child:UpdateMatrix()
    end
end

function Environment:OnRemove()
    Environment.super.OnRemove(self)
    self:Clear()
    self.Camera = nil -- why????? what makes this in specific unreference the camera

    Jolt.DestroyWorld(self.PhysicsWorld)
    self.PhysicsWorld = nil

    print("Disposing of Environment object..")
end

function Environment:Present()
    for _, Object in pairs(self.Objects) do
        Object:AddTask()
    end
end

function Environment:CanStep()
    return self.StepPhysics and (not self.PausePhysics)
end

function Environment:Update(dt)
    Environment.super.Update(self, dt)

    local Descendants = self:ManageWorldHierachy()
    local StepBench = love.timer.getTime()

    if self:CanStep() then
        Profiler.Start("Step Physics")
            Jolt.StepPhysicsWorld(dt, self.CollisionSteps, self.PhysicsWorld)
        Profiler.EndStart("Step Physics - PostStep")
            self:PhysicsPostStep(Descendants)
        Profiler.End()
    end

    Runtime.Things.AddBenchmark("PhysicsTime", love.timer.getTime()-StepBench)

    if self.Camera then
        self.Camera.Viewport = self.Adornee
    end
end

return Environment