local Node = Object:extend()
local Things = Runtime.Things

function Node:new(CreationPath,Name,Type)
    Node.super.new(self)
    
    self.Path = CreationPath
    self.Name = Name
    self.Type = "FileNode"
    self.FileType = Type
    self.File = love.filesystem.read(CreationPath)
end

function Node:GetPath()
    return self.Path
end

function Node:Write(String)
    Utils.AssertType(String,"string")
    love.filesystem.write(self.Path,String)
end

function Node:__tostring()
    return "[".."FileNode ".."("..tostring(self:GetSize())..") ".."]"
end

function Node:Destroy()
    love.filesystem.remove(self.Path)
    table.clear(self)
end

function Node:GetDirectory()
    return string.gsub(self.Path,self.Name.."."..self.FileType)
end

function Node:GetData()
    local Data = love.filesystem.read(self.Path)
    return Data
end

function Node:GetSize()
    local _,Data = love.filesystem.read(self.Path)
    return Data
end

--[[function Node:Clone()
    local FileService = Runtime.Services.Service("FileService")

    FileService:CreateFileNode(self:GetDirectory(),self.Name.."(2)",self.Type)
end]]

return Node