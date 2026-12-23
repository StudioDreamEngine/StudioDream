local FileService = {}

function FileService:CreateFileNode(AbsolutePath,Name,Type)
    local Node = self.FileNode()
    Node:new(AbsolutePath,Name,Type)

    return Node
end

function FileService:GetFile(PathWithFileName)
    local File = love.filesystem.getInfo(PathWithFileName)
    if File then
        local Splitted = string.split("C:/Users/Mikl/FileThing/Wow.dat","/")
        local All = string.split(Splitted[#Splitted],"%.")
        local Name = All[1]
        local Type = All[2]

        return self:CreateFileNode(PathWithFileName,Name,Type)
    end
end

function FileService:CreateFile(Path,Name,Type)

    Utils.AssertType(Path,"string")
    Utils.AssertType(Name,"string")
    Utils.AssertType(Type,"string")

    local AbsolutePath = Path.."/"..Name.."."..Type
    
    return self:CreateFileNode(AbsolutePath,Name,Type)
end

function FileService.Init()
    FileService.FileNode = require("Runtime.Backend.Services.FileService.FileNode")
end

function FileService:CreateDirectory(Path,Name)
    local Created = love.filesystem.createDirectory(Path.."/"..Name)
    return Created, Path.."/"..Name
end

function FileService:GetHomeDirectoryPath()
    return love.filesystem.getUserDirectory()
end

function FileService:GetDocumentsDirectoryPath()
	return self:GetHomeDirectoryPath().."/Documents"
end

function FileService:GetSaveDirectoryPath()
    return love.filesystem.getSaveDirectory()
end

return FileService