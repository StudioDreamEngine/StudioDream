-- idk what to call this
-- basically stores all api related stuff, icons, if an object is creatable, etc etc

local PrimitiveTypes = {
    string = "string",
    number = "number",
    table = "table",
    boolean = "boolean",
}

return { new = function()
    ---@class ObjectProxy
    local ObjectProxy = {}

    ObjectProxy.Creatable = false
    ObjectProxy.Duplicatable = true
    ObjectProxy.ExplorerIcon = "Square"

    ObjectProxy.Serializable = {}
    ObjectProxy.Accessible = {}

    ObjectProxy.Attributes = {}

    ObjectProxy.Types = {}
    ObjectProxy.Groups = {}

    ObjectProxy.Proxies = {}
    ObjectProxy.Overrides = {}

    --[[
        (All of the indexes in a validation clause will internally be shared accross all types)

        TypeDefs = {
            CornerRadius = {
                number = { -- The index is the basic type, checked via the type() function
                    Predicate = function(v) return v < 10 end -- example predicates, these are supplied seperately from a typedef
                    Range = [0,10]
                },
                table = { -- Whats in the table are "validation clauses", these are extra things that can be added as we go which narrow down the validation for these
                    Type = "Corners" -- In this case, the table needs a type of "corners" in its table.
                }
            },
            SquareAxis = {
                string = {
                    Enum = Enum.SquareAxis -- enum to check the string with
                },
            }
        }

        Defining a typedef
            Proxy.TypeDef("CornerRadius <number: Range 0-10, table: Corners>")   
            Proxy.TypeDef("SquareAxis <string: Enum SquareAxis>")    
    ]]
    ObjectProxy.TypeDefs = {}

    ObjectProxy.Enums = {}

    ObjectProxy.ReadOnly = {}

    ObjectProxy.Description = "No Description"
    ObjectProxy.Category = "Nothin"

    ObjectProxy.IconTint = Color.new(1)
    -- Register a function that returns a list of objects
    --[[function ObjectProxy.RegisterProxy(...)
        for i, v in pairs({...}) do
            ObjectProxy.Proxies[v] = true
        end
    end]]
    
    -- Virtuals for Info functions
    function ObjectProxy.OverrideUpdator() end

    -- Code reuse.... 
    -- Fucking hell cant do shit in this codebase

    local function ProcessProperty(Table, Property)
        local Split = string.split(Property, " ")
        local Name, Type = nil, "undefined"

        if #Split > 1 then
            local SplitType = string.split(Split[1], "%.")

            Name = Split[2]
            Type = SplitType[1]

            if SplitType[2] then
                ObjectProxy.Enums[Name] = Enum[SplitType[2]]
            end
        else
            Name = Property
        end

        Table[Name] = true
        ObjectProxy.Types[Name] = Type

        local PrimitiveType = PrimitiveTypes[Type]

        if PrimitiveType then
            ObjectProxy.TypeDefs[PrimitiveType] = {}
        end
    end

    local function ProcessDef(Def, TargetTable)
        local Primitive, Options = string.match(Def, "(%a+): ([%w ]+)")
        if (not Primitive) then Primitive = Def end

        local TypeTable = {}

        if Options and string.find(Options, "Enum ") then
            local SplitEnum = string.split(Options, " ")

            TypeTable.Enum = SplitEnum[2]
        else
            TypeTable.Type = Options
        end

        TargetTable[Primitive] = TypeTable
    end

    local function ProcessTypeDef(TypeDef)
        local Property, Defs = string.match(TypeDef, "(%a+) <([^>]+)>")
        Defs = string.split(Defs, ", ")

        ObjectProxy.TypeDefs[Property] = {}

        for _, Value in pairs(Defs) do
            ProcessDef(Value, ObjectProxy.TypeDefs[Property])
        end
    end

    function ObjectProxy.SetCategory(Name)
        ObjectProxy.Category = Name
    end

    function ObjectProxy.SetIconColor(NewColor)
        ObjectProxy.IconTint = NewColor
    end

    function ObjectProxy.Icon(Icon)
        ObjectProxy.ExplorerIcon = Icon
    end

    function ObjectProxy.Describe(Desc)
        ObjectProxy.Description = Desc
    end
    
    function ObjectProxy.SetReadOnly(...)
        for _,Property in pairs({...}) do
            ObjectProxy.ReadOnly[Property] = true
        end
    end

    function ObjectProxy.IsReadOnly(Property)
        return ObjectProxy.ReadOnly[Property]
    end

    function ObjectProxy.GetTypeDef(Property)
        return ObjectProxy.TypeDefs[Property]
    end

    function ObjectProxy.TypeDef(...)
        for _,Value in pairs({...}) do
            ProcessTypeDef(Value)
        end
    end

    function ObjectProxy.RemoveProperty(...)
        for _,Name in pairs({...}) do
            local FoundGroup = ObjectProxy.FindInGroup(Name)
            ObjectProxy.Types[Name] = nil
            ObjectProxy.Accessible[Name] = nil
            ObjectProxy.Serializable[Name] = nil
            if ObjectProxy.Attributes[Name] then
                table.clear(ObjectProxy.Attributes[Name])
            end
            if FoundGroup then
                table.remove(ObjectProxy.Groups[FoundGroup],table.find(ObjectProxy.Groups[FoundGroup],Name))
            end
        end
    end

    -- Add a property that can be serialized and used by scripts
    function ObjectProxy.Property(...)
        ObjectProxy.PropertyAccess(...)
        ObjectProxy.PropertySerialize(...)
    end

    function ObjectProxy.Attribute(Property, Attribute, Value)
        if (not ObjectProxy.Attributes[Property]) then
           ObjectProxy.Attributes[Property] = {} 
        end

        ObjectProxy.Attributes[Property][Attribute] = Value or true
    end

    function ObjectProxy.MakeCreatable()
        ObjectProxy.Creatable = true
    end

    function ObjectProxy.MakeNotCreatable()
        ObjectProxy.Creatable = false
    end

    function ObjectProxy.MakeNonDuplicatable()
        ObjectProxy.Duplicatable = false
    end

    -- Add an accessible only property
    function ObjectProxy.PropertyAccess(...)
        for i, v in pairs({...}) do
            ProcessProperty(ObjectProxy.Accessible, v)
        end
    end

    -- Add an serializable only property
    function ObjectProxy.PropertySerialize(...)
        for i, v in pairs({...}) do
            ProcessProperty(ObjectProxy.Serializable, v)
        end
    end

    function ObjectProxy.FindInGroup(Property)
        for GroupName,GroupTable in pairs(ObjectProxy.Groups) do
            for _,Name in pairs(GroupTable) do
                if Name == Property then
                    return GroupName
                end
            end
        end
    end

    function ObjectProxy.Group(Group, ...)
        if (not ObjectProxy.Groups[Group]) then
            ObjectProxy.Groups[Group] = {}
        end

        for i, v in pairs({...}) do
            table.insert(ObjectProxy.Groups[Group], v)
        end
    end

    function ObjectProxy.Info(InInfo)
        for i, v in pairs(InInfo) do
            ObjectProxy[i] = v
        end
    end

    function ObjectProxy.IsAccessible(Property)
        return ObjectProxy.Accessible[Property]
    end

    -- For now, if its both accessible and serializable, its writable
    --[[function ObjectProxy.IsWritable(Property)
        return ObjectProxy.Accessible[Property] and ObjectProxy.Serializable[Property]
    end]]

    return ObjectProxy
end }