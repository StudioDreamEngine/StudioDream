local Things = Runtime.Things

---@class Particle3D: Transformable3D
local Particle3D = Things.Extend("Transformable3D")

function Particle3D:new()
    Particle3D.super.new(self)

    self.Speed = 10
    self.LifeTime = 2
    self.Rate = 10
    self.Particles = {}

    self.Spread = Vector3.new(0,2,0)
    self.RandomSpread = Vector3.new(1,1,1)
    self.Gravity = Vector3.new(0,-10,0)

    self.InitialRotation = 0
    self.RotationRandom = 10

    self.CreationTick = os.clock()
    self.ParticleTick = os.clock()

    self.Elapsed = 0

    self.UpdateOlderParticles = false

    self.Active = true
    self.DeltaTime = 0

    self.TimeScale = 1

    if Runtime.GetMode() == "Studio" or Runtime.GetMode() == "StudioOld" then
        local LightImage = Runtime.Resources.LoadResourceFromIdentifier("Internal/Particle.png")
        self.BillboardAdorn = Runtime.Renderer.ViewportManager.CreateAdornBillboard(LightImage)
        --self.BillboardAdorn.RenderType = "Y-Mode"
    end
end

function Particle3D:DefineAPI()
    Particle3D.super.DefineAPI(self)

    self.Proxy.Icon("Particle3D")

    self.Proxy.Property("Vector3 Spread","Vector3 RandomSpread","Vector3 Gravity","boolean Active","Resource Resource","number TimeScale","number Rate","boolean UpdateOlderParticles")
    self.Proxy.Property("number InitialRotation","number RotationRandom")
    self.Proxy.Group("Particle", "Spread","RandomSpread","Gravity","Resource","TimeScale","Rate","InitialRotation","RotationRandom")
    self.Proxy.Group("Transform","Active","UpdateOlderParticles")

    self.Proxy.TypeDef("Spread <table: Vector3>","Gravity <table: Vector3>","RandomSpread <table: Vector3>")
    self.Proxy.TypeDef("Active <boolean>","TimeScale <boolean>","Rate <number>","UpdateOlderParticles <boolean>")

    self.Proxy.MakeCreatable()
end

function Particle3D:Emit(Number)
    for i=1,Number do
        self:createParticle()
    end
end

function Particle3D:createParticle()
    local Particled = Runtime.Nodes.Create("Particle",self)
    Particled:Init()
    return Particled
end

function Particle3D:UpdateVelocity()
    if not self.UpdateOlderParticles then return end

    for i,v in pairs(self.Particles) do
        v:CalculateVelocity()
    end
end

function Particle3D:UpdateResource()
    for i,v in pairs(self.Particles) do
        v.Billboard:ChangeImage(self.ParticleImage)
    end
end

function Particle3D:SetSpeed(Number)
    self.Speed = Vec
    self:UpdateVelocity()
end

function Particle3D:SetRandomSpread(Vec)
    self.RandomSpread = Vec
    self:UpdateVelocity()
end

function Particle3D:SetSpread(Vec)
    self.Spread = Vec
    self:UpdateVelocity()
end

function Particle3D:UpdateParticles(dt)
    for i,v in pairs(self.Particles) do
        if not v:Overtime(self:GetTickScaled(),self.LifeTime) then
            v.Velocity = v.Velocity + self.Gravity * dt
            v:SetTransform(Transform3D.FromPosition(v.Billboard.Position+v.Velocity*dt),self.InitialRotation+v.RotationalVelocity*self.Elapsed)
            v:Update()
        else
            v:Destroy()
        end
    end
end

function Particle3D:SetTransform(NewTransform)
    Particle3D.super.SetTransform(self,NewTransform)

    local Pos = NewTransform.Position

    if self.BillboardAdorn then
        self.BillboardAdorn.Position = Pos
    end
end

function Particle3D:SetResource(Identifier)
    self.ParticleImage, self.Resource = Runtime.Resources.LoadResourceFromIdentifier(Identifier, self.UUID, "Image")
    if (not self.ParticleImage) then return end

    self:UpdateResource()
end

function Particle3D:ActiveParticles()
    return #self.Particles
end

function Particle3D:Clear()
    for i,v in pairs(self.Particles) do
        v:Destroy(true)
    end
    table.clear(self.Particles)
end

function Particle3D:OnRemove()
    Particle3D.super.OnRemove(self)

    self.Active = false
    self:Clear()

    if self.BillboardAdorn then
        self.BillboardAdorn:Destroy()
    end
end

function Particle3D:SetTimeScale(Number)
    local Old = self.TimeScale
    self.TimeScale = Number

    if Old == 0 then return end

    for i,v in pairs(self.Particles) do
        v.CreationTick = (v.CreationTick/Old)*self.TimeScale
    end
    self.ParticleTick = (self.ParticleTick/Old)*self.TimeScale
end

function Particle3D:GetTickScaled()
    local Original = os.clock()
    return Original*self.TimeScale
end

function Particle3D:Update(dt)
    Particle3D.super.Update(self, dt)

    self.DeltaTime = self.TimeScale * dt
    self.Elapsed += self.DeltaTime

    self:UpdateParticles(self.DeltaTime)

    if self:GetTickScaled()-self.ParticleTick >= 1 and self.Active then
        self.ParticleTick = self:GetTickScaled()
        self:Emit(self.Rate)
    end

    if self.BillboardAdorn then
        self.BillboardAdorn:Update()
    end
end

return Particle3D