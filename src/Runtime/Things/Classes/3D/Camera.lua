local Things = Runtime.Things

---@class Camera: Transformable3D
local Camera = Things.Extend("Transformable3D")

function Camera:new()
    Camera.super.new(self)

    self.FieldOfView = 70 -- FOV
    self.Viewport = nil -- This should be set by the viewport/environment, not by itself
    self.Near = 0.01
    self.Far = 1000
    self.Size = 10
    self.AspectRatio = 1.0
    self.Orthographic = false
    self.Drawable = Dream:newCamera()

    self.MouseRay = Vector3.zero
end

function Camera:DefineAPI()
    Camera.super.DefineAPI(self)

    self.Proxy.Icon("Camera")

    self.Proxy.Property("number FieldOfView","boolean Orthographic","number Near","number Far","number Size","number AspectRatio")
    self.Proxy.Group("Camera","FieldOfView","Orthographic","Near","Far","Size","AspectRatio")
    self.Proxy.MakeCreatable()
end

-- From https://stackoverflow.com/a/23976134
-- Idk man, i gotta understand and use dot products more
function Camera:RayDirectionToPlane(PlaneOrigin, PlaneAxis, RayDirection)
    local RayOrigin = self.Position -- RayOrigin is always assumed to be where the camera is for now

    local Denom = RayDirection:Dot(PlaneAxis)
    local Distance = (PlaneOrigin - RayOrigin):Dot(PlaneAxis) / Denom

    local Final = RayOrigin + Distance * RayDirection
    Final.W = Distance

    return Final
end

-- TODO: make this work
--[[function Camera:RayDirectionToLine(LineOrigin, LineAxis, RayDirection)
    local RayOrigin = self.Position
    local Inverse = LineAxis

    local Dist = RayDirection:Dot(Inverse)

    print(LineOrigin - RayOrigin)
    print(Dist)

    local Distance = (LineOrigin - RayOrigin) / Dist

    Runtime.Backend3D.SetTransform(Transform3D.FromPosition(0,Distance.Y,0))

    return LineAxis * Distance
end]]

function Camera:SetOrthographic(Boolean)
    self.Orthographic = Boolean
    self.Drawable:setOrthographic(Boolean)
end

function Camera:SetFar(Number)
    self.Far = Number
    self.Drawable:setFar(Number)
end

function Camera:SetNear(Number)
    self.Near = Number
    self.Drawable:setNear(Number)
end

function Camera:SetSize(Number)
    self.Size = Number
    self.Drawable:setSize(Number)
end

function Camera:SetAspectRatio(Number)
    self.AspectRatio = Number
    self.Drawable:setAspect(Number)
end

function Camera:SetFieldOfView(Number)
    self.FieldOfView = Number
    self.Drawable:setFov(Number)
end

function Camera:LocalRayDirectionToPlane(PlaneOrigin, PlaneAxis, RayDirection)
    local Plane = self:RayDirectionToPlane(PlaneOrigin, PlaneAxis, RayDirection)

    return Plane - PlaneOrigin
end

function Camera:LocalRayDirectionToLine(LineOrigin, PlaneAxis, RayDirection)
    local Plane = self:RayDirectionToLine(LineOrigin, PlaneAxis, RayDirection)

    return Plane - LineOrigin
end

function Camera:GetFocalLength()
    local CamFov = math.rad(self.Drawable.fov)

    return math.tan(CamFov / 2)
end

-- https://devforum.roblox.com/t/converting-3d-position-into-2d-screen-position/1739963/5
function Camera:ScreenTo2DPoint(Vector)
    local ViewportSize = self.Viewport.AbsoluteSize
	local AspectRatio = ViewportSize.X/ViewportSize.Y
	
	local VerticalFoV = math.rad(self.FieldOfView)
	
    local IsScreen = true

	local ScreenSizeY = 2*math.tan(VerticalFoV/2)
	local ScreenSizeX = AspectRatio*ScreenSizeY

    local Result = self.Transform:Inverse()*Vector
	local RelativePosition = Vector3.new(Result.Position.X,Result.Position.Y,Result.Position.Z)

    if RelativePosition.Z >= -0.0001 then
        return Vector2.new(0,0),false
    end

	local ScreenPositionX = RelativePosition.X/-RelativePosition.Z
	local ScreenPositionY = RelativePosition.Y/-RelativePosition.Z

    local IsFront = RelativePosition.Z < 0

    local ThePointScale = Vector2.new(0.5 + ScreenPositionX/ScreenSizeX,0.5 - ScreenPositionY/ScreenSizeY)

	IsScreen = IsFront and ThePointScale.X >= 0 and ThePointScale.X <= 1 and ThePointScale.Y >= 0 and ThePointScale.Y <= 1

    local ThePointOffset = ThePointScale*ViewportSize

    return ThePointOffset , IsScreen
end

function Camera:ScreenToWorldSpace(vec2) -- Alot of reaserch :sob: i dont want any more math
    local ViewWidth = self.Viewport.AbsoluteSize.X
    local ViewHeight = self.Viewport.AbsoluteSize.Y

    local x = (2 * vec2.X / ViewWidth - 1)
    local y = (1 - 2 * vec2.Y / ViewHeight)

    local ViewAspect = ViewWidth / ViewHeight
    local TanFov = self:GetFocalLength()

    local DirCamera = Vector3.new(x * ViewAspect * TanFov,y * TanFov,-1)
    local m = self.Drawable.transform

    local dirWorld = Vector3.new(
        m[1] * DirCamera.X + m[2] * DirCamera.Y + m[3] * DirCamera.Z,
        m[5] * DirCamera.X + m[6] * DirCamera.Y + m[7] * DirCamera.Z,
        m[9] * DirCamera.X + m[10]* DirCamera.Y + m[11]* DirCamera.Z
    )

    return dirWorld
end

function Camera:GetViewport()
    return self.Viewport
end

function Camera:GetMouseRay()
    return self.MouseRay
end

function Camera:Update(dt)
    Camera.super.Update(self, dt)

    if self.Viewport then
        self.MouseRay = self:ScreenToWorldSpace(self.Viewport.MousePosition)
    else
        printVerbose("Triggered mouse ray hack")
        self.MouseRay = Vector3.zAxis
    end

    self.Drawable:setTransform(self.Transform:GetMatrix())
end

return Camera