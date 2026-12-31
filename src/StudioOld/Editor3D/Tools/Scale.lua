local Scale = {}
local Things = Runtime.Things

Scale.SingleSelect = true -- For now

local ScaleControl ---@class ScaleControl

Scale.IsScale = true

-- miklitus
local Info = {
    OgScale = Vector3.zero,
    StartPos = Vector3.zero
}

local function StartDrag(Obj)
    Info.OgScale = Obj.Scale
    Info.StartPos = Obj.Position
end

local function EndDrag()
    --Studio.EditorServices.Undo.RegisterUndo(SelectingObj,"Transform",Transform3D.FromPosition(Info.StartPosObj+Info.OffsetTo))
    
    Info.StartPosObj = Vector3.zero
    Info.OffsetTo = Vector3.zero
end

function Scale.Init(Snap)
    print(Scale.Selection)
    if Scale.Selection:IsA("Model") then
        print("it is!")
    end
    ScaleControl = Things.Create("ScaleControl") {
        Parent = Things.RenderRoot
    }

    ScaleControl.GridSnap = Snap
    ScaleControl.Adornee = Scale.Selection

    local Selecting = Scale.Selection ---@class Transformable3D

    ScaleControl.ControlChanged:Connect(function(Plane, Normal)
        local ScaleOffset = (Normal:Abs() * Plane)
        local ScaleOffset2 = (Normal * Plane)/2

        Selecting:SetPosition(Info.StartPos + ScaleOffset2)
        Selecting:SetScale(Info.OgScale + ScaleOffset)
    end)

    ScaleControl.StartControl:Connect(function()
        StartDrag(Selecting)

        ScaleControl.GridSnap = Studio.Editor3D.GridSnap
    end)

    ScaleControl.EndControl:Connect(function()
        EndDrag()
    end)
end

function Scale.Update()
    
end

function Scale.Destroy()
    ScaleControl = ScaleControl:Destroy()
end

return Scale