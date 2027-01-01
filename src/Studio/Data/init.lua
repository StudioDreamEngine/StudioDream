local Data = {}

function Data.Init()
    Data.Unpack = require("Studio.Data.Unpack")

    Data.Settings = require("Studio.Data.Settings")
    Data.Settings.Init()
    
    Data.Manager = require("Studio.Data.Manager")
end

return Data