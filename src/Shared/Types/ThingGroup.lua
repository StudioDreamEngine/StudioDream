local module = {}
module.__index = module

function module.new(Things)
    local self = setmetatable({},module)

    self.Things = Things or {}
    self.Type = "ThingGroup"

    self:Init()

    return self
end

function module:Init()
    for _,v in pairs(self) do
        self:SetupThing(v)
    end
end

function module:SetupThing(Thing)
    Thing.OnDestroy:ConnectOnce(function()
        self:RemoveThing(Thing)
    end)
end

function module:Clear()
    for i,v in pairs(self) do
        self:RemoveThing(v)
    end
end

function module:FindThing(Thing)
    return table.find(self.Things,Thing)
end

function module:AddThing(Thing)
    Utils.AssertType(Thing,"Thing")
    self:SetupThing(Thing)

    table.insert(self.Things,Thing)
end

function module:RemoveThing(Thing)
    Utils.AssertType(Thing,"Thing")

    table.removeValue(self.Things,Thing)
end

function module:__tostring()
    return "[Thing Group ("..#self..")]"
end

function module:__len()
    return table.length(self.Things)
end

function module:__pairs()
    return pairs(self.Things)
end

function module:Destroy()
    for i,v in pairs(self) do
        v:Destroy()
    end

    table.clear(self.Things)
    table.clear(self)
end

return module