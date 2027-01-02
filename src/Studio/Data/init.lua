local Data = {}

function Data.Init()
    Data.Unpack = require("Studio.Data.Unpack")

    Data.Configuration = require("Studio.Data.Configuration")
    Data.Configuration.Init()
    
    Data.Manager = require("Studio.Data.Manager")

    Studio.DataManager = Data.Manager
    Studio.Configuration = Data.Configuration
end

return Data