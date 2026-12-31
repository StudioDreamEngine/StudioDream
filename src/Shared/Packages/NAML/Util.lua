local Util = {}

---@param List table
function Util.SerializeList(List)
    return JSON.encode(List)
end

---@param List string
function Util.DeserializeList(List)
    return JSON.decode(List)
end

return Util