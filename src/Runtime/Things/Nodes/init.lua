local Nodes = {}

--[[

    Hello!!! Nodes are mini-things that is only used to handle some things functionality! its more for organization 💕💕💕

]]

function Nodes.Init()
end

local function GetType(Name)
    return require("Runtime.Things.Nodes.Types."..Name)
end

function Nodes.Get(Type)
    return GetType(Type)
end

function Nodes.Create(Type, Object)    
    local Typed = GetType(Type)()
    Typed:new(Object)

    return Typed
end

return Nodes