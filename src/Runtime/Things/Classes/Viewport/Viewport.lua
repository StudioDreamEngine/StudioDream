---@diagnostic disable: param-type-mismatch, need-check-nil
local Things = Runtime.Things
local Renderer = Runtime.Renderer
local Resources = Runtime.Resources

-- using @module here gives the lua language server a base type to use!
---@class Viewport: Square
local Viewport = Things.Extend("Square")

function Viewport:new()
    self.BufferIdentifier = nil

    Viewport.super.new(self)

    self.RenderContainer = nil -- idk what to name this

    self.UseMSAA = true
    self.UseMat = false
    self.UseBuffer = false
    self.FilterType = Enum.FilterType.Linear

    self:CreateNew()

    self.DisplayList = {}
    self.TotalLayers = 0
    self.Scale = 1

    self.Backing = nil -- use a seperate viewport for backing, this viewport will simply just be rendered again BELOW everything else

    self.BackgroundTransparency = 1
    self.ForegroundColor = Color.new(1,1,1)
end

function Viewport:DefineAPI()
    Viewport.super.DefineAPI(self)

    self.Proxy.MakeNotCreatable()
    
    self.Proxy.SetCategory("Viewport")
    self.Proxy.Icon("Viewport")

    self.Proxy.Property("Thing RenderContainer", "Enum.FilterType FilterType", "number Scale", "boolean UseMSAA", "Buffer BufferIdentifier", "boolean UseBuffer")
    self.Proxy.Group("Viewport", "RenderContainer", "FilterType", "Scale", "UseMSAA", "UseBuffer")

    self.Proxy.Describe("Renders its contents independently")
end

function Viewport:IsViewport()
    return true
end

function Viewport:GetCanvas(Buffer)
    return {Buffer and self.BufferCanvas or self.ViewportCanvas, depthstencil=self.StencilCanvas}
end

function Viewport:SetUseBuffer(UseBuffer)
    self.UseBuffer = UseBuffer

    if UseBuffer then
        self:SetBufferIdentifier()
    end
end

function Viewport:SetBufferIdentifier(NewBufferIdentifier)
    if self.BufferIdentifier then
        Resources.UnregisterIdentifier(self.BufferIdentifier)
        self.BufferIdentifier = nil
    end

    self.BufferIdentifier = Resources.CreateBuffer(nil, NewBufferIdentifier).ID
    self:CreateNew()
end

function Viewport:Draw()
    love.graphics.scale(self.Scale)
    Viewport.super.Draw(self)

    self:SetColor("Foreground", "Color")

    if (not self.IsBacking) then
        Renderer.ViewportManager.RenderCanvas(self)
    end

    if FLAGS.DebugDraw then
        Runtime.Backend2D.DebugLabel(self.MousePosition, self:GetPath())
    end
end

-- Send a child to the display list
function Viewport:SendChild(Child)
    table.insert(self.DisplayList, Child)
end

function Viewport:SetFilterType(New)
    self.FilterType = New
    self:CreateNew()
end

function Viewport:SetBacking(BackingViewport)
    if self.Backing then
        self.Backing.IsBacking = false
    end

    if BackingViewport then
        BackingViewport.IsBacking = true
        self.Backing = BackingViewport
    end
end

function Viewport:CreateNew()
    if Runtime.Server then return end

    if self.ViewportCanvas then
        self.ViewportCanvas:release()
        self.StencilCanvas:release()
    end

    if self.MatCanvas then
        self.MatCanvas:release()
    end

    if self.BufferCanvas then
        self.BufferCanvas:release()
        self.BufferCanvas = nil
    end

    self.ViewportCanvas, self.BufferCanvas, self.StencilCanvas, self.MatCanvas = Renderer.ViewportManager.CreateViewport(self, self.AbsoluteSize, {
        MSAA = self.UseMSAA, 
        Buffer = self.UseBuffer,
        Mat = self.UseMat
    })
    self.ViewportCanvas:setFilter(self.FilterType, self.FilterType)

    -- Update buffer
    if not Resources.IdentifierExists(self.BufferIdentifier) then
        self.BufferIdentifier = nil
        return -- RETURNS!!
    end -- Was probably cleared on project reload, ignore it

    Resources.ChangeBuffer(self.BufferIdentifier, self.BufferCanvas)
end

function Viewport:SetScale(New)
    self.Scale = New

    self:UpdateTransforms()
end

function Viewport:GetAbsolutePosition()
    local Position = Viewport.super.GetAbsolutePosition(self)

    -- VIEWPORT WINDOW HACK: Makes the viewport position (for mouse clicks) start off negative
    if self.IsWindow then
        self.ViewportPosition = self.Position.Offset
    end

    return Position
end

function Viewport:UpdateTransforms()
    Viewport.super.UpdateTransforms(self)

    self.AbsolutePivot = self.AbsolutePivot * self.Scale
    self.AbsolutePosition = self:GetAbsolutePosition()
end

function Viewport:OnRemove()
    Viewport.super.OnRemove(self)

    if self.ViewportCanvas then
        self.ViewportCanvas:release()
        self.StencilCanvas:release()
    end

    if self.BufferCanvas then
        self.BufferCanvas:release()
    end

    if self.RenderContainer and self.RenderContainer.Adornee then
        printVerbose("RenderContainer "..self.RenderContainer:GetPath().." still has unreferenced viewport as adornee!!")
    end

    Renderer.ViewportManager.UnregisterViewport(self)
    self:SetBacking()

    if self.BufferIdentifier then 
        Resources.UnregisterIdentifier(self.BufferIdentifier)
    end

    table.clear(self.DisplayList)
    self.RenderContainer = nil
end

---@param NewFolder Thing
function Viewport:SetRenderContainer(NewFolder)
    if NewFolder and NewFolder:IsA("ViewportContainer") then
        if (not NewFolder.Adornee) then
            NewFolder.Adornee = self
        else
            warn("Adornee of ViewportContainer ("..NewFolder.Name..") was not automatically set, as it already has an adornee. \nSet it to nil before configuring a new one.")
        end
    
        self.RenderContainer = NewFolder
        self:InvalidateRendering()
    else
        self.RenderContainer = nil
    end
end

function Viewport:SetUseMSAA(Value)
    self.UseMSAA = Value
    Viewport:CreateNew()
end

function Viewport:GetTarget()
    return self.RenderContainer or self
end

function Viewport:SetAbsoluteSize(New)
    if New:Magnitude() < 10 then New = Vector2.new(10,10) end
    Viewport.super.SetAbsoluteSize(self, New)

    --printVerbose("Queued viewport update for: "..self.Name)
    self:CreateNew()
end

function Viewport:Update(dt)
    Viewport.super.Update(self,dt)

    if self.UseBuffer then -- Stupid hack because you cant render a texture to itself
        Runtime.Backend2D.CanvasCall(self.BufferCanvas, function()
            Runtime.Backend2D.RenderCanvas(self.ViewportCanvas)
        end)
    end
end

return Viewport