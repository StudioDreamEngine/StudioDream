local Things = Runtime.Things

-- using @module here gives the lua language server a base type to use!
---@class BaseGui: Thing
local BaseGui = Things.Extend("Thing")

---@param ParentIn? BaseGui
function BaseGui:GetOffsetPosition(ParentIn)
    local PositionProp = self:GetProperty("Position")
    local Position = PositionProp.Offset

    local ParentRect = ParentIn and ParentIn:GetParentRect() or self:GetParentRect()

    if ParentRect then
        Position = Position + (PositionProp.Scale * ParentRect.Size)

        if self.Parent:IsA("BaseGui") and self.Parent:IsRotated() then
            local ParentPivot = self.Parent.AbsolutePivot or Vector2.zero

            Position = self.Parent:GetRotatedOffset(Position + ParentPivot) - ParentPivot
        end
    end

    return Position
end

function BaseGui:IsRotated()
    return math.abs(self.AbsoluteRotation) > 0
end

function BaseGui:GetAbsoluteRotation()
    local Parent = self:GetParentElement()

    return math.rad(self.Rotation) + (Parent and Parent.AbsoluteRotation or 0)
end

function BaseGui:GetAbsolutePosition()
    local ParentRect = self:GetParentRect(true)

    local Position = self:GetOffsetPosition()
    local Display = self.DisplayUI ---@class Viewport2D
    
    if ParentRect then
        Position = Position + ParentRect.Origin
    end

    self.DontDraw = false

    -- Handle stuff that should only be handled if we actually have a DisplayUI
    if Display and Display:IsA("Viewport2D") then
        if self.MouseLocked then
            Position = Display.MousePosition + self.LockOrigin
        end

        local YPos = Position.Y + self.AbsoluteSize.Y
        self.DontDraw = (Position.Y > Display.AbsoluteSize.Y) or (YPos < 0)

        self.ViewportPosition = Position + self.AbsolutePivot + Display.ViewportPosition
    end

    return Position
end

function BaseGui:IsViewport()
    return false
end

function BaseGui:IsAlwaysOnTop()
    return self.MouseLocked
end

function BaseGui:GetContentSize()
    local Size = Vector2.zero

    for _, v in pairs(self:GetInterfaceChildren()) do
        -- the negative layer check is an ABSOLUTELY nasty hack and really shouldnt be here, but im too lazy - bloctans
        if (not v.IgnoreOverrides) and v.Visible then
            local PositionProp = v:GetProperty("Position")
            local AbsoluteEnd = PositionProp.Offset + v.AbsoluteSize

            -- Cant use elseif's here - we need to be able to check both axises
            if AbsoluteEnd.X > Size.X then Size = Vector2.new(AbsoluteEnd.X, Size.Y) end
            if AbsoluteEnd.Y > Size.Y then Size = Vector2.new(Size.X, AbsoluteEnd.Y) end
        end
    end

    return Size
end

