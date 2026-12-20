local ResourceService = {}

function ResourceService.Init() end

function ResourceService:GetScene(Identifier)
    return Runtime.Project.Scenes.LoadScene(Identifier)
end

function ResourceService:UnloadIdentifier(Identifier)
    return Runtime.Resources.UnregisterIdentifier(Identifier)
end

function ResourceService:GetIdentifierFromPath(Path)
    return Runtime.Resources.GetIdentifierIDFromPath(Path)
end

-- Loads a new scene as the current loaded enviornment, SceneID is an Identifier ID.
function ResourceService:ChangeScene(SceneID)
    Utils.AssertType(SceneID,"string")
    Runtime.Project.LoadEnviornment(SceneID)
end

-- Buffers

-- Create a buffer object and return its Identifier ID
function ResourceService:CreateBuffer(Data)
    return Runtime.Resources.CreateBuffer(Data).ID
end

-- Change the data being used by this buffer
function ResourceService:ChangeBufferReference(IdentifierID, NewReference)
    Runtime.Resources.ChangeBuffer(IdentifierID, NewReference)
end

--[[function ResourceService:LoadResourceFromIdentifier(Identifier)
    return Runtime.Resources.LoadResourceFromIdentifier(Identifer)
end]]

return ResourceService