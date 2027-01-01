-- Handle the docking layout of all windows
local LayoutManager = {}
local MainContainer

---@param MainContainerIn Square
function LayoutManager.Init(MainContainerIn)
    -- For creating all window objects, look at Windows/init.lua
    LayoutManager.MainDock = LayoutManager:NewDock()

    MainContainer = MainContainerIn

    LayoutManager.SizeChange = MainContainer.PropagatedChange:Connect(function(NewSize)
        LayoutManager:UpdateLayoutNow()
    end, "AbsoluteSize")
end

function LayoutManager:UpdateLayoutNow()
    LayoutManager.MainDock.Size = MainContainer.AbsoluteSize
    LayoutManager.MainDock:Update()
end

local LastestID = 0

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
        if Window.Type == "Dock" then
            Window.Parent = self
        end

        local InsertAt = 0

        LastestID += 1

        for i, v in pairs(Dock.Children) do
            if v.End > End then break end

            InsertAt = i+1
        end

        table.insert(self.Children, InsertAt, {
            Object = Window,
            End = End,
            ID = LastestID
        })

        self:Update()

        return LastestID
    end
    
    function Dock:Remove(ID)
        for i, v in pairs(self.Children) do
            if v.ID == ID then
                table.remove(self.Children, ID)
            end
        end

        self:Update()
    end

    function Dock:Clear()
        self.Children = {}
        self:Update()
    end

    function Dock:Update()
        self.Layer = (self.Parent and self.Parent.Layer or 0) + 1
        
        local Axis = (self.Direction == Enum.LayoutDirection.Horizontal) and Vector2.xAxis or Vector2.yAxis
        local OpposingAxis = Axis:Opposing()

        --[[
            {
                Object = 
                End = 0.5
            }
        ]]
        for Index, Window in pairs(self.Children) do
            local PreviousEntry = self.Children[Index-1]
            
            local End = Window.End
            local PreviousEnd = PreviousEntry and PreviousEntry.End or 0
            local Window = Window.Object

            local Size = self.Size * (OpposingAxis + ((End - PreviousEnd) * Axis))
            local Position = self.Position + self.Size * (PreviousEnd * Axis)

            if Window.Type == "Dock" then
                Window.Size = Size
                Window.Position = Position

                Window:Update()
            else -- Default window
                Window:SetTransform(Position, Size)
            end
        end
    end

    return Dock
end

return LayoutManager