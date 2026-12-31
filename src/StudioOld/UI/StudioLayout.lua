-- Handles the layout of windows themself
local Things = Runtime.Things
local StudioLayout = {}

StudioLayout.Handles = {}
local Menubar

function StudioLayout.ToggleMenubar(Toggle)
    Menubar:SetVisible(Toggle)

    if Toggle then
        StudioLayout.Windows:SetPosition(Pivot2D.new(0,0,0.1,25))
        StudioLayout.Windows:SetSize(Pivot2D.new(1,0,0.9,-25))
    else
        StudioLayout.Windows:SetPosition(Pivot2D.new(0,0,0,25))
        StudioLayout.Windows:SetSize(Pivot2D.new(1,0,1,-25))
    end
end

function StudioLayout.CreateWindowContainer(Transform, HaveName)
    local Windows = {}

    Windows.Modal = Transform.Modal

    Windows.FullContainer = Studio.Components.CreateStyle("Square",{
        Size = Transform.Size,
        Position = Transform.Position,
        Pivot = Transform.Pivot,
        BackgroundColor = "Outline",
        Name = "WindowContainer",
        Layer = Transform.Layer or 1,
        Parent = Transform.Modal and Things.RenderRoot or StudioLayout.Windows,
        CornerRadius = Transform.CornerRadius or 5,
       -- OutlineSize = 2,
        OutlineColor = "Outline"
    })
    
    Windows.Padding = Studio.Components.CreateStyle("Padding",{
        Parent = Windows.FullContainer,
        PaddingX = 5,
        PaddingY = 5,
    })

    Windows.Container = Studio.Components.CreateStyle("Square",{
        Size = (not HaveName) and Pivot2D.FromScale(0.99,0.99) or Pivot2D.FromScale(0.99,0.93),
        Position = (not HaveName) and Pivot2D.FromScale(0.5,0.5) or Pivot2D.FromScale(0.5,0.06),
        Pivot = (not HaveName) and Vector2.new(0.5,0.5) or Vector2.new(0.5,0),
        BackgroundColor = "Primary",
        Name = "BackWindow",
        Layer = 2,
        Parent = Windows.FullContainer,
        CornerRadius = Transform.CornerRadius or 2.5,
    })

    if Transform.Shadows then
        Windows.Shadow = Studio.Components.CreateDropshadow(Windows.FullContainer)
    end

    -- GUARD CLAUSES MIKL
    --print(HaveName)
    if (not HaveName) then return Windows end
    --print("BLEH")
    Windows.TopContainer = Studio.Components.CreateStyle("Square", {
        Size = Pivot2D.FromScale(0.99,0.1),
        Position = Pivot2D.FromScale(0.5,0.01),
        Pivot = Vector2.new(0.5,0),
        Parent = Windows.FullContainer,
        Layer = 1,
        BackgroundTransparency = 0,
        Text = HaveName,
        Name = "WindowText",
        Alignment = Vector2.new(0.5,0.5),
        BackgroundColor = "Outline",
        CornerRadius = 4,
    })
    
    Studio.Components.CreateStyle("Text", {
        Size = Pivot2D.FromScale(0.99,0.5),
        Position = Pivot2D.FromScale(0.5,0),
        Pivot = Vector2.new(0.5,0),
        Parent = Windows.TopContainer,
        BackgroundTransparency = 1,
        Text = HaveName,
        ForegroundColor = "Text",
        Name = "WindowText",
        Alignment = Vector2.new(0.5,0.5),
        Font = "FontTalic",
        CornerRadius = 4,
    })

    if Transform.Closable then
        Windows.CloseButton = Studio.Components.CreateStyle("ImageButton", {
            Size = Pivot2D.FromScale(1.5,0.5),
            SquareAxis = Enum.SquareAxis.Y,
            Parent = Windows.TopContainer,
            CornerRadius = 5,
            Pivot = Vector2.new(0,0),
            Position = Pivot2D.FromScale(0,0),
            BackgroundTransparency = 0,
            Layer = 2,
            Clicked = function()
                Windows.Close()
            end,
            Resource = "Internal/Studio/Close.png",
            ScaleType = Enum.ScaleType.LockAspect,
            ForegroundColor = "Text",
            BackgroundColor = "Outline"
        })
    end

    Windows.Closable = Transform.Closable

    return Windows
end

