local Scenes = {}

function Scenes.LoadScene(Name)
    if Scenes.LoadedScene then
        
    end

    Scenes.LoadedScene = require("Studio.UI.Data.Scenes."..Name)
end

function Scenes.Init()
    Scenes.LoadedScene = nil

end

function Scenes.Update(dt)

end

return Scenes