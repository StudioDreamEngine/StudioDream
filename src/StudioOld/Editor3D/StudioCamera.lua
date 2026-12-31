local StudioCamera = {}

local PanningCamera = false

local CameraFocus = Vector3.zAxis
local CameraPosition = Vector3.zero
local CameraTransform = Transform3D.FromPosition(0,0,0)

local MouseDelta = Vector2.zero

local MouseService = Runtime.Services.Service("MouseService") ---@class MouseService
local InputService = Runtime.Services.Service("InputService") ---@class InputService
local RuntimeService = Runtime.Services.Service("RuntimeService") ---@class RuntimeService

local SetPosYet = false

function StudioCamera.GetTransform()
    return CameraTransform
end

-- ass function :fire:
function StudioCamera.SetTransform(Eye, Focus)
    CameraFocus = Focus
    CameraPosition = Eye
end

function StudioCamera.Init()
    InputService.MouseEvent:Connect(function(IsDown)
        if IsDown and Runtime.SelectionPriority.InViewport then
            MouseService:SetMouseMode(Enum.MouseMode.Locked)
        else
            MouseService:SetMouseMode(Enum.MouseMode.Free)
            MouseDelta = Vector2.zero
        end

        PanningCamera = IsDown and Runtime.SelectionPriority.InViewport
        love.mouse.setRelativeMode((IsDown and Runtime.SelectionPriority.InViewport) and true or false)
    end, Enum.MouseButton.RightClick)

    InputService.MouseMoved:Connect(function(MouseObject)
        if not (PanningCamera) then return end

        local Delta = MouseObject.Delta
        MouseDelta = Delta * (Studio.SettingsManager.Get("CameraSensitivity") or 1)
    end)
end

function StudioCamera.Update(dt)
    if RuntimeService:IsRunningScripts() then return end

    local sucess, error = pcall(function()
        local Camera = Runtime.Things.Root:GetCamera()
        
        local KeyDownNum = function(Key)
            return InputService:KeyDownNumber(Key)
        end
        --print(KeyDownNum(Enum.InputCode.LeftCtrl))
        if (not Camera) then return end
        if (not Camera.Transform) then printVerbose("Camera Transform was nil, this SHOULD NOT happen") return end
        if KeyDownNum(Enum.InputCode.LeftCtrl) == 1 or KeyDownNum(Enum.InputCode.LeftShift) == 1 then return end

        if not SetPosYet then -- TODO: find better method to do this
            SetPosYet = true
            CameraPosition = Camera.Transform.Position
            CameraFocus = Camera.Transform.Position - Camera.Transform.Forward
        end

        CameraTransform = Camera.Transform

        local Forward = CameraTransform.Forward * (KeyDownNum(Enum.InputCode.S) - KeyDownNum(Enum.InputCode.W))
        local Side = CameraTransform.Side * (KeyDownNum(Enum.InputCode.D) - KeyDownNum(Enum.InputCode.A))
        local Up = CameraTransform.Up * (KeyDownNum(Enum.InputCode.E) - KeyDownNum(Enum.InputCode.Q))
        local Direction = ((Forward + Side + Up):Unit() * dt * 3) * (Studio.SettingsManager.Get("CameraSensitivity") or 1)


        -- Fuckass focus code
        if PanningCamera then
            local CDirection = (CameraFocus - CameraPosition):Unit()
            
            local SideV = (CameraTransform.Side * MouseDelta.X/200)
            local UpV = (CameraTransform.Up * MouseDelta.Y/200)

            local FocusDir = (CDirection - UpV + SideV)
            CameraFocus = CameraPosition + FocusDir + Direction
            MouseDelta = Vector2.zero
        else
            CameraFocus = CameraFocus + Direction
        end
        
        CameraPosition = CameraPosition + Direction

        local CameraDifference = CameraFocus - CameraPosition
        local ClampedY = math.clamp(CameraDifference.Y, -0.98, 0.98)

        local Horizontal = Vector3.new(CameraDifference.X, 0, CameraDifference.Z)
        if Horizontal:Magnitude() > 0 then -- This part was hell to do omg i never used this much of my brain in my life
            Horizontal = Horizontal:Unit() * math.sqrt(1 - ClampedY * ClampedY)
        end

        CameraFocus = CameraPosition + Vector3.new(Horizontal.X, ClampedY, Horizontal.Z)
        CameraTransform = Transform3D.LookAt(CameraPosition, CameraFocus)
        Camera:SetTransform(CameraTransform)
    end)

    if not sucess then
        print(error)
    end
end

return StudioCamera