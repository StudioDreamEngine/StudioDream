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
        Runtime.Things.Create("TextButton") {
            Parent = Runtime.Things.RenderRoot,
            Size = Pivot2D.FromScale(0.1,0.1),
            Layer = 999,
            Text = "Go back to studio",
            Clicked = function()
                Runtime.RequestRestart("Studio")
            end
        }
    end

    Runtime.Things.Create("TextButton") {
        Parent = Runtime.Things.RenderRoot,
        Size = Pivot2D.FromScale(0.1,0.1),
        Position = Pivot2D.FromScale(0,0.1),
        Layer = 999,
        Text = "Test reload",
        Clicked = function()
            RuntimeService:Stop()
        end
    }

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