function StudioLayout.GetContextOf(Size,Pos)
    return {
        Up = Pos.Y+Size.Y/2,
        Down = Pos.Y-Size.Y/2,
        Left = Pos.X+Size.X/2,
        Right = Pos.X-Size.X/2,
    }
end

function StudioLayout.GetAreaContext(BaseGui)
    local RootScreen = Runtime.Renderer.ViewportManager.GetRootViewport()
    local ScreenContext = StudioLayout.GetContextOf(RootScreen.AbsoluteSize,RootScreen.AbsolutePosition)
    local ObjectContext = StudioLayout.GetContextOf(BaseGui.AbsoluteSize,BaseGui.AbsolutePosition)

    local Results = {}
    --print(ScreenContext,ObjectContext)
    for SideS,SidePosS in pairs(ScreenContext) do
        for Side,SidePos in pairs(ObjectContext) do
            if SideS==Side and SidePosS<SidePos then
                Results[Side]=SidePos
            end
        end
    end

    --print(Results)

    return Results
end

function StudioLayout.GetMouseContext(Context)
    local MousePosition = Things.RenderRoot.MousePosition
    local ContextSize = Context.AbsoluteSize
    local ViewportSize = Things.RenderRoot.AbsoluteSize
    
    local Align = "Left"

    if (MousePosition.X + ContextSize.X) > ViewportSize.X then
        MousePosition = MousePosition - (Vector2.xAxis * ContextSize.X)
        Align = "Right"
    end

    -- TODO: Choose pivot point of object based on where it is on the screen, pivot point is simply added to the final position, it doesnt change the object pivot (maybe)
    return Pivot2D.FromOffset(MousePosition), Align
end

function StudioLayout.CreateWindowHandler(WindowType, WindowContainer)
    printVerbose("Creating new WindowHandler:",WindowType)
    
    local Window = require("StudioOld.UI."..WindowType)(WindowContainer)
    Window.Init()

    if StudioLayout.Handles[WindowType] then
        error("Cannot have more than one of the same Window Handler Type!")
    end

    StudioLayout.Handles[WindowType] = Window

    return Window
end

local WindowStack = {}

function StudioLayout.CreateWindow(WindowType, Transform)
    local WindowContainer = StudioLayout.CreateWindowContainer(Transform, Transform.Name)
    WindowContainer.FullContainer.Name = "Windows."..WindowType

    local Window = StudioLayout.CreateWindowHandler("Windows."..WindowType, WindowContainer)

    Window.Close = function()
        StudioLayout.ToggleWindow(Window, false)
    end

    Window.Open = function()
        StudioLayout.ToggleWindow(Window, true)
    end
    
    Window.Namespace = "Windows."..WindowType

    StudioLayout.ToggleWindow(Window, true)
end

