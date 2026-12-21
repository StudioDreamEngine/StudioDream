-- I dont like the organization of this much...
local Things = {} ---@class Things

-- AllThings doesnt roll off the tounge as well
local Objects = setmetatable({}, {
    __mode = 'v'
})

local Classes = {}

Things.API = {}
Things.ClassDump = {} -- Copy of classes for stuff such as IsA

Things.Benchmarks = {}

Things.TreeChanged = Signal:New("HierachyChanged")

local Templates
local Invalidated = 0

function Things.Init()
    Classes = Utils.LoadModules("Runtime/Things/Classes/")
    Templates = require("Runtime.Things.Templates")

    Things.ObjectProxy = require("Runtime.Things.ObjectProxy")
    
    Runtime.Mixins = require("Runtime.Things.Mixins")
    Runtime.Nodes = require("Runtime.Things.Nodes")

    Templates.DefaultMaterial = Things.New("Material", "DefaultMaterialObject")

    printVerbose("Creating root tree")
    Things.Root, Things.RenderRoot, Things.WindowRoot = Templates.CreateRoot()
    Things.FireTreeChange = false
end

function Things.GetDefaultMaterial()
    return Templates.DefaultMaterial
end

function Things.GetTemplates()
    return Templates
end

function Things.ResetBenchmark(Name)
    Things.Benchmarks[Name] = 0
end

function Things.AddBenchmark(Name, Value)
    if (not Things.Benchmarks[Name]) then
        Things.Benchmarks[Name] = 0
    end

    Things.Benchmarks[Name] = Things.Benchmarks[Name] + Value
end

function Things.GetBenchmark(Name)
    return Things.Benchmarks[Name] or 0
end

function Things.CreateApiDump()
    printVerbose("Creating API Dump...")
    for Class, _ in pairs(Classes) do
        local Success, Message = pcall(function()
            local ClassObject = Things.Type(Class) ---@class Thing
            Things.ClassDump[Class] = ClassObject

            ClassObject = ClassObject()
            ClassObject:DefineAPI()
            
            Things.API[Class] = ClassObject.Proxy
        end)

        if (not Success) then
            print(Message)
            error("Failed to create API dump for "..Class..", make sure the class is properly formatted, error reported in log.")
        end
    end
end

function Things.CreateTemplate(TemplateType) return Templates.GetTemplate(TemplateType) end

function Things.ClearRoot()
    for _, Object in pairs(Things.Root:GetChildren()) do
        if Object.Serializable then
            Things.Remove(Object)
        end
    end
end

function Things.SetDebugObject(Object) Things.DebugObj = Object end
function Things.GetObjects() return Objects end
function Things.RequestTreeChange(From) Things.FireTreeChange = From end

function Things.Type(ThingType) 
    assert(Classes[ThingType], "Invalid type ("..ThingType..")")
    return require(Classes[ThingType])
end

function Things.ExtendPlus(SuperType,HyperType)
    local Class = Things.Type(SuperType):extend(HyperType and Things.Type(HyperType):extend() or nil)
    --print(Class)
    return Class
end

function Things.Extend(SuperType, HyperType)
    local Class = Things.Type(SuperType):extend()
    
    if HyperType then
        return Things.Implement(Class, HyperType)
    else
        return Class
    end
end

-- Copy over the functions from an object into this object
function Things.Implement(Class, Type)
    Class.hyper = {}

    for Name, Function in pairs(Things.Type(Type)) do
        if type(Function) == "function" then
            Class.hyper[Name] = Function
        else
            print("Thing class "..Type.." has non-function value called "..Name..", this will become an error in the future.")
        end
    end
end

--[[function Things.ValidateType(Object, Property, Value)
    local PropertyType = Object.Proxy.Types[Property]
    local HasEnum = Object.Proxy.Enums[Property]
    local ValueType = Utils.TypeOf(Value)

    if ValueType ~= PropertyType and (not HasEnum) then
        print("Invalid type "..ValueType.." for "..Property)
    end
end]]

function Things.ValidateType(Object,Index,Value)
    local TypeDef = Object.Proxy.GetTypeDef(Index)
    local PrimitiveType = type(Value)
    local EngineType = Utils.TypeOf(Value)

    if PrimitiveType == EngineType then -- If both are primitive types (aka lua types: string, number, etc)
        return true
    end

    if TypeDef and TypeDef[PrimitiveType] then -- Checks if the primitive type of value is in TypeDef table
        local TypeDefTable = TypeDef[PrimitiveType]

        if TypeDefTable.Type == EngineType then -- Checks if the TypeDef primitive table type is equal to the Value EngineType
            return true
        elseif TypeDefTable.Enum and Enum[TypeDefTable.Enum].NameFromValue(Value) then -- Checks if the TypeDef primitive table given enum has the given value
            return true
        end
    else
        return true
    end

    return false
end

function Things.ValidateReadOnly(Object,Index)
    if Object.Proxy.IsReadOnly(Index) then
        return false
    else
        return true
    end
end

