local ToolManager = {}

local CurrentTool, ChosenTool

local SelectionProxy = Runtime.Things.New("Transformable3D") ---@class Transformable3D
local Origin = Vector3.zero

local LatestSelection
local GridSnap, RotationSnap = 0.1, 10

local Selecting = {}

function ToolManager.GetCenter(Objects)
    local VectorAverage = Vector3.zero

    ---@param Selection Transformable3D
    for _, Selection in pairs(Objects) do
        if Selection.Object:IsA("Transformable3D") then
            VectorAverage = VectorAverage + Selection.Object.Position
        elseif Selection.Object:IsA("Model") then
            VectorAverage = VectorAverage + Selection.Object:GetPivot().Position
        end
    end

   return VectorAverage / table.length(Objects)
end

-- Setup selection transform for multipile selections
function ToolManager.SetupSelection()
    table.clear(Selecting)

    for _, Select in pairs(Studio.Editor3D.Selecting) do
        if Select:IsA("Transformable3D") or Select:IsA("Model") then
            table.insert(Selecting, { Object = Select, Difference = nil })
        end
    end

    local Center = ToolManager.GetCenter(Selecting)

    for _, Select in pairs(Selecting) do
        if Select.Object:IsA("Transformable3D") then
            Select.Difference = Select.Object.Position - Center
            Select.OriginalTransform = Select.Object.Transform
            Select.Rotation = Select.OriginalTransform:GetBasis()
        elseif Select.Object:IsA("Model") then
            Select.Difference = Select.Object:GetPivot().Position - Center
            Select.OriginalTransform = Select.Object:GetPivot()
            Select.Rotation = Select.OriginalTransform:GetBasis()
        end
    end

    Origin = Center
    SelectionProxy:SetPosition(Center)
end

function ToolManager.ChangeTransform(NewTransform)
    SelectionProxy:SetTransform(Transform3D.FromPosition(Origin) * NewTransform)

    for _, Select in pairs(Selecting) do
        if Select.Object:IsA("Transformable3D") then
            Select.Object:SetTransform(SelectionProxy.Transform * Transform3D.FromPosition(Select.Difference) * Select.Rotation)
        elseif Select.Object:IsA("Model") then
            Select.Object:PivotTo(SelectionProxy.Transform * Transform3D.FromPosition(Select.Difference) * Select.Rotation)
        end
    end
end

function ToolManager.RegisterUndo()
    for _, Select in pairs(Selecting) do
        Studio.History.RegisterUndo("Property",{Obj = Select.Object, Property = "Transform", Val = Select.OriginalTransform})
    end
end

function ToolManager.Init()
    ToolManager.Move = require("StudioOld.Editor3D.Tools.Move")
    ToolManager.Scale = require("StudioOld.Editor3D.Tools.Scale")
    ToolManager.Rotate = require("StudioOld.Editor3D.Tools.Rotate")

    ChosenTool = nil

    Studio.Editor3D.OnSelect:Connect(function(Thing)
        if Thing:IsA("Transformable3D") or Thing:IsA("Model") then
            LatestSelection = Thing

            ToolManager.Select()
        end
    end)

    Studio.Editor3D.OnDeselect:Connect(ToolManager.Deselect)
end

function ToolManager.ChangeTool(Tool)
    ChosenTool = Tool and ToolManager[Tool] or nil

    Runtime.SelectionPriority.Use3DSelection = (ChosenTool == nil) -- Dumbassery at play 

    --if CurrentTool then -- HACK
    ToolManager.Select()
    --end
end

function ToolManager.GetTool()
    return ChosenTool
end

function ToolManager.CleanupTool()
    if CurrentTool then 
        CurrentTool.Destroy()
        CurrentTool.Selection = nil
        CurrentTool = nil
    end
end

function ToolManager.Deselect()
    table.clear(Selecting)
    
    ToolManager.CleanupTool()
    LatestSelection = nil
end

function ToolManager.Select()
    ToolManager.CleanupTool()

    CurrentTool = ChosenTool

    if (not CurrentTool) then return end

    if CurrentTool.SingleSelect then
        CurrentTool.Selection = LatestSelection
    else
        ToolManager.SetupSelection()
        CurrentTool.Selection = SelectionProxy
    end

    if CurrentTool.Selection and CurrentTool.IsScale and CurrentTool.Selection:IsA("Model") then

        CurrentTool.Selection = nil
        CurrentTool = nil
        
        return
    end

    CurrentTool.SetupSelection = ToolManager.SetupSelection
    CurrentTool.ChangeTransform = ToolManager.ChangeTransform
    CurrentTool.RegisterUndo = ToolManager.RegisterUndo
    
    if CurrentTool.Selection:IsA("Transformable3D") then
        CurrentTool.Init(CurrentTool.IsRotate and Studio.Editor3D.RotationSnap or Studio.Editor3D.GridSnap)
    end
end

function ToolManager.Update(dt)
    
end

return ToolManager