function StudioLayout.ModalClick()
    local LastModal = WindowStack[#WindowStack]

    if LastModal then
        local WindowHandle = StudioLayout.GetHandle(LastModal)
        if (not WindowHandle.Closable) then return end

        StudioLayout.ToggleWindow(WindowHandle, false)
    end
end

-- Robuxxy worst nightmare
function StudioLayout.ToggleWindow(Window, Toggle)
    if Window.Modal then
        local Exists = table.find(WindowStack, Window.Namespace)

        if Toggle and (not Exists) then
            table.insert(WindowStack, Window.Namespace)
        elseif Exists then
            table.removeValue(WindowStack, Window.Namespace)
        end

        --print(WindowStack)
        --print(debug.traceback())

        Studio.Components.ToggleFade(table.length(WindowStack) > 0, StudioLayout.ModalClick)
    end

    Window.FullContainer:SetVisible(Toggle)
end

---@param To Pivot2D
function StudioLayout.MoveWindow(Window, To, Context)
    if Window.CloseButton then
        local IsLeft = (Context == "Left")

        Window.CloseButton:SetPosition(Pivot2D.FromScale(IsLeft and 0 or 1,0))
        Window.CloseButton:SetPivot(Vector2.new(IsLeft and 0 or 1,0))
    end

    Window.FullContainer:SetPosition(To)
end

-- Remove any window handle that starts with "Window.", as other handles are used for the topbar, which is immutable
function StudioLayout.RemoveWindow(WindowType)
    local Handle = StudioLayout.CallHandle("Windows."..WindowType, "Destroy")
    Handle.Container:Destroy()
end

function StudioLayout.GetHandle(WindowType)
    local HasHandle = StudioLayout.Handles[WindowType] -- For now, we can only get handles of windows, not the topbar

    if HasHandle then return HasHandle end
end

function StudioLayout.GetWindowHandle(WindowType)
    return StudioLayout.GetHandle("Windows."..WindowType)
end

function StudioLayout.CallHandle(WindowType, Function, ...)
    local Handle = StudioLayout.GetHandle(WindowType)

    if Handle then
        local func = Handle[Function](...)

        if func then
            return func
        end

        return Handle
    else
        print(WindowType.." Has not been found!")
    end
end

--[[
    How should we even handle layouts
    idk how this entire flow system should work at all
]]

function StudioLayout.CreateTopbar()
    local TitleBar = Studio.Components.CreateStyle("Square",{
        Parent = Things.RenderRoot,
        Name = "TitleBar",
        Size = Pivot2D.new(1,0,0,25),
        BackgroundColor = "Secondary",
        BackgroundTransparency = 0,
        --CornerRadius = Corners.new(10,10,0,0),
    })

    Menubar = Studio.Components.CreateStyle("Square",{
        Parent = Things.RenderRoot,
        Name = "ToolBar",
        ListOrder = 2,
        Size = Pivot2D.new(1,0,0.1,0),
        Position = Pivot2D.FromOffset(0,25),
        BackgroundColor = "Primary",
        BackgroundTransparency = 0
    })

    StudioLayout.CreateWindowHandler("MenuBar", { Container = Menubar })
    StudioLayout.CreateWindowHandler("TitleBar", { Container = TitleBar })
end

function StudioLayout.CreateLayout()
    printVerbose("Creating studio layout")
    StudioLayout.CreateTopbar()

    StudioLayout.Windows = Studio.Components.CreateStyle("Square",{
        Name = "WindowContainer",
        Parent = Things.RenderRoot,
        Layer = 10,
        Position = Pivot2D.new(0,0,0.1,25),
        Size = Pivot2D.new(1,0,0.9,-25),
        BackgroundTransparency = 0
    })

    ---@param RenderClient RenderClient
    --[[Things.RenderRoot:SetupImmediateMode(function(RenderClient)
        local Size = RenderClient:GetSize()

        RenderClient:Draw("Square", {
            Position = Vector2.new(Size.X/2, Size.Y/2), 
            Size = Vector2.new(100,100), 
            Pivot = Vector2.one * .5,
            CornerRadius = 10,
            Color = Color.new(0,0,0)
        })
    end)]]

    StudioLayout.CreateWindow("Viewport", {
        Name = "",
        Size = Pivot2D.FromScale(0.8,.8),
        CornerRadius = 0,
    })

    StudioLayout.CreateWindow("Notification", {
        Size = Pivot2D.FromScale(0.1,1),
        Pivot = Vector2.new(0,0.5),
        Position = Pivot2D.FromScale(0,0.5),
        Layer = 99999999,
        TopLevel = true
    })

    StudioLayout.CreateWindow("Inspector", {
        Name = "Inspector",
        Size = Pivot2D.FromScale(0.2,.5),
        Position = Pivot2D.FromScale(1,1),
        Pivot = Vector2.new(1,1),
        Layer = 3,
        CornerRadius = 0,
    })

    StudioLayout.CreateWindow("Explorer", {
        Name = "Tree",
        Size = Pivot2D.FromScale(0.2,.5),
        Position = Pivot2D.FromScale(1,0),
        Pivot = Vector2.new(1,0),
        CornerRadius = 0,
    })
    
    StudioLayout.CreateWindow("InsertObject", {
        Size = Pivot2D.FromScale(0.25,.25),
        Position = Pivot2D.FromScale(.5,1),
        Pivot = Vector2.new(0,0),
        Layer = 101,
        Modal = true,
        Closable = true,
        Name = "Insert Object"
    })
    
    StudioLayout.CreateWindow("Output", {
        Position = Pivot2D.FromScale(0.15,1),
        Size = Pivot2D.FromScale(0.65,.2),
        Pivot = Vector2.new(0,1),
        CornerRadius = 0,
    })

    StudioLayout.CreateWindow("ProjectConfig", {
        Size = Pivot2D.FromScale(0.5,0.6),
        Pivot = Vector2.new(0.5,0.5),
        Position = Pivot2D.FromScale(0.5,0.5),
        Layer = 500,
        Modal = true,
        Shadows = true,
        Closable = true,
        Name = "Project Configuration",
    })

    StudioLayout.CreateWindow("StudioConfig", {
        Size = Pivot2D.FromScale(0.5,0.6),
        Pivot = Vector2.new(0.5,0.5),
        Position = Pivot2D.FromScale(0.5,0.5),
        Layer = 500,
        Modal = true,
        Closable = true,
        Shadows = true,
        Name = "Editor Configuration",
    })

    StudioLayout.CreateWindow("Credits", {
        Size = Pivot2D.FromScale(0.5,0.6),
        Pivot = Vector2.new(0.5,0.5),
        Position = Pivot2D.FromScale(0.5,0.5),
        Layer = 500,
        Modal = true,
        Closable = true,
        Shadows = true,
        Name = "Credits",
    })

    StudioLayout.CreateWindow("ColorPicked", {
        Size = Pivot2D.FromScale(0.4,0.5),
        Pivot = Vector2.new(0.5,0.5),
        Position = Pivot2D.FromScale(0.5,0.5),
        Layer = 501,
        Modal = true,
        --Closable = true,
        Shadows = true,
        Name = "Color Picker",
    })

    StudioLayout.CreateWindow("Dialogs", {
        Size = Pivot2D.FromScale(0.4,0.3),
        Pivot = Vector2.new(0.5,0.5),
        Position = Pivot2D.FromScale(0.5,0.5),
        Layer = 500,
        Modal = true,
        --Closable = true,
        Shadows = true,
    })


    StudioLayout.CreateWindow("GradientMaker", {
        Size = Pivot2D.FromScale(0.5,0.3),
        Pivot = Vector2.new(0.5,0.5),
        Position = Pivot2D.FromScale(0.5,0.5),
        Layer = 500,
        --Closable = true,
        Shadows = true,
        Modal = true,
        Name = "Gradient Maker",
    })

    StudioLayout.CreateWindow("Toolbar", {
        Size = Pivot2D.FromScale(0.025,0.7),
        Pivot = Vector2.new(0,0.5),
        Position = Pivot2D.FromScale(0.005,0.4),
        Layer = 50,
        CornerRadius = 100,
    })
    
    StudioLayout.CreateWindow("Macros", {
        Position = Pivot2D.FromScale(0,1),
        Size = Pivot2D.FromScale(0.15,0.2),
        Pivot = Vector2.new(0,1),
        Name = "Macros"
    })

    -- TODO: Default visibility property
    StudioLayout.ToggleWindow(StudioLayout.GetHandle("Windows.InsertObject"), false)
    StudioLayout.ToggleWindow(StudioLayout.GetHandle("Windows.ProjectConfig"), false)
    StudioLayout.ToggleWindow(StudioLayout.GetHandle("Windows.StudioConfig"), false)
    StudioLayout.ToggleWindow(StudioLayout.GetHandle("Windows.Credits"), false)
    StudioLayout.ToggleWindow(StudioLayout.GetHandle("Windows.GradientMaker"), false)
    StudioLayout.ToggleWindow(StudioLayout.GetHandle("Windows.ColorPicked"), false)
    StudioLayout.ToggleWindow(StudioLayout.GetHandle("Windows.Dialogs"), false)

    if (not FLAGS.SecondRun) then
        StudioLayout.CreateWindow("Start", {
            Size = Pivot2D.FromScale(0.5,0.6),
            Pivot = Vector2.new(0.5,0.5),
            Position = Pivot2D.FromScale(0.5,0.5),
            Layer = 300,
            Modal = true,
            Shadows = true,
        })
    end

    --print(Runtime.Things.RenderRoot:GetDescendantTree())
    
    --[[StudioLayout.CreateWindow("Trollo",{
        Size = Pivot2D.FromScale(0.15,0.6),
        Pivot = Vector2.new(0.5,0.5),
        Position = Pivot2D.FromScale(0.5,0.5),
        Layer = 300,
        TopLevel = true,
        Shadows = true,
    })]]
end

function StudioLayout.Update(dt)
    for _, Handler in pairs(StudioLayout.Handles) do
        if Handler.Update then
            Handler.Update(dt)
        end
    end
end

return StudioLayout