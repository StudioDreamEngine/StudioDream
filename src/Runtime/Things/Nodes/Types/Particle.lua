local Particle = Object:extend()

function Particle:new(Particle3D)
    self.ParticleOwner = Particle3D

    local ImageThing = Particle3D.ParticleImage or Runtime.Resources.LoadResourceFromIdentifier("Internal/Templates/ImageTemplate.png")
    self.Billboard = Runtime.Renderer.ViewportManager.CreateAdornBillboard(ImageThing,Particle3D.Transform.Position)
    self.Billboard:Update()
end

function Particle:CalculateVelocity()
    local Direction = self.ParticleOwner.Spread + Vector3.new(
        (math.random()*2-1)*self.ParticleOwner.RandomSpread.X,
        (math.random()*2-1)*self.ParticleOwner.RandomSpread.Y,
        (math.random()*2-1)*self.ParticleOwner.RandomSpread.Z
    )

    self.Velocity = Direction:Unit() * self.ParticleOwner.Speed
    self.RotationalVelocity = (math.random()*2-1)*self.ParticleOwner.RotationRandom
end

function Particle:Init()
    self.CreationTick = self.ParticleOwner:GetTickScaled()

    self:CalculateVelocity()
    table.insert(self.ParticleOwner.Particles,self)
end

function Particle:SetTransform(Transform,Rotation) -- make actual suport transform cus we will have other options of particles angles 
    self.Billboard.Position = Transform.Position
    self.Billboard.Rotation = Rotation
end

function Particle:Destroy(doesRemove)
    if not doesRemove then
        table.remove(self.ParticleOwner.Particles,table.find(self.ParticleOwner.Particles,self))
    end
    self.ParticleOwner = nil
    self.Billboard:Destroy()
    table.clear(self)
    self = nil
end

function Particle:Overtime(Tick,Time)
    return Tick-self.CreationTick >= Time
end

function Particle:Update()
    self.Billboard:Update()
end

return Particle