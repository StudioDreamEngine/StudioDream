---@diagnostic disable: cast-local-type, need-check-nil
local Root = Runtime.Things.Root

local RootScene = {}
local CurrentEnv

local LoadedScenes = {}

function RootScene.LoadDefault()
    Root:Clear()
    Runtime.Things.CreateTemplate("Root")

    RootScene.ConfigureTargets()
end

Runtime.Resources.UnloadedIdentifier:Connect(function(IdentifierID)
    if CurrentEnv and (IdentifierID == CurrentEnv.Scene) then
        RootScene.Unload()
    end
end)

function RootScene.UnloadEnviornment()
    if CurrentEnv.Parent then
        CurrentEnv:RemoveParent(Root)
    end
    
    CurrentEnv = nil

    RootScene.ConfigureTargets()
end

-- Load an enviornment from an IdentifierID
function RootScene.LoadEnviornment(IdentifierID)
    if (IdentifierID == Root.Scene) then
        print("Cannot load root scene as environment")
        return
    end

    if CurrentEnv then
        RootScene.UnloadEnviornment()
    end

    local Identifier

    if IdentifierID then
        Identifier = Runtime.Resources.GetIdentifierFromID(IdentifierID)
        assert(Identifier, "Cannot load scene: Invalid IdentifierID for requested scene")

        local Resource, _ = Runtime.Resources.GetResource(Identifier)
        Resource.Scene:SetParent(Root)

        CurrentEnv = Resource.Scene
        LoadedScenes[IdentifierID] = Resource.Scene
    end

    RootScene.ConfigureTargets()
    return Identifier
end

function RootScene.Unload()
    table.clear(LoadedScenes)

    if CurrentEnv then
        RootScene.UnloadEnviornment()
    end
end

-- Save the current enviornment
function RootScene.SaveEnviornment()
    local Project = Runtime.Project

    if CurrentEnv then
        Project.Scenes.SaveScene(CurrentEnv)
    else
        printVerbose("No enviornment scene is currently open")
    end
end

-- Create a scene file alongside the template enviornment
function RootScene.CreateScene(Name)
    local Project = Runtime.Project
    local IdentifierID = Runtime.Resources.GetOrCreateIdentifierID(Name..".sds")
                            
    local Scene = Runtime.Things.CreateTemplate("Enviornment")
    Scene.Scene = IdentifierID
    
    Project.Scenes.SaveScene(Scene)

    Scene:Destroy()
    Scene = nil

    Root:Collect() -- Destroying a scene object requires us to immediately collect

    return IdentifierID
end

-- Load the root scene into the project
function RootScene.Load()
    local Project = Runtime.Project
    Root:Clear()

    LoadedScenes = {}

    -- Get the identifier id for the root scene
    local IdentifierID = Project.Config.Get("RootScene")

    -- if there is one, load the resource thats there
    if IdentifierID then
        local Identifier = Runtime.Resources.GetIdentifierFromID(IdentifierID)
        Runtime.Resources.GetResource(Identifier, true)
    else
        printVerbose("No root scene found, is this a new project?")

        IdentifierID = Runtime.Resources.GetOrCreateIdentifierID("RootScene.sds")
        Root.Scene = IdentifierID

        RootScene.LoadDefault()
    end

    RootScene.ConfigureTargets()
end

-- Configure Hud and Environment viewports for new root scenes
function RootScene.ConfigureTargets()
    if Root.EnvironmentViewport and Root.HudViewport then
        print("Configuring targets")

        print(Root:GetEnvironment())

        Root.EnvironmentViewport:SetRenderContainer(Root:GetEnvironment())
        Root.HudViewport:SetRenderContainer(Root:GetHUD())
    end
end

-- Save the root scene alongside all loaded scenes to the project folder
function RootScene.Save()
    local Project = Runtime.Project

    RootScene.SaveEnviornment()

    for _, Scene in pairs(LoadedScenes) do
        Project.Scenes.SaveScene(Scene)
    end

    Project.Scenes.SaveScene(Root)
    Project.Config.Set("RootScene", Root.Scene)
end

return RootScene