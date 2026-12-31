Studio = {}

local UI

function Studio.Init()
    UI = require("Studio.UI")
    UI.Init()
end

function Studio.Update(dt)
    UI.Update(dt)
end

return Studio