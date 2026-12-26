-- Moveable axis control
local Things = Runtime.Things
local Resources = Runtime.Resources
local RuntimeService = Runtime.Services.Service("RuntimeService") ---@class RuntimeService

---@class Audio: Thing
local Audio = Things.Extend("Thing")

function Audio:new()
    Audio.super.new(self)

    self.Resource = nil
    self.SoundData = nil ---@class love.sound
    self.SoundObject = nil ---@class love.Source

    self.KeepReference = true

    self.Playing = false
    self.DoesLoop = false
    self.Volume = 100

    self.Autoplay = false

    self.AbsoluteVolume = 1

    self.Velocity = 1
    self.Duration = 0
    self.TimePosition = 0

    self.IsSpaceRelative = false
    self.SpaceMaxDistance = 100

    self.ChannelCount = 0
    self.FilterPass = Enum.FilterPass.LowPass
    self.Effects = {}

    self.Loudness = 0

    self._EffectsConnections = {}

    self.StoppedPlaying = Signal:New("AudioStopplaying")

    RuntimeService.OnRunning:ConnectOnce(function()
        if self.Autoplay then
            self:Play()
        end
    end)
end

function Audio:DefineAPI()
    Audio.super.DefineAPI(self)

    self.Proxy.SetCategory("Sound")

    self.Proxy.Property("Resource Resource")
    self.Proxy.Property("number Duration", "number TimePosition", "number Loudness")
    self.Proxy.Property("number Volume","number Velocity", "boolean Autoplay")
    self.Proxy.Property("boolean DoesLoop","boolean IsSpaceRelative","number SpaceMaxDistance")

    self.Proxy.Group("Audio","Resource","Duration","Volume","DoesLoop", "Autoplay")
    self.Proxy.Icon("Audio")

    self.Proxy.Group("Space","IsSpaceRelative","SpaceMaxDistance")

    self.Proxy.Group("Time","Loudness","Velocity","TimePosition")

    self.Proxy.Attribute("TimePosition", "RenderType","Timer")

    self.Proxy.Attribute("Resource", "RenderExtra", "Audio")

    self.Proxy.MakeCreatable()
end

function Audio:Play()
    if self.SoundObject then
        self.SoundObject:play()
    end
end

function Audio:Rewind()
    if self.SoundObject then
        self.SoundObject:seek(0)
    end
end

function Audio:Stop()
    if self.SoundObject then
        self.SoundObject:stop()
    end
end

function Audio:Pause()
    if self.SoundObject then
        self.SoundObject:pause()
    end
end

function Audio:SetFilterPass(FilterEnum)
    self.FilterPass = FilterEnum
    if self.SoundObject then
        self.SoundObject:setFilter({ type = FilterEnum})
    end
end

function Audio:RefreshEffects()
    for i,v in pairs(self.Effects) do
        Audio:SetEffect(v)
    end
end

function Audio:RefreshSource()
    if self.SoundObject then
        self:SetDoesLoop(self.DoesLoop)
        self:SetAbsoluteVolume(self.AbsoluteVolume)
        self:SetTimePosition(0)
        self:UpdateChannelCount()
        self:SetIsSpaceRelative(self.IsSpaceRelative)
        self:SetFilterPass(self.FilterPass)
        self:RefreshEffects()
    end
end

function Audio:SetAbsoluteVolume(Absolute)
    self.AbsoluteVolume = Absolute
    self.SoundObject:setVolume(self.AbsoluteVolume)
end

function Audio:NewCalculateLoud()
    if not self.Playing or not self.SoundData then self.Loudness = 0 return end
    
    
end

function Audio:CalculateLoudness()
    if not self.Playing or not self.SoundData then self.Loudness = 0 return end

    local SampleIndex = math.floor(self.TimePosition*self.SoundData:getSampleRate()*self.SoundData:getChannelCount())
    SampleIndex = math.max(0,SampleIndex)

    local SampleValue = 0
    local Samples = self.SoundData:getSampleRate()/20

    -- taken from https://discourse.ardour.org/t/calculating-rms-in-digital-audio/109812/32
    for i = -Samples/2, Samples/2 do
        local Sample = self.SoundData:getSample(math.max(SampleIndex + i,0))

        SampleValue = SampleValue + Sample*Sample
    end

    SampleValue = 1/math.log10(math.sqrt(SampleValue/Samples) * math.sqrt(2))

    self.Loudness = math.abs(SampleValue)
