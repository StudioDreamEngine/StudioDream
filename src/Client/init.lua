local Things = Runtime.Things
local RuntimeService = Runtime.Services.Service("RuntimeService") ---@class RuntimeService
Client = {}

--local StudioCamera

function Client.Init()
    -- Setup the client UI
    local EnvironmentViewport = Things.Create("Viewport3D") {
        Parent = Things.RenderRoot,
        Size = Pivot2D.FromScale(1,1),
    }

    local HudViewport = Things.Create("Viewport2D") {
        RenderContainer = Things.Root:GetHUD(),
        Name = "HudViewport",
        Backing = EnvironmentViewport,
        Pivot = Vector2.new(0.5,1),
        Position = Pivot2D.FromScale(0.5,1),
        Size = Pivot2D.FromScale(1,1),
        Layer = 2,
        Parent = Things.RenderRoot
    }

    Things.Root:SetEnvironmentViewport(EnvironmentViewport)
    Things.Root.HudViewport = HudViewport

    -- Commenting out for now, breaks if no icon is set or someth
    --[[if Runtime.Project.Config.Get("Icon") then
        local ResourceLoaded = Runtime.Resources.LoadResourceFromIdentifier(Runtime.Project.Config.Get("Icon"))
        local ActuallyImageData = Utils.TextureToImageData(ResourceLoaded)
        local Thing = ActuallyImageData
        love.window.setIcon(Thing)
    else
        local Thing = love.image.newImageData("/Assets/Icons/Client.png")
        love.window.setIcon(Thing)
    end]]

    --Utils.SetMode(Runtime.Project.Config.Get("WindowSize") or Vector2.new(1570,800),{resizable = (Runtime.Project.Config.Get("WindowResize") or false)})

    --StudioCamera = require("Client.StudioCamera")
    --StudioCamera.Init()

    if (not FLAGS.Independent) then
        Runtime.Things.Create("ImageButton") {
            Parent = Runtime.Things.RenderRoot,
            Size = Pivot2D.FromScale(0.05,0.05),
            Layer = 100,
            ScaleType = Enum.ScaleType.LockAspect,
            Resource = "Internal/Studio/TabIcons/Pause.png",
            Clicked = function()
                Runtime.RequestRestart("Studio")
            end
        }

        Runtime.Things.Create("ImageButton") {
            Parent = Runtime.Things.RenderRoot,
            Size = Pivot2D.FromScale(0.05,0.05),
            Position = Pivot2D.FromScale(0.05,0),
            Layer = 100,
            ScaleType = Enum.ScaleType.LockAspect,
            Resource = "Internal/Studio/TabIcons/RotIcon.png",
            Clicked = function()
                RuntimeService:Stop()
            end
        }

        HudViewport:SetSize(Pivot2D.FromScale(1,0.95))
    end

    -- 
    Runtime.Project.LoadedProject:Connect(function()
        local MainScene = Runtime.Project.Config.Get("MainScene")
        
        if MainScene then
            Runtime.Project.LoadEnviornment(MainScene)
        end

        RuntimeService:Start()
    end)

    -- No idea why i do this
    RuntimeService.Quitting:Connect(function()
        Runtime.Things.RenderRoot:ClearAllChildren()
    end)
    
end

function Client.Update(dt)
    --StudioCamera.Update(dt)
end

function Client.Render()
    
end

function Client.OnQuit()
    print("HELP!")
    Runtime.RequestRestart("Studio")
end

return Client