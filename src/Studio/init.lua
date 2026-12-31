Studio = {}

function Studio.Init()
    Studio.DataManager = require("Studio.DataManager")
    Studio.DataManager.Init()

    Studio.SettingsManager = require("Studio.SettingsManager")
    Studio.SettingsManager.Init()

    Studio.UI = require("Studio.UI")
    Studio.UI.Init()
end

function Studio.Update(dt)
    Studio.UI.Update(dt)
end

return Studio