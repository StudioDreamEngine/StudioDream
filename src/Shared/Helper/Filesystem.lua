local Filesystem = {}

if love then
    Filesystem.getDirectoryItems = love.filesystem.getDirectoryItems
    Filesystem.getInfo = love.filesystem.getInfo
    Filesystem.read = love.filesystem.read
else -- Assume lfs
    local lfs = require("lfs")
    local cwd = lfs.currentdir().."/"

    function Filesystem.getDirectoryItems(Folder)
        local Files = {}

        for file in lfs.dir(cwd..Folder) do
            if file ~= ".." and file ~= "." then
                table.insert(Files, file)
            end
        end

        return Files
    end

    function Filesystem.read(Path)
        local file = io.open(cwd..Path, "r")

        if file then
            local data = file:read("*a")
            file:close()
            return data
        else
            print("invalid file")
        end
    end

    function Filesystem.getInfo(Path)
        local Attributes = lfs.attributes(cwd..Path)

        return {
            type = Attributes.mode
        }
    end
end

return Filesystem