local Things = Runtime.Things

-- My idea for this is someth like the list layouts, using the constraint system
---@class Line: Thing
local Line = Things.Extend("Thing")

function Line:new()
    Line.super.new(self)

    self.StartPosition = Vector3.new(0,10,0)
    self.EndPosition = Vector3.new(0,0,0)
    self.Width = 10
    self.LineStyle = Enum.LineStyle.Rough
    self.LineColor = Color.new(1,1,1)

    self:SetLineStyle(self.LineStyle)
end

function Line:DefineAPI()
    Line.super.DefineAPI(self)

    self.Proxy.Property("Vector3 StartPosition","Vector3 EndPosition","number Width","Enum.LineStyle LineStyle","Color LineColor")

    self.Proxy.Group("Transform", "StartPosition","EndPosition","Width")
    self.Proxy.Group("Style","LineStyle","LineColor")
    self.Proxy.Icon("Line")
    self.Proxy.MakeCreatable()
end

function Line:SetLineStyle(Style)
    self.LineStyle = Style
    love.graphics.setLineStyle(Style)
end

function Line:ConvertPoses()
    local Environment = Things.Root:GetEnvironment()

    if Environment then
        local Cam = Environment.Camera
        if Cam then
            return Cam:WorldToScreenPoint(self.StartPosition), Cam:WorldToScreenPoint(self.EndPosition)
        end
    end
    return Vector2.new(0,0),Vector2.new(0,0)
end

function Line:OnRemove()
    Line.super.OnRemove(self)
    local Environment = Things.Root:GetEnvironment()

    if Environment then
        Environment.DisplayList:RemoveThing(self)
    end
end

function Line:Draw()
    --Line.super.Draw(self)

    local Start,End = self:ConvertPoses()
    
    if Start and End then
        love.graphics.setLineWidth(self.Width)
        Runtime.Backend2D.SetColor(self.LineColor)
        love.graphics.line(Start.X,Start.Y,End.X,End.Y)
    end
end

return Line