---@param Object Thing
function Things.SetProperty(Object, Index, Value)

    if not Things.ValidateReadOnly(Object,Index) then
        local ErrorString = "This property is for read only!"
        return false, ErrorString
    end

    local HasSetter = Object["Set"..Index]
    --[[local CopiedValue

    if type(Value) == "table" and Value:Copy then
        CopiedValue = Value:Copy()
    else
        CopiedValue = Value
    end]]

    if not Things.ValidateType(Object, Index, Value) then
        local ErrorString = "Given type has not been accepted to the validation!"
        print("Error while setting "..Index.." to "..tostring(Value)..": "..ErrorString)

        return false, ErrorString
    end

    if HasSetter then
        xpcall(function()
            HasSetter(Object, Value)
        end, function(Error)
            print("Failed set property "..Index.." for: "..Object.."! "..Error)
        end)
    else
        Object[Index] = Value
    end

    -- on the update of ANY property
    if Object.OnPropertyUpdate then
        Object:OnPropertyUpdate()
    end
end

function Things.SetPropertyMassive(Objects, Index, Value)
    xpcall(function()
        for _, Object in pairs(Objects) do
            if Object.Proxy.Serializable[Index] then
                Things.SetProperty(Object, Index, Value)
            end
        end
    end, function(Error)
        print(debug.traceback("Failed set massive property " .. Index .. ": " .. Error))
    end)
end

function Things.IsPropertiesTheSame(Things, CheckProperty)
    local FirstVal = Things[1] and Things[1][CheckProperty]
    for _, Thing in pairs(Things) do
        if Thing[CheckProperty] ~= FirstVal then
            return nil
        end
    end
    return FirstVal
end

-- Luawiz create instance code
function Things.Create(Object, UUID)
    Object = (type(Object) == "string" and Things.New(Object, UUID) or Object)

    return function(Properties)
        for Index, Value in pairs(Properties) do
            if Utils.TypeOf(Object[Index]) == "Signal" then
                Object[Index]:Connect(Value)
            else
                Things.SetProperty(Object, Index, Value)
            end
        end

        return Object
    end
end

function Things.CollectOrphans()
    local ScriptOrphans, Orphans = {}, {}

    for _, Object in pairs(Objects) do
        if (Object.Unreferenced) then
            table.insert(Orphans, Object.OrphanedPath.." ("..Object.ClassName..")")
        elseif (not Object.Parent) then
            table.insert(ScriptOrphans, Object.OrphanedPath.." ("..Object.ClassName..(Object.Scene and ", Scene" or "")..")")
        end
    end

    return ScriptOrphans, Orphans
end

function Things.LogInvalidation()
    Invalidated = Invalidated + 1
end

function Things.New(ThingType, CustomUUID)
    local Start = love.timer.getTime()

    ---@class Thing
    local Thing = Things.Type(ThingType)()
    Thing:new()
    Thing:DefineAPI()

    assert(Thing.UUID, ThingType.." is not a thing! did you forget to call the superfunctions?")

    Thing.Name = ThingType
    Thing.ClassName = ThingType

    if CustomUUID then
        Thing.UUID = CustomUUID
    end

    Thing:OnReady()

    local Proxy = setmetatable({
        Proxied = true,
        ProxyMessage = "This object is proxied, thus it's contents will not show up here"
    }, {
        __metatable = getmetatable(Thing),
        __index = Thing,
        __tostring = function (t)
            return Thing.Name..": "..Thing.ClassName.." ("..Thing.UUID..")"
        end,
        __newindex = function (_, k, v)
            if Thing[k] ~= v then
                Thing.PropertyChanged:Invoke(k,v)
            end

            Thing[k] = v
        end
    })

    assert(not Objects[Proxy.UUID], "UUID Collision ("..Proxy.UUID..")! Make sure the CustomUUID isnt colliding with another object in the scene. Otherwise, this isnt good!!")

    Objects[Proxy.UUID] = Proxy

    Things.AddBenchmark("CreateObject", love.timer.getTime()-Start)
    
    return Proxy
end

function Things.Get(UUID)
    return Objects[UUID]
end

function Things.Remove(Thing)
    Thing:OnRemove()
end

function Things.GetCount()
    local ScriptOrphans, Orphans = Things.CollectOrphans()

    return {
        Objects = table.length(Objects),
        Invalidated = Invalidated,
        Orphans = "("..#Orphans..") "..table.concat(Orphans, ", "),
        ScriptOrphans = "("..#ScriptOrphans..") "..table.concat(ScriptOrphans, ", "),
    }
end

function Things.UpdatePass(Name, dt, Function)
    Profiler.Start(Name.." Pass")

    for _, Thing in pairs(Objects) do
        --[[
            HACK (i think)
            Fixes issue where things can still update even when not parented,
            Presumably we'd fix this by figuring out what causes that in the first place, 
            but this works too - Bloctans
        ]]
        if Thing.ShouldProcess then
            --Profiler.Start("Update "..Thing.ClassName)
            if Function then
                Function(Thing)
            else
                Thing[Name](Thing, dt)
            end
            --Profiler.End()
        end
    end

    Profiler.End()
end

function Things.Update(dt)
    Things.ResetBenchmark("PhysicsTime")

    Invalidated = 0

    Profiler.Start("Things - Update")
    Things.UpdatePass("Update", dt) -- LEAK: Check trello
    Things.UpdatePass("Invalidate", dt)
    Things.UpdatePass("PostUpdate", dt)
    Profiler.End()
    
    if Things.FireTreeChange then
        print("Tree Change: "..Things.FireTreeChange:GetPath())
        Things.TreeChanged:Invoke()
        Things.FireTreeChange = false
    end
end

return Things