local Context = {}
Context.__index = Context

local Things = Runtime.Things
local Components = Studio.Components

local TweenService = Runtime.Services.Service("TweenService")

function Context.new(Choices)
    local self = setmetatable({},Context)

    self.Visible = false
    self.Choices = Choices

    self:Init()

    return self
end

function Context:CreateButton(Choice)
    local Button = {}

    Button.Button = Components.CreateStyle("Square", {
        Size = Pivot2D.new(1,0,0,20),
        BackgroundTransparency = 1,
        Parent = self.Container
    })
    Button.Type = Components.ContextPlus.ButtonTypes[Choice.Type](Choice,self,Button.Button)

    return Button
end

--[[function Context:PlayAnimation(Toggle)
    print(self.Container)
    local anim1 = TweenService:Create(self.Container,{Pivot = Vector2.new(0,Toggle and 0 or 1), ForegroundTransparency = Toggle and 0 or 1},Enum.EasingStyle.QuintOut,.2)
    --local anim2 = TweenService:Create(self.Viewport, {ForegroundTransparency = Toggle and 0 or 1}, Enum.EasingStyle.QuintOut, .2)
    anim1:Play()
    --anim2:Play()
    return anim1
end]]

function Context:Render()
    for i,v in ipairs(self.Choices) do
        local button = self:CreateButton(v)
        table.insert(self.Buttons,button)
    end
end

function Context:Init()
    self.Container = Components.CreateStyle("ViewportLite", {
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = Pivot2D.FromOffset(100,800),
        BackgroundColor = "Outline",
        BackgroundTransparency = 0,
        Layer = 999,
        Parent = Things.RenderRoot,
        CornerRadius = Corners.new(0,0,5,5),
        OutlineColor = "Primary",
        OutlineSize = 2,
    })

    self.Container:SetPosition(Studio.Layout.GetMouseContext(self.Container))

    self.ListLayout = Components.CreateStyle("ListLayout", {
        Parent = self.Container,
        Alignment = Vector2.new(0.5,0)
    })

    self.MouseButtonConnection = Runtime.InterfaceManager.OnClick:Connect(function(BeingProcessed)
        if BeingProcessed then return end
            
        if self.Container and not Utils.IntersectPoint2D(Rect.new(Vector2.zero,self.Container.AbsoluteSize), Runtime.Backend2D.GetMousePosition()) then
            self:Destroy()
        end
    end)

    self.Buttons = {}

    self:Render()
end

function Context:Toggle(T)
    self.Container:SetVisible(T)
end

function Context:Destroy()
    Components.ContextPlus.Current = nil
    if not self.Container or self.BeingDestroyed then return end
    self.BeingDestroyed = true
    
    self:Toggle(false)
    self.Container:Destroy()
    self.MouseButtonConnection:Disconnect()
    self.MouseButtonConnection = nil
    table.clear(self.Buttons)
    table.clear(self)
end

return Context