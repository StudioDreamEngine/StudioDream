Studio = {}

function Studio.Init()
    Studio.Data = require("Studio.Data")
    Studio.Data.Init()

    Studio.UI = require("Studio.UI")
    Studio.UI.Init()
end

function Studio.Update(dt)
    Studio.UI.Update(dt)
end

return Studio