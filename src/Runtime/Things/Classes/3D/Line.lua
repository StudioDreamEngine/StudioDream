local Things = Runtime.Things

-- My idea for this is someth like the list layouts, using the constraint system
---@class Line: Thing
local Line = Things.Extend("BaseGui")

function Line:new()
    Line.super.new(self)

    self.StartPosition = Vector3.new(0,10,0)
    self.EndPosition = Vector3.new(0,0,0)

    love.graphics.setLineStyle( "smooth" )
end

function Line:DefineAPI()
    Line.super.DefineAPI(self)

    self.Proxy.Property("Vector3 StartPosition","Vector3 EndPosition")

    self.Proxy.Group("Transform", "StartPosition","EndPosition")

    self.Proxy.MakeCreatable()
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

function Line:Update(dt)
    
end

function Line:Draw()
    --Line.super.Draw(self)

    local Start,End = self:ConvertPoses()
    
    if Start and End then
        love.graphics.line(Start.X,Start.Y,End.X,End.Y)
    end
end

return Line