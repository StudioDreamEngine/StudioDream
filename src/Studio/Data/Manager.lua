local DataManager = {}

local BUILTIN = "Studio/Data/"
local CUSTOM = "StudioCustom/"

local function BuildPaths(Namespace, Name)
    return BUILTIN..Namespace.."/"..Name..".json", CUSTOM..Namespace.."/"..Name..".json"
end

local function AttemptDecode(Data)
    return Data and JSON.decode(Data) or nil
end

function DataManager.Init()
    love.filesystem.createDirectory("StudioCustom")
end

function DataManager.Get(Namespace, Name)
    local AsBuiltin, AsCustom = BuildPaths(Namespace, Name)

    AsBuiltin = love.filesystem.read(AsBuiltin)
    AsCustom = love.filesystem.read(AsCustom)

    return AttemptDecode(AsCustom or AsBuiltin)
end

function DataManager.Save(Namespace, Name, Table)
    local _, AsCustom = BuildPaths(Namespace, Name)

    love.filesystem.createDirectory(CUSTOM..Namespace)

    love.filesystem.write(AsCustom, JSON.encode(Table))
end

function DataManager.List(Namespace, AsPaths)
    local AsBuiltin, AsCustom = BuildPaths(Namespace, Name)
    
    local Builtins = love.filesystem.getDirectoryItems(AsBuiltin)
    local Customs = love.filesystem.getDirectoryItems(AsCustom)

    return table.combine(Builtins, Customs)
end

return DataManager