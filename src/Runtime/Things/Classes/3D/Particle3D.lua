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

    self.CreationTick = os.clock()
    self.ParticleTick = os.clock()

    self.Active = true
    self.DeltaTime = 0

    self.TimeScale = 1

    if Runtime.GetMode() == "Studio" then
        local LightImage = Runtime.Resources.LoadResourceFromIdentifier("Internal/Particle.png")
        self.BillboardAdorn = Runtime.Renderer.ViewportManager.CreateAdornBillboard(LightImage)
    end
end

function Particle3D:DefineAPI()
    Particle3D.super.DefineAPI(self)

    self.Proxy.Icon("Particle3D")

    self.Proxy.Property("Vector3 Spread","Vector3 RandomSpread","Vector3 Gravity","boolean Active","Resource Resource","number TimeScale","number Rate")
    self.Proxy.Group("Particle", "Spread","RandomSpread","Gravity","Resource","TimeScale","Rate")
    self.Proxy.Group("Transform","Active")

    self.Proxy.TypeDef("Spread <table: Vector3>","Gravity <table: Vector3>","RandomSpread <table: Vector3>")
    self.Proxy.TypeDef("Active <boolean>","TimeScale <boolean>","Rate <number>")

    self.Proxy.MakeCreatable()
end

function Particle3D:Emit(Number)
    for i=1,Number do
        love.timer.sleep(0.0000001)
        self:createParticle()
    end
end

function Particle3D:createParticle()
    local Particle = {}

    local SelfParticle3D = self
    local ImageThing = self.ParticleImage or Runtime.Resources.LoadResourceFromIdentifier("Assets/Templates/ImageTemplate.png")
    Particle.Billboard = Runtime.Renderer.ViewportManager.CreateAdornBillboard(ImageThing,self.Transform.Position)
    Particle.CreationTick = self:GetTickScaled()
    Particle.Billboard:Update()

    function Particle:CalculateVelocity()
        local Direction = SelfParticle3D.Spread + Vector3.new(
            (math.random()*2-1)*SelfParticle3D.RandomSpread.X,
            (math.random()*2-1)*SelfParticle3D.RandomSpread.Y,
            (math.random()*2-1)*SelfParticle3D.RandomSpread.Z
        )

        Particle.Velocity = Direction:Unit() * SelfParticle3D.Speed
    end

    function Particle:SetTransform(Transform) -- make actual suport transform cus we will have other options of particles angles 
        Particle.Billboard.Position = Transform.Position
    end

    function Particle:Destroy(doesRemove)
        if not doesRemove then
            table.remove(SelfParticle3D.Particles,table.find(SelfParticle3D.Particles,Particle))
        end
        SelfParticle3D = nil
        Particle.Billboard:Destroy()
        table.clear(Particle)
        Particle = nil
    end

    function Particle:Overtime(Tick,Time)
        return Tick-Particle.CreationTick >= Time
    end

    function Particle:Update()
        Particle.Billboard:Update()
    end

    Particle:CalculateVelocity()
    table.insert(SelfParticle3D.Particles,Particle)

    return Particle
end

function Particle3D:UpdateResources()
    for i,v in pairs(self.Particles) do
        v:CalculateVelocity()
        v.Billboard:ChangeImage(self.ParticleImage)
    end
end

function Particle3D:SetSpeed(Number)
    self.Speed = Vec
    self:UpdateResources()
end

function Particle3D:SetRandomSpread(Vec)
    self.RandomSpread = Vec
    self:UpdateResources()
end

function Particle3D:SetSpread(Vec)
    self.Spread = Vec
    self:UpdateResources()
end

function Particle3D:UpdateParticles(dt)
    for i,v in pairs(self.Particles) do
        if not v:Overtime(self:GetTickScaled(),self.LifeTime) then
            v.Velocity = v.Velocity + self.Gravity * dt
            v:SetTransform(Transform3D.FromPosition(v.Billboard.Position+v.Velocity*dt))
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

    self:UpdateResources()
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