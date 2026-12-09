local Things = Runtime.Things
local Templates = {}

function Templates.GetTemplate(TemplateType)
    return Templates.Entries[TemplateType]()
end

function Templates.RootTemplate(Root)
    local HUD = Things.Create("HUD") {
        Name = "HUD",
        Parent = Root
    }

    local Lighting = Things.Create("Lighting") {
        Name = "Lighting",
        Parent = Root
    }

    local Assets = Things.Create("Assets") {
        Name = "Assets",
        Parent = Root
    }

    local DefaultSky = Runtime.Things.Create("Sky") {
        Parent = Runtime.Things.Root:FindFirstChild("Lighting")
    }

    Lighting:SetSky(DefaultSky)
end

function Templates.EnvTemplate()
    local Environment = Things.Create("Environment") {
        Name = "Environment"
    }

    local Camera = Runtime.Things.Create("Camera") {
        Parent = Environment
    }

    Runtime.Things.Create("Primitive") {
        Scale = Vector3.new(40,2,40),
        Position = Vector3.new(0,-10,0),
        Parent = Environment
    }

    Environment.Camera = Camera
    return Environment
end

function Templates.CreateRoot()
    -- Tree used for the project itself, this is what user scripts see
    ---@class Root
    local Root = Things.Create("Root", "Root") {
        Name = "Root"
    }

    local Viewport, WindowViewport

    if Runtime.Client then
        -- This is the internal tree used for the studio and client, blocked off from user scripts
        local RenderRoot = Things.Create("Root", "RenderRoot") { -- dumbass hack
            Name = "RenderRoot"
        }

        ---@module 'ViewportLite'
        Viewport = Things.Create("ViewportLite") {
            Name = "ViewportInternal",
            Parent = RenderRoot,
            BackgroundTransparency = 0,
            BackgroundColor = Color.new(0.2)
        }

        WindowViewport = Things.Create("ViewportLite") {
            Name = "ViewportWindow",
            IsWindow = true,
            Parent = RenderRoot
        }

        Runtime.Renderer.ViewportManager.SetViewports(Viewport, WindowViewport)
    end

    return Root, Viewport, WindowViewport
end

Templates.Entries = {
    Root = function()
        Templates.RootTemplate(Things.Root)
    end,
    Enviornment = Templates.EnvTemplate,
    Material = function()
        return Templates.DefaultMaterial
    end
}

return Templates