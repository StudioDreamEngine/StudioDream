local Unpack = {}

function Unpack:UnpackService(CurrentService, ServiceTable)
    ServiceTable = require(ServiceTable)

    for i,v in pairs(ServiceTable) do
        if type(v)=="function" then
            CurrentService[i] = ServiceTable[i]
        end
    end
end

return Unpack