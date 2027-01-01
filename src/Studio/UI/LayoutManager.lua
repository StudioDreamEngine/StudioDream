-- Handle the docking layout of all windows
local LayoutManager = {}

---@param MainContainer Square
function LayoutManager.Init(MainContainer)
    -- For creating all window objects, look at Windows/init.lua
    LayoutManager.MainDock = LayoutManager:NewDock()

    LayoutManager.SizeChange = MainContainer.PropagatedChange:Connect(function(NewSize)
        LayoutManager.MainDock.Size = NewSize
        LayoutManager.MainDock:Update()
    end, "AbsoluteSize")
end

function LayoutManager:NewDock()
    local Dock = {}

    Dock.Children = {} -- The children of this dock, can either be a window or another dock
    Dock.Parent = nil

    Dock.Direction = Enum.LayoutDirection.Horizontal
    Dock.Layer = 0

    Dock.Type = "Dock"

    Dock.Size = Vector2.one
    Dock.Position = Vector2.zero

    function Dock:Add(Window, End)
        table.insert(Dock.Children, {
            Object = Window,
            End = End
        })
    end
    
    function Dock:Remove(ID)
        table.remove(Dock.Children, ID)
    end

    function Dock:Update()
        Dock.Layer = (Dock.Parent and Dock.Parent.Layer or 0) + 1
        
        local Axis = (Dock.Direction == Enum.LayoutDirection.Horizontal) and Vector2.xAxis or Vector2.yAxis
        local OpposingAxis = Axis:Opposing()

        --[[
            {
                Object = 
                End = 0.5
            }
        ]]
        for Index, Window in pairs(Dock.Children) do
            local PreviousEntry = Dock.Children[Index-1]
            
            local End = Window.End
            local PreviousEnd = PreviousEntry and PreviousEntry.End or 0
            local Window = Window.Object

            local Size = Dock.Size * (OpposingAxis + ((End - PreviousEnd) * Axis))
            local Position = Dock.Size * (End * Axis)

            if Window.Type == "Dock" then
                Dock.Size = Size
                Dock.Position = Position

                Window:Update()
            else -- Default window
                Window:SetTransform(Position, Size)
            end
        end
    end

    return Dock
end

return LayoutManager