end

function Audio:SetEffect(Effect)
    assert(Utils.TypeOf(Effect)=="Effect","Effect expected, got: "..Utils.TypeOf(Effect))
    self.Effects[Effect.Name] = Effect
    

    if self.SoundObject then
        local ActualName = self.UUID..Effect.Name

        print(ActualName)

        love.audio.setEffect(ActualName,Effect.LOVE)
        
        self.SoundObject:setEffect(ActualName)
        self._EffectsConnections[ActualName] = Effect._UPDATED:Connect(function() -- Might cause some trouble, make old one get disconnected first if it causes
            if self.SoundObject then
                love.audio.setEffect(ActualName,Effect.LOVE)
                self.SoundObject:setEffect(ActualName)
            end
        end)
    end
end

function Audio:RemoveEffect(Effect)
    local EffectToRemove = type(Effect)=="string" and self.Effects[Effect.Name] or Effect.Name
    local ActualName = self.UUID..EffectToRemove.Name

    if self.SoundObject then
        self.SoundObject:setEffect(ActualName,false)
    end

    self._EffectsConnections[ActualName]:Disconnect()
    self._EffectsConnections[ActualName] = nil
    self.Effects[ActualName] = nil
end

function Audio:SetResource(Identifier)
    self.SoundObject, self.Resource, self.SoundData = Resources.LoadResourceFromIdentifier(Identifier, self.UUID, "Sound")
    if (not self.SoundObject) then return end
    self:RefreshSource()
end

function Audio:SetVolume(NewVol)
    if not self.IsSpaceRelative then
        self.Volume = NewVol
        self.AbsoluteVolume = (NewVol/100)
        self:SetAbsoluteVolume(self.AbsoluteVolume)
    else
        self.Volume = NewVol
    end
end

function Audio:SetDoesLoop(DoesIt)
    self.DoesLoop = DoesIt
    
    if self.SoundObject then
        self.SoundObject:setLooping(self.DoesLoop)
    end
end

function Audio:SetTimePosition(NewTime)
    self.TimePosition = NewTime

    if self.SoundObject then
        self.SoundObject:seek(self.TimePosition)
    end
end

function Audio:UpdateChannelCount() -- This is only for internal stuff
    if self.SoundObject then
        self.ChannelCount = self.SoundObject:getChannelCount()
    end
end

function Audio:SetIsSpaceRelative(Boolean)
    self.IsSpaceRelative = Boolean

    if self.IsSpaceRelative then
        self.SpaceNode = Runtime.Nodes.Create("AudioSpacial", self)
    else
        if self.SpaceNode then
            self.SpaceNode:Destroy()
        end
        self.SpaceNode = nil
        self:SetVolume(self.Volume)
    end
end

function Audio:Update(dt)
    Audio.super.Update(dt)

    if self.SoundObject then
        local Playing = self.SoundObject:isPlaying()
        self.KeepReference = Playing

        if (not Playing) and self.Playing then
            print("Stopped")
            self.StoppedPlaying:Invoke()
        end
        
        self.Playing = Playing

        self.Duration = self.SoundObject:getDuration()

        self:SetTimePosition(self.SoundObject:tell())

        self:CalculateLoudness()

        if self.SpaceNode then
            self.SpaceNode:Render(dt)
        end
    end
end

function Audio:ResourceRemoval()
    Audio.super.ResourceRemoval(self)

    if self.SpaceNode then
        self.SpaceNode = nil
    end
    if self.SoundObject then
        self:Stop()
        self.SoundObject = nil
    end
end

function Audio:OnRemove()
    Audio.super.OnRemove(self)
    
    if self.SpaceNode then
        self.SpaceNode = nil
    end
    if self.SoundObject then
        self:Stop()
        self.SoundObject = nil
    end
end

return Audio