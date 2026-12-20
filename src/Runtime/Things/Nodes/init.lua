local Nodes = {}

--[[

    Hello!!! Nodes are mini-things that is only used to handle some things functionality! its more for organization 💕💕💕

]]

function Nodes.Init()
end

function Nodes:Type(Name)
    return require("Runtime.Things.Nodes.Types."..Name)
end

function Nodes:Create(Object,Type)    
    local Typed = self:Type(Type)
    local Mixel = Typed.new(Object)

    return Mixel
end

return Nodes