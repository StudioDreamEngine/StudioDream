local Things = Runtime.Things
local Renderer = Runtime.Renderer
local ViewportManager = Renderer.ViewportManager

---@class Viewport2D: Viewport
local Viewport2D = Things.Extend("Viewport")

function Viewport2D:new()
    Viewport2D.super.new(self)

    self.MousePosition = Vector2.zero

    self.TopLayer = {}
    self.Hovering = nil
    self.RenderClient = nil

    self.UseMat = true

    self.CurrentOrder = 0
end

function Viewport2D:DefineAPI()
    Viewport2D.super.DefineAPI(self)

    self.Proxy.Property("Thing RenderContainer")
    self.Proxy.Icon("Viewport_2D")
    self.Proxy.MakeCreatable()
end

local function SortFunc(a,b) return a.Layer < b.Layer end

function Viewport2D:SendChild(Child)
    self.CurrentOrder = self.CurrentOrder + 1
    Child.AbsoluteLayer = self.AbsoluteLayer + self.CurrentOrder

    if Child:IsViewport() then
        self.CurrentOrder = self.CurrentOrder + Child.TotalLayers
    end

    Child.DisplayUI = self

    -- Check if the viewport has given a request to update the transforms
    Viewport2D.super.SendChild(self, Child)
end

function Viewport2D:SetupImmediateMode(ImmediateFunction)
    self.RenderClient = Renderer.Server.CreateClient(self, ImmediateFunction)
end

-- Submit the children of an thing and the thing itself to the display list
-- Initial: If the container is a viewport or not
function Viewport2D:SubmitContainerChildren(Container, Initial)
    --[[
        We need to sort every child based on their layer before submitting anything
        This is not much of a HACK, but it's a clever way of doing z-indexing with the way rendering is setup
        
        - Bloctans
    ]]
    local InterfaceChildren = Container:GetInterfaceChildren()
    table.sort(InterfaceChildren, SortFunc)

    local RenderBehind, RenderAbove = {}, {}

    if Initial or (not Container:IsViewport()) then
        for _, Child in pairs(InterfaceChildren) do
            if Child:IsAlwaysOnTop() then
                table.insert(self.TopLayer, Child)
            elseif Child.TruelyVisible then
                table.insert((Child.Layer < 0) and RenderBehind or RenderAbove, Child)
            end
        end
    end

    self:SubmitPasses(RenderBehind, (not Initial) and Container or nil, RenderAbove)

    RenderBehind = {}
    RenderAbove = {}

    return RenderBehind, RenderAbove
end

function Viewport2D:OnRemove()
    Viewport2D.super.OnRemove(self)

    self.TopLayer = {}
    self.Hovering = nil
end

function Viewport2D:SubmitChildrenPass(Table, Submit) 
    for _, Child in pairs(Table) do 
        if Submit then 
            self:SubmitContainerChildren(Child)
        else
            self:SendChild(Child)
        end
    end 
end

-- Submit the "Passes" (Behind, Child and Above) seperately
function Viewport2D:SubmitPasses(Behind, Child, Above)
    self:SubmitChildrenPass(Behind, true)
    self:SubmitChildrenPass({Child})
    self:SubmitChildrenPass(Above, true)
end

function Viewport2D:ProcessInvalidation(Origin)
    Viewport2D.super.ProcessInvalidation(self, Origin)

    if self.RenderContainer then
        self.RenderContainer:ProcessInvalidation(Origin)
    end
end

-- Create the display list that will be used by the renderer
function Viewport2D:CreateDisplayList()
    self.CurrentOrder = 1
    self.DisplayList = {}
    self.TopLayer = {}
    
    self:SubmitContainerChildren(self.RenderContainer or self, true)

    -- Now submit our objects that are supposed to be always on top
    for _, Child in pairs(self.TopLayer) do
        self:SubmitContainerChildren(Child)
    end

    self.TotalLayers = self.CurrentOrder
end

function Viewport2D:Update(dt)
    Viewport2D.super.Update(self, dt)

    Profiler.Start("Viewport2D - Create Display List")
    self:CreateDisplayList()
    Profiler.End()
end

return Viewport2D