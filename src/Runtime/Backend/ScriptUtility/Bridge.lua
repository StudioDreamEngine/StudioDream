--[[
    Welcome to the sixth layer of metatable hell
    Black magic brought to you by bloctans :3

    Makes a metatable wrapper around an object that allows for a more user-friendly experience (such as directly accessing children)
]]
local Bridge = {}

local function CheckProxied(Instance)
    if (not Instance.Proxied) then -- Temporary catch
        print("Indexing non-proxied thing")
        print(debug.traceback())
    end
end

local function BridgeCreator(Table, k, v)
    if k == "Type" then return end

    if Utils.TypeOf(Table) == "Thing" then -- Custom creator if the table is a thing
        CheckProxied(Table)

        local ThingProxy = Runtime.Things.Get(Table.UUID) -- Get the ThingProxy in the case the function is using a non-proxied object
        Runtime.Things.SetProperty(ThingProxy, k, v)
    else
        Table[k] = v
    end
end

local function ProxyFunction(OldFunction, ...)
    local Results = table.pack(OldFunction(...))

    -- When the table is packed, it ignores any nil args, so for unpacking to
    -- work we have to nil any indexes that arent nil. 
    -- (persumably internally when you nil an index it isnt actually removed until the next collection round but idk)
    --[[for i = 1, Result.n do 
        if (not Result[i]) and (type(Result[i]) ~= "boolean") then 
            Result[i] = nil 
        end 
    end]]

    local NewResults = {}

    for i, Result in pairs(Results) do
        local NewResult = Result

        if Utils.IsType(Result, "table[Thing]") then
            for _, v in pairs(Result) do
                table.insert(NewResult, Bridge.Proxy(v))
            end
        elseif type(Result) == "table" and Result.Type then
            NewResult = Bridge.Proxy(Result)
        end

        NewResults[i] = NewResult
    end

    return unpack(NewResults)
end

local function ProxyThing(Instance, Key)
    CheckProxied(Instance)

    local Value = Instance[Key]

    if (not Value) then -- Assume child
        local Child = Instance:FindFirstChild(Key)

        return Bridge.Proxy(Child)
    elseif type(Value) == "function" then
        return function(ObjectSelf,...)
            ObjectSelf = Instance -- HACK: Nasty hack to get functions working

            return ProxyFunction(Value, ObjectSelf, ...)
        end
    else
        return Bridge.Proxy(Instance[Key])
    end
end

local function ProxyObject(Object)
    local Type = Utils.TypeOf(Object)

    if Type == "function" then -- Custom proxy for function
        return function(...) return ProxyFunction(Object, ...) end
    else
        return Object
    end
end

Bridge.EventObjects = {}

local function ProxySignal(Signal)
    local SignalMethods = {}

    function SignalMethods:Connect(...)
        local EventObject = Signal:Connect(...)
        table.insert(Bridge.EventObjects, EventObject)

        return EventObject
    end

    function SignalMethods:ConnectDeferred(...)
        local EventObject = Signal:ConnectDeferred(...)
        table.insert(Bridge.EventObjects, EventObject)

        return EventObject
    end

    function SignalMethods:ConnectOnce(...)
        local EventObject = Signal:ConnectOnce(...)
        table.insert(Bridge.EventObjects, EventObject)

        return EventObject
    end

    return SignalMethods
end

function BridgeIndexer(Table, k)
    if Utils.TypeOf(Table) == "Thing" then -- Custom proxy if the table is a thing
        return ProxyThing(Table, k)
    elseif Utils.TypeOf(Table[k]) == "Signal" then
        return ProxySignal(Table[k])
    else -- Otherwise, return regular proxied object
        return ProxyObject(Table[k])
    end
end

-- Apply the functionality of the bridge to an object (TODO: Document this hell)
function Bridge.Proxy(Table, Script)
    if type(Table) == "table" then
        local Metatable = getmetatable(Table)

        return setmetatable({
            Bridged = "This is a bridged object, you cannot look into the contents of bridged objects directly",
        }, {
            __index = function (_,k)
                return BridgeIndexer(Table, k)
            end,
            __newindex = function (_, k, v)
                BridgeCreator(Table, k, v)
            end,
            __pairs = function()
                return pairs(Table)
            end,
            __metatable = (Utils.TypeOf(Table) ~= "Thing") and Metatable -- fix for vectors losing their metatable status
        })
    else
        return Table
    end
end

return Bridge