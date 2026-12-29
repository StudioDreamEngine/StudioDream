local Scenes = {}

function Scenes.LoadScene(Name)
    if Scenes.LoadedScene then
        
    end

    Scenes.LoadedScene = require("Studio.UI.Scenes.Contains."..Name)
end

function Scenes.Create(Type,Properties) -- save on Scenes.LoadedScene.UIs, remove from there when deleted
    return Studio.UI.Components.CreateStyle(Type, Properties)
end

function Scenes.Init()
    Scenes.Utils = require("Studio.UI.Scenes.Utils")
    Scenes.Utils.Init()

    Scenes.LoadedScene = nil

end

function Scenes.Update(dt)

end

return Scenes