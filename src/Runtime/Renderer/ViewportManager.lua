-- Manages the rendering and creation of viewports and canvases
local ViewportManager = {}

local RootViewport ---@class ViewportLite
local WindowViewport

Rendered = 0

function ViewportManager.Init()
    ViewportManager.Viewports = {}
    ViewportManager.AdornViewports = {}

    LoveEvents.Resize:Connect(function(w,h)
        --printVerbose("Resize detected, Updating Window decorations...")
        ViewportManager.UpdateSize()
    end)
end

function ViewportManager.UpdateSize()
    local Size = Runtime.Backend2D.GetWindowSize()
    local WindowManager = Runtime.WindowManager

    WindowViewport:SetSize(Pivot2D.FromOffset(Size.X, Size.Y))

    if WindowManager.Bar.Enabled then
        Size = Size - (Vector2.yAxis * WindowManager.Bar.Height)

        WindowViewport:SetPosition(Pivot2D.FromOffset(-WindowManager.Padding, -WindowManager.Bar.Height - WindowManager.Padding))
        RootViewport:SetSize(Pivot2D.FromOffset(Size.X - WindowManager.Padding * 2, Size.Y - WindowManager.Padding * 2))
    else
        WindowViewport:SetPosition(Pivot2D.FromOffset(0,0))
        RootViewport:SetSize(Pivot2D.FromOffset(Size.X, Size.Y))
    end
end

-- Set the viewport that will be automatically presented to the main screen each frame
function ViewportManager.SetViewports(InRoot,InWindow)
    RootViewport = InRoot
    WindowViewport = InWindow
end

function ViewportManager.GetRendered()
    return Rendered
end

function ViewportManager.GetRootViewport()
    return RootViewport
end

-- Create a canvas object
function ViewportManager.CreateViewport(Viewport, Size, UseMSAA, UseBuffer)
    if Size.X < 10 or Size.Y < 10 then
        Size = Vector2.one * 2
    end

    local Canvas, Buffer, Stencil = Runtime.Backend2D.NewCanvas(Size, true, UseMSAA, UseBuffer)

    ViewportManager.Viewports[Viewport.UUID] = Viewport
    return Canvas, Buffer, Stencil--, Mask
end

function ViewportManager.UnregisterViewport(Viewport)
    ViewportManager.Viewports[Viewport.UUID] = nil
end

function ViewportManager.RenderDisplayElement(Element)
    Rendered = Rendered + 1
    --Profiler.Start("Draw "..Element.ClassName)
    Element:DrawStyle()
    --Profiler.End()
end

-- Render the contents of a 2d viewport
function ViewportManager.RenderViewport2D(Viewport, Buffer)
    Profiler.Start("Render 2D Viewport ("..Viewport.Name..", "..#Viewport.DisplayList.." Objects)")
    Runtime.Backend2D.CanvasCall(Viewport:GetCanvas(Buffer), function()
        if Viewport.Backing then
            ViewportManager.RenderCanvas(Viewport.Backing)
        end

        if Viewport:IsA("SurfaceViewport") then
            Runtime.Backend2D.DebugLabel(Viewport.MousePosition, "Position hit")
        end

        for _, Element in pairs(Viewport.DisplayList) do
            love.graphics.push()
            love.graphics.translate(Element.AbsolutePosition.X,Element.AbsolutePosition.Y)
            ViewportManager.RenderDisplayElement(Element)
            love.graphics.pop()
        end

        if Viewport.RenderClient then
            Viewport.RenderClient:Present()
        end
    end)
    Profiler.End()
end

-- Render the contents of a 3d viewport
function ViewportManager.RenderViewport3D(Viewport, Buffer)
    --Profiler.Start("Render 3D Viewport ("..Viewport.Name..")")
    Runtime.Backend2D.CanvasCall(Viewport:GetCanvas(Buffer), function()
        if Viewport.RenderContainer then
            Dream:prepare()

            local Camera = Viewport:GetCamera()
            Dream.camera = Camera and Camera.Drawable

            --Dream:draw(Runtime.Backend3D.GetAdorns())
            Dream:addLight(Runtime.Backend3D.SunLight)
            Dream:addLight(Runtime.Backend3D.MoonLight)
            Viewport:Present()
            Runtime.Backend3D.PresentAdorns()

            for i,v in pairs(Viewport.RenderContainer.Lights) do
                Dream:addLight(v.Light)
            end

            Dream:present(Camera and Camera.Drawable, Viewport.Canvases)

            for _, Element in pairs(Viewport.RenderContainer.DisplayList) do
                Element:Draw()
            end
        else
            love.graphics.printf("Runtime: No render target/container specified",0,Viewport.AbsoluteSize.Y/2,Viewport.AbsoluteSize.X,"center")
        end
    end)
    --Profiler.End()
end

function ViewportManager.RenderViewport(Viewport, Buffer)
    love.graphics.pushAll()

    if Viewport:IsA("Viewport2D") or Viewport:IsA("ViewportLite") then
        ViewportManager.RenderViewport2D(Viewport, Buffer)
    else
        ViewportManager.RenderViewport3D(Viewport, Buffer)
    end

    love.graphics.pop()
end

-- Render the canvas itself to the screen
function ViewportManager.RenderCanvas(Viewport)
    ViewportManager.RenderViewport(Viewport)
    Runtime.Backend2D.RenderCanvas(Viewport.ViewportCanvas)
end

function ViewportManager.GetMouseOffset()
    return -WindowViewport.Position.Offset
end

local ImageEyes = love.graphics.newImage("Assets/Templates/ImageEyes.png")

function ViewportManager.CreateAdornBillboard(Love2dImage,StartPos)
    local BillboardNode = Runtime.Nodes.Get("Billboard")
    local Billboard = {}

    Billboard.Drawable, Billboard.CanvasIdentifier = BillboardNode.CreateBillboard(Love2dImage)
    Billboard.Drawable.material:UpdateMaterial()

    Billboard.Position = StartPos or Vector3.new(0,0,0)

    Billboard.UUID = CreateUUID()

    Runtime.Backend3D.RegisterAdorn(Billboard.Drawable,Billboard.UUID)

    function Billboard:Update()
        local Env = Runtime.Things.Root:GetEnvironment()
        if Env then
            BillboardNode.UpdateTransform(Billboard, Billboard.Position, Env)
        end
    end

    function Billboard:Destroy()
        Runtime.Backend3D.UnregisterAdorn(Billboard.UUID)
        Billboard.Drawable.material = Billboard.Drawable.material:Destroy()
        table.clear(Billboard)
    end

    function Billboard:ChangeImage(Image)
        BillboardNode.ChangeCanvas(Billboard.Drawable,Image)
    end

    return Billboard
end

function ViewportManager.Render()
    Rendered = 0

    local WindowManager = Runtime.WindowManager

    if WindowManager.Bar.Enabled then
        WindowViewport.BackgroundColor = WindowManager.Color
        WindowViewport:Draw()
    end

    local ViewportOffset = -WindowViewport.Position.Offset

    love.graphics.translate(ViewportOffset.X, ViewportOffset.Y)
    love.graphics.draw(ImageEyes,0,0)
    RootViewport:DrawStyle()
end

return ViewportManager