--[[function BaseGui:GetContentSizeByAdd()
    local ResultSize = Vector2.zero
    print(#self:GetChildren())

    for _,v in pairs(self:GetChildren()) do
        if v.AbsoluteSize~=nil and (v.IgnoreOverrides ~= true) then
            --print(v.AbsoluteSize)
            ResultSize = ResultSize + v.AbsoluteSize
        end
    end
    
    return ResultSize
end]]

function BaseGui:GetAbsoluteSize()
    local Size = self:GetProperty("Size")

    local AbsoluteSize = Size.Offset
    local ParentRect = self:GetParentRect()

    if ParentRect and Size:HasScale() then -- Only do this if we found a parent element
        local Scale = (ParentRect.Size * Size.Scale)

        Profiler.Start("Calculate SquareAxis")
        if self.SquareAxis then
            -- Definitions
            local Opposing = (self.SquareAxis == "X") and "Y" or "X"
            local SquareBy = (self.SquareAxis == "X") and Vector2.xAxis or Vector2.yAxis

            local Aspect = Size.Scale[Opposing] / Size.Scale[self.SquareAxis] -- Get aspect ratio
            Aspect = SquareBy + (Aspect * (Vector2.one - SquareBy)) -- Calculate scale of the opposing axis

            Scale = ((Vector2.one * Scale[self.SquareAxis]) * Aspect) -- Apply aspect to AbsoluteSize
        end
        Profiler.End()
    
        AbsoluteSize = AbsoluteSize + Scale
    end

    if self.AutomaticSize then
        local ContentSize = self:GetContentSize()

        local Opposing = (self.AutomaticSize == Enum.AutomaticSize.X) and Vector2.yAxis or Vector2.xAxis
        local Result = (ContentSize * self.AutomaticSize) + (AbsoluteSize * Opposing)

        AbsoluteSize = Result
    end

    return AbsoluteSize
end

--[[
    its trignometry time!!!!!!!
    math is scary
]]
function BaseGui:GetRotatedBounds()
    return self:GetRotatedOffset(self.AbsoluteSize)
end

function BaseGui:GetRotatedOffset(Offset)
    if self.AbsoluteRotation == 0 then return Offset end

    local sin = math.sin(self.AbsoluteRotation) -- sin(0) == 0
    local cos = math.cos(self.AbsoluteRotation) -- cos(0) == 1

    return Vector2.new(
        (Offset.Y * sin) + (Offset.X * cos),
        (Offset.Y * cos) - (Offset.X * sin)
    )  
end

-- Return the object, or the Container
function BaseGui:GetUIObject(Object, Viewport, DontResolve)
    if Object:IsA("ViewportContainer") then
        return DontResolve and Object or Object.Adornee
    elseif Object:IsA(Viewport and "Viewport" or "BaseGui") then
        return Object
    end
end

function BaseGui:GetDisplays()
    local Displays = {}
    local Current = self

    while true do
        local Display = Current:GetDisplayUI()

        if Display then
            table.insert(Displays, Display)

            Current = Display
        else
            break
        end
    end

    return
end

-- Find the parent element rendering this object, not really needed
function BaseGui:GetParentElement()
    if (not self.Parent) then return end

    return self:GetUIObject(self.Parent)
end

function BaseGui:GetParentRect(SameDisplay)
    local ParentElement = self:GetParentElement() ---@class BaseGui

    if ParentElement then
        -- If its a scroll container, we need its parentrect object to be able to offset the object itself
        if ParentElement:IsA("ScrollContainer") then 
            SameDisplay = false 
        end

        -- Instead of going up the heierarchy and checking for the display, 
        -- we just check if the parent element is a Viewport. Because if it is, then its 100% displaying to something else
        if SameDisplay and ParentElement:IsViewport() then
            return
        end

        return ParentElement:GetProperty("ChildRect")
    end
end

-- Find the parent Viewport2D rendering this object
-- TODO: Viewport2D should provide this directly to the object when the display list is created
function BaseGui:GetDisplayUI(DontResolve)
    return self:GetParentCallback(function(Object)
        return self:GetUIObject(Object, true, DontResolve)
    end)
end

function BaseGui:Draw()
    error("BaseGui:Draw() is virtual and should not be called directly (from: "..self.Name..")")
end

function BaseGui:SetColor(ColorMode, Multiplier)
    local TransparencyValue = (1 - self[ColorMode.."Transparency"]) * (1-self.Transparency)
    Runtime.Backend2D.SetColor(self[ColorMode.."Color"] * (Multiplier and self[Multiplier.."Multiplier"] or 1), TransparencyValue)
end

function BaseGui:new() 
    BaseGui.super.new(self)

    self.Size = Pivot2D.FromOffset(50, 50)
    self.Position = Pivot2D.FromOffset(0, 0)
    self.Pivot = Vector2.zero -- TODO: Add functionality
    self.Rotation = 0

    self.Layer = 0

    self.PropagatedChange = Signal:New("PropagatedChange") -- Invoked when visbility or size are changed
    self.PostTransform = Signal:New("PostTransform") -- Invoked when transforms are updated

    self.AutomaticSize = nil
    self.SquareAxis = nil

    self.BlendMode = Enum.BlendingMode.Normal

    self.Active = true

    self.AbsoluteLayer = 0
    self.ListOrder = 0

    --[[
        ChildRect is the rect object used when calculating a child objects position or size, 
        when its not being used in the normal way, its meant to allow an object (like a scrolling container) to
        change the behavior of how objects are positioned or sized

        a bit of a HACK, but it works
    ]]
    self.ChildRect = Rect.new(Vector2.zero, Vector2.zero)

    -- Utility variables for implementing draggable ui objects
    self.MouseLocked = false -- I didnt wanna implement this as a thing in explorer
    self.LockOrigin = Vector2.zero

    self.DontDraw = false

    self.ColorMultiplier = 1
    self.ClipsChildren = true

    self.DisplayUI = nil ---@class Viewport2D

    self.BackgroundColor = Color.new(1)
    self.BackgroundTransparency = 0

    -- Used for stuff like text
    self.ForegroundTransparency = 0
    self.ForegroundColor = Color.new(0)

    self.Transparency = 0

    self.ViewportPosition = Vector2.one
    
    self.AbsolutePosition = Vector2.zero
    self.AbsoluteRotation = 0
    self.AbsolutePivot = Vector2.zero
    self.AbsoluteSize = Vector2.one

    self.RotationPivot = Vector2.zero
    self.CenterRotation = false

    self.Dropshadow = false

    self.Visible = true
    self.TruelyVisible = true

    self.InvalidatedFrom = {}

    self.WasInvalidated = false
    self.EverInvalidated = false

   -- self.AlreadyCompletedAutoSize = false

   self.IgnoreOverrides = false
end

function BaseGui:DefineAPI()
    BaseGui.super.DefineAPI(self)

    self.Proxy.SetCategory("UI")

    self.Proxy.Property("Pivot2D Size", "Pivot2D Position", "number Layer", "Vector2 Pivot", "Enum.SquareAxis SquareAxis", "number ListOrder", "boolean Visible","number Rotation")
    self.Proxy.Property("number ColorMultiplier", "Color BackgroundColor", "Color ForegroundColor", "number BackgroundTransparency", "number ForegroundTransparency")
    self.Proxy.Property("Enum.AutomaticSize AutomaticSize","boolean IgnoreOverrides", "Enum.BlendingMode BlendMode")
    self.Proxy.PropertyAccess("Vector2 AbsolutePosition", "Vector2 AbsoluteSize")

    self.Proxy.Group("Transform", "Size", "Position", "Pivot", "SquareAxis",  "AutomaticSize", "Rotation","AbsolutePosition","AbsoluteSize")
    self.Proxy.Group("Layout", "Visible",  "Layer", "ListOrder", "IgnoreOverrides")
    self.Proxy.Group("Color", "ColorMultiplier", "BlendMode", "BackgroundColor", "ForegroundColor", "ForegroundTransparency", "BackgroundTransparency")

    self.Proxy.TypeDef("Size <table: Pivot2D>", "Position <table: Pivot2D>", "Pivot <table: Vector2>", "SquareAxis <string: Enum SquareAxis>")
    self.Proxy.TypeDef("BackgroundColor <table: Color>", "ForegroundColor <table: Color>", "AutomaticSize <table: Enum AutomaticSize>", "BlendingMode <string: Enum BlendingMode>")

    self.Proxy.Info({
        OverrideUpdator = function()
            self:ProcessInvalidation(self)
            self:InvalidateAutomaticSize()
        end
    })
end

function BaseGui:IsVisible()
    if (not self.Visible) then return false end

    local Visible = true

    --Profiler.Start("IsVisible")
    self:GetParentCallback(function(Parent)
        if Parent:IsA("BaseGui") and (not Parent.Visible) then
            Visible = false
        end
    end)
    --Profiler.End()

    return self.Visible and Visible
end

function BaseGui:SetLayer(Layer)
    self.Layer = Layer

    if self.Parent then
        self.Parent:UpdateInterfaceChildren()
    end
end

function BaseGui:HasStencil()
    return self.DisplayUI and self.DisplayUI.StencilCanvas
end

--[[function BaseGui:IsActive()
    --local Active = true

    --Profiler.Start("IsActive Check")
    --self:GetParentCallback(function(Parent)
    --    if Parent:IsA("BaseGui") and (not Parent.Active) then
    --        Active = false
    --    end
    --end)
    --Profiler.End()

    return self.Active --and Active -- for now
end]]

function BaseGui:SetMouseLocked(NewLocked)
    local Display = self:GetDisplayUI(true) ---@class Viewport2D
    if (not Display) then return end

    if NewLocked then
        self.LockOrigin = self.AbsolutePosition - Display.MousePosition
    end

    self.MouseLocked = NewLocked
    self:InvalidateRendering()
end

function BaseGui:SetBackgroundColor(NewColor)
    local ToChange = NewColor or Color.new(1)

    self.BackgroundColor = NewColor
end

function BaseGui:SetForegroundColor(NewColor)
    local ToChange = NewColor or Color.new(1)

    self.ForegroundColor = ToChange
end

function BaseGui:SetForegroundTransparency(NewColor)
    local ToChange = NewColor or 1

    self.ForegroundTransparency = ToChange
end

-- Draw an object, and apply its rotation, pivot and color
function BaseGui:DrawStyle()
    if (not self.EverInvalidated) then return end -- We wait for the first invalidation before rendering the element
    if (self.DontDraw) then return end

    love.graphics.rotate(-self.AbsoluteRotation)
    love.graphics.translate(self.AbsolutePivot.X,self.AbsolutePivot.Y)

    love.graphics.pushAll()
    love.graphics.setBlendMode(self.BlendMode)
    --love.graphics.translate(self.RotationPivot.X,self.RotationPivot.Y)

    self:SetColor("Background", "Color")
    
    Runtime.Backend2D.ShaderCall(function(Shader)
        if self.Gradient then
            Shader:sendColor("gradient.colors", self.Gradient:GetColors())
            Shader:send("gradient.time", self.Gradient:GetTimes())
            Shader:send("gradient_length", self.Gradient:GetKeyLength())
            Shader:send("rotation", self.Gradient.Rotation)
        end
        
        self:Draw()
        Shader:send("gradient_length", 0)
    end, Runtime.Backend2D.InterfaceShader)

    love.graphics.pop()

    if FLAGS.DebugDraw then
        love.graphics.setLineWidth(1)

        --Runtime.Backend2D.SetColor(Color.new(1,0,0))
        --love.graphics.rectangle("line", 0, 0, self.AbsoluteSize.X, self.AbsoluteSize.Y)

        Runtime.Backend2D.SetColor(Color.new(0,1,0))
        love.graphics.rectangle("line",0,0,self:GetContentSize().X, self:GetContentSize().Y)

        --love.graphics.setFont(DebugFont)
        --love.graphics.print(Runtime.Renderer.ViewportManager.GetRendered(), 0, 0)
    end

    --Runtime.Backend2D.SetColor(Color.new(1))
end

function BaseGui:UpdateTransforms()
    --local Success, Message = xpcall(function()
    Profiler.Start("BaseGui - Process UpdateTransforms")
    self.AbsoluteRotation = self:GetAbsoluteRotation()

    local Size = self:GetProperty("Size")
    local ShouldScale = Size:HasScale() or self.AutomaticSize

    local NewSize = ShouldScale and self:GetAbsoluteSize() or Size.Offset

    if (not NewSize:Is(self.AbsoluteSize)) then
        self:SetAbsoluteSize(NewSize)

        self.PropagatedChange:Invoke("AbsoluteSize", NewSize)
    end

    self.AbsolutePivot = -(self.Pivot * self.AbsoluteSize)

    --[[if self.CenterRotation then
        self.RotationPivot = -(self.AbsoluteSize/2)
    else
        self.RotationPivot = self.AbsolutePivot
    end]]

    self.AbsolutePosition = self:GetAbsolutePosition() --+ (self.AbsolutePivot - self.RotationPivot)
    self.ChildRect = Rect.new(self.AbsolutePosition + self.AbsolutePivot, self.AbsoluteSize)

    self.PostTransform:Invoke()

    Profiler.End()
    --[[end, function(Message)
        error("Failed to update transforms for "..self:GetPath()..", "..Message)
    end)

    if (not Success) then
        Profiler.End()
    end]]
end

function BaseGui:InvalidateAutomaticSize()
    --Profiler.Start("Invalidate - Automatic Size")
    --[[if self.Parent and self.Parent.AutomaticSize then
        self.Parent:ProcessInvalidation()
        self.Parent:InvalidateAutomaticSize()
    end]]
    --Profiler.End()
end

-- Same as ProcessInvalidation, Except it doesnt Update WasInvalidated, and doesnt propagate, used for handling AutomaticSize changes
function BaseGui:ProcessInvalidations()
    --Profiler.Start("BaseGui - Process Invalidation")
    local NewVisible = self:IsVisible()

    if self.TruelyVisible ~= NewVisible then
        self.TruelyVisible = NewVisible
        self.PropagatedChange:Invoke("Visible", self.TruelyVisible)
    end

    if self.TruelyVisible then
        self:UpdateTransforms()
    end

    Runtime.Things.LogInvalidation()

    --Profiler.End()
end

-- Process the invalidation for an object
function BaseGui:ProcessInvalidation(Origin)
    --if (not self:InTree()) then return end -- Hacky fix
    if (not self.Parent) then return end

    --self.DisplayUI = self:GetDisplayUI()

    --print("Invalidating from "..Origin.Name)
    self:ProcessInvalidations()
    
    self.EverInvalidated = true
    self.WasInvalidated = false

    -- We cant simply mark invalidation, if we did then invalidation would be frame-dependent, which is bad!
    --Profiler.Start("BaseGui - Invalidate Children")
    for _, v in pairs(self:GetChildren()) do
        if v:IsA("BaseGui") then
            v:ProcessInvalidation(Origin)
        end
    end
    --Profiler.End()
end

-- TODO: Also be able to store causes of invalidation within a frame
function BaseGui:InvalidateRendering()
    if not self.EverInvalidated then return end

    self.WasInvalidated = true
end

function BaseGui:SetParent(NewParent)
    local CouldParent, Reason = BaseGui.super.SetParent(self, NewParent)

    self.DisplayUI = self:GetDisplayUI()
    --self:InvalidateRendering()
    self:ProcessInvalidation(self)
    --self:InvalidateAutomaticSize()

    return CouldParent, Reason
end

function BaseGui:SetVisible(NewVisiblity)
    self.Visible = NewVisiblity
    self:InvalidateRendering()
end

-- Because mikl i guess
function BaseGui:SetCenterRotation(Toggle)
    self.CenterRotation = Toggle
    self:InvalidateRendering()
end

-- Shouldnt trigger invalidation imo, but its the easiest way to implement it
function BaseGui:SetActive(New)
    self.Active = New
end

function BaseGui:SetPosition(New)
    if self.Position:Is(New) then return end

    self.Position = New
    self:InvalidateRendering()
end

function BaseGui:SetPivot(New)
    self.Pivot = New
    self:InvalidateRendering()
end

function BaseGui:SetRotation(New)
    self.Rotation = New or 0
    self:InvalidateRendering()
end

---@param New Pivot2D
function BaseGui:SetSize(New)
    if self.Size:Is(New) then return end

    self.Size = New
    self:InvalidateRendering()
end

function BaseGui:SetAbsoluteSize(NewSize)
    self.AbsoluteSize = NewSize
end

function BaseGui:Invalidate(dt)
    if self.WasInvalidated or self.MouseLocked then
        self:ProcessInvalidation(self)
        self:InvalidateAutomaticSize()
    end
end

return BaseGui