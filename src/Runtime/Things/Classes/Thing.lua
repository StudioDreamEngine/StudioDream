-- Base class for things
local Things = Runtime.Things

---@class Thing: ClassicObject
local Thing = Object:extend()

local ObjectsCreated = 0

-- Fired as soon as the object is initally created
function Thing:new()
    --[[
        This is used for the engine type, its so that other stuff can know that THIS table is an instance/thing, 
        This is not needed for other classes, MIKL...!

        - Bloctans :3
    ]]
    self.Type = "Thing"
    self.OrphanedPath = "Created"

    -- Check if the object itself can be serialized
    self.Serializable = true

    -- Check if the object will be serialized by its parents
    self.TruelySerializable = true

    -- Heierarchy
    self.ParentChanged = Signal:New("ParentChanged")
    self.ChildrenChanged = Signal:New("ChildrenChanged")

    -- Change events
    self.PropertyChanged = Signal:New("SomethingChanged")
    self.AttributeChanged = Signal:New("AttributeChangedWow")

    self.OnDestroy = Signal:New("OnDestroy")

    self.Children = {}
    self.InterfaceChildren = {}

    self.Parent = nil ---@type Thing
    self.Parents = {}

    self.Unreferenced = false
    self.ShouldProcess = false
    self.Debug = false

    self.Scene = nil

    self.WasParented = false

    ObjectsCreated = ObjectsCreated + 1

    self.UUID = CreateUUID()
    self.NumericalID = ObjectsCreated

    self.Overrides = {}
    self.Attributes = {}

    self.PlaceholderSignals = {}
end

--[[
    Fired once the most basic parts of an object are initally configured (UUID, ClassName, API, Properties)
]]
function Thing:OnReady() end

-- Fired only during API dump and after inital creation
function Thing:DefineAPI()
    self.Proxy = Things.ObjectProxy.new()

    self.Proxy.Property("Thing Parent", "string Name", "boolean Debug")
    self.Proxy.PropertyAccess("Resource Scene")
    self.Proxy.PropertyAccess("string ClassName", "string UUID")
    
    self.Proxy.SetReadOnly("ClassName")
    self.Proxy.SetReadOnly("Scene")

    self.Proxy.TypeDef("Parent <table: Thing>")

    self.Proxy.Group("General", "Parent", "Name", "Debug", "Scene", "ClassName", "UUID")

    self.Proxy.Icon("Unkown")
    --self.Proxy.RegisterProxy("GetChildren", "GetDescendants")

    self.Proxy.Group("Attributes")
end

-- Called when ANY property updates
-- for mikl: i'd use the signal, but i specifically wanna listen for property changes from SetProperty!!!
function Thing:OnPropertyUpdate() end

function Thing:AddPlaceholderSignal(Signal)
    table.insert(self.PlaceholderSignals,Signal)
    return Signal
end

--[[
    OVERRIDES
    A override is basically a system for overriding a certain property with the values given by something else
    
    You can bind a override, which sets up a property to be used as a override
    Only one object is allowed to use a override at once

    Then you can set a override, which will allow you to change the property value, without changing the real one
    (ASSUMING you were the last object that binded to that property)

    if you want to use the override, OR the regular version (depending on if a constaint exists for the property), 
    you can do Thing:GetProperty(Property)

    the idea is that theres 2 behaviors for this on the class side:
        - Children: Binds contraints to the children of the objects parent
        - Parent: Binds overrides to the parent only
]]
function Thing:BindOverride(Object, Property)
    self.Overrides[Property] = {
        Object = Object,
        Value = nil
    }
end

function Thing:SetOverride(Object, Property, Value, DontUpdate)
    local Current = self.Overrides[Property]

    if Current and Current.Object == Object then
        Current.Value = Value

        if (not DontUpdate) then
            self.Proxy:OverrideUpdator()
        end
    elseif (not Current) then
        printVerbose("No binded override for "..Property.." override!")
    elseif Current.Object ~= Object then
        printVerbose("Object "..Object:GetPath().." Is attempting to override "..Property..", which is currently overridden by "..Current.Object:GetPath())
    end
end

function Thing:UnBindOverrides(Object)
    for Property, Data in pairs(self.Overrides) do
        if Data.Object.UUID == Object.UUID then
            self.Overrides[Property] = nil
        end
    end
end

function Thing:ResourceRemoval()
    -- nothin here
end

function Thing:GetPath()
    local String = self.Name

    self:GetParentCallback(function(Parent)
        String = Parent.Name.."."..String
    end)

    return String
end

function Thing:__tostring()
    return "\""..self.Name.."\": "..self.ClassName.." ("..self.UUID..")"
end

function Thing:FindOverrideOfType(Type)
    for _, Data in pairs(self.Overrides) do
        if Data.Object:IsA(Type) then
            return Data.Object
        end
    end
end

function Thing:SetAttribute(Name,Value)
    self.Attributes[Name] = Value
    self.Proxy.Property(Name.." "..type(Value))
    self.Proxy.Group("Attributes",Name)
end

function Thing:GetAttribute(Name)
    return self.Attributes[Name]
end

function Thing:RemoveAttribute(Name)
    self.Attributes[Name] = nil
end

function Thing:SetName(Name)
    if self.Name ~= Name and self:IsSerializable() then
        Runtime.Things.RequestTreeChange(self)
    end
    
    self.Name = Name
end

-- Get the property or the override for it
-- If you dont want the overriden property, dont use this
function Thing:GetProperty(Property)
    return (self.Overrides[Property] and self.Overrides[Property].Value) or self[Property]
end

function Thing:Destroy()
    Things.Remove(self)
end

--[[function Thing:WaitForChild(Name)
    local Time = 5
    while Time>=0 do   
        Scheduler.Yield(1)
        Time=Time-1
        if self:FindFirstChild(Name) then
            return self.Child[Name]
        end
    end
    assert(Name.." hasnt been found as a "..self.Name.." child.")
end]]

function Thing:Clone()
    local NewThing = Things.New(self.ClassName)

    local PropertyThings = {}

    for _, Child in pairs(self:GetChildren()) do
        local NewChild = Child:Clone()
        NewChild:SetParent(NewThing)
    end

    for Property,Val in pairs(self.Proxy.Accessible) do 
        if self.Proxy.Types[Property] then
            Type = self[Property]
            if Utils.TypeOf(Type) == "Thing" then
                PropertyThings[Property] = Type
            else
                Things.SetProperty(NewThing,Property,Type)
            end
        end
    end
    
    for Property,Value in pairs(PropertyThings) do
        Things.SetProperty(NewThing,Property,Value)
    end

    return NewThing
end

function Thing:FindFirstAncestorOfClass(Class)
    return self:GetParentCallback(function(Object)
        return Object:IsA(Class)
    end)
end

--[[
    In certain cases, we may get something like a non-proxied version of an object returned, 
    first off, this should never happen, if it does, tell bloctans

    but, if regular comparison isnt working, use this
]]
function Thing:Is(Thing2)
    return (Thing.UUID == Thing2.UUID)
end

function Thing:InTree()
    local InTree = false

    self:GetParentCallback(function(ParentThing)
        if ParentThing:IsA("Root") then
            InTree = true
        end
    end)

    return InTree
end

function Thing:GetParentCallback(Callback)
	local Parent = self
	
	repeat
        Parent = Parent.Parent

		-- We need to also be able to use the callback on the object iself
		if Parent then
            local CallbackResult = Callback(Parent)

            if CallbackResult then
			    return (Utils.TypeOf(CallbackResult) == "Thing") and CallbackResult or Parent
            end
		end
	until (not Parent)
	
	return Parent
end

function Thing:IsSerializable()
    local Serializable = false

    ---@param ParentThing Thing
    self:GetParentCallback(function(ParentThing)
        if (ParentThing.UUID == "Root") then
            Serializable = true
        end

        if (ParentThing.Scene) then
            Serializable = true
        end
    end)

    -- Return true if it is a scene
    if self.Scene then
        return true
    end

    -- HACK: This could probably be a part of GetParentCallback, and doesnt need to be hacked in like this.
    -- Return false if object itself isnt serializable
    if (not self.Serializable) or (not self.Parent) then
        return false
    end

    return Serializable
end

function Thing:CheckRecursion(NewParent)
    if (not NewParent) then return end

    if NewParent == self then
        return "Parent recursion: Attempted to parent to self"
    elseif NewParent:DescendantOf(self) then
        return "Parent recursion: Attempted to parent to descendant of self"
    end
end

-- Fired on inital parenting, might move to event later, called after ParentChanged and ChildrenChanged events are invoked
function Thing:OnInitalParent(NewParent) end

-- Remove child from object
function Thing:RemoveChild(Object)
    if self.Children[Object.UUID] then
        self.ChildrenChanged:Invoke(Enum.Hierachy.Removed, Object)
        self.Children[Object.UUID] = nil
    else
        print("Attempted to remove child "..tostring(Object).." from parent "..tostring(self)..", no child found.")
        print(debug.traceback())
    end

    table.removeValue(self.InterfaceChildren, Object)

    Object.Parent = nil
end

function Thing:RemoveParent(Parent)
    table.removeValue(self.Parents, Parent)
    Parent:RemoveChild(self)

    Runtime.Things.RequestTreeChange(self)

    if self.Scene then
        self.ShouldProcess = #self.Parents > 0
    end
end

--[[
    EXTENDING FROM THIS FUNCTION REQUIRES YOU TO HANDLE THIS SUPERFUNCTION IN A SPECIAL MANNER:
    Example:
        function Object:SetParent(NewParent)
            local CouldParent, Reason = Object.super.SetParent(self, NewParent)

            if CouldParent then 

            end -- Only needed if the following assumes that it could parent

            return CouldParent, Reason
        end   
]]
-- Sets the current parent of a thing
function Thing:SetParent(NewParent)
    local ParentType = Utils.TypeOf(NewParent)
    assert(ParentType == "Thing" or ParentType == "nil", "Invalid parent "..ParentType)

    local CouldRecurse = self:CheckRecursion(NewParent)

    if CouldRecurse then
        print(CouldRecurse)
        printVerbose(debug.traceback())

        return false, CouldRecurse
    end

    if type(NewParent) ~= "nil" and self.Unreferenced then
        warn("Re-parenting destroyed object, this could result in un-intended behavior")
    end

    self.OrphanedPath = self:GetPath()

    local OldParent

    -- Remove from old parent
    OldParent = self.Parent
    if OldParent then
        OldParent:RemoveChild(self)
    end

    -- Add to new parent
    if NewParent then
        NewParent.ChildrenChanged:Invoke(Enum.Hierachy.Added, self)
        NewParent.Children[self.UUID] = self

        if self:IsA("BaseGui") then
            table.insert(NewParent.InterfaceChildren, self)
        end
    end

    if (not self.Scene) then
        self.ShouldProcess = NewParent and true or false
        self.Parent = NewParent

        -- Currently we'll only handle tree changes if the object isnt a scene
        local Serializable = self:IsSerializable()

        if (NewParent == nil) and OldParent then
            Serializable = OldParent:IsSerializable()
        end

        -- The "NewParent:IsA("Root")" check here is to make sure that root objects are always requested for tree change, THIS SHOULD BE CHANGED LATER
        if Serializable then
            Runtime.Things.RequestTreeChange(self)
        end

        if self.Parent then
            self.Parent:UpdateInterfaceChildren()
        end
    else
        Runtime.Things.RequestTreeChange(self)
        self.ShouldProcess = true

        table.insert(self.Parents, NewParent)
        self.Parent = nil -- Set parent to nil
    end

    self.ParentChanged:Invoke()
    
    if (not self.WasParented) then self:OnInitalParent(NewParent) end
    self.WasParented = true

    return true
end

function Thing:DescendantOf(Object)
    return self:GetParentCallback(function(ParentObject)
        return ParentObject == Object
    end)
end

function Thing:IsA(ObjectType)
    local Type = Things.ClassDump[ObjectType] or Things.Type(ObjectType)
    local Result = self:is(Type)

    return Result
end

function Thing:GetChildren()
    return self.Children
end

function Thing:GetInterfaceChildren()
    return self.InterfaceChildren
end

local function SortFunc(a,b) return a.Layer < b.Layer end

function Thing:UpdateInterfaceChildren()
    table.sort(self.InterfaceChildren, SortFunc)
end

function Thing:OnRemove()
    self.Unreferenced = true
    self.OnDestroy:Invoke(self)
    
    for _,Signal in pairs(self.PlaceholderSignals) do
        if not Signal.AlreadyDisconnected then
            Signal:Disconnect()
        end
    end

    table.clear(self.PlaceholderSignals)

    self:SetParent()
    self.ShouldProcess = false -- Once we finally make it unreferenced, and set its parent, we can then safely disable it from being processed

    for _, Parent in pairs(self.Parents) do
        Parent:RemoveChild(self)
    end

    self.Parents = {}

    self:ClearAllChildren()
end

local function GetDescendantsImpl(Object, ReturnedDescendants)
    for _, Descendant in pairs(Object:GetChildren()) do
        table.insert(ReturnedDescendants, Descendant)
        GetDescendantsImpl(Descendant, ReturnedDescendants)
    end
end


function Thing:GetDescendants()
    local ReturnedDescendants = {}
    GetDescendantsImpl(self, ReturnedDescendants)
    return ReturnedDescendants
end

local function GetDescendantsTreeImpl(Object, Table)
    Table[Object.Name] = {}

    for _, Descendant in pairs(Object:GetChildren()) do
        GetDescendantsTreeImpl(Descendant, Table[Object.Name])
    end
end

function Thing:GetDescendantTree()
    local ReturnedDescendants = {}
    GetDescendantsTreeImpl(self, ReturnedDescendants)
    return ReturnedDescendants
end

-- TODO: Also, couldnt we just call DescendantOf on the Descendant to check if the thing is an ancestor?
-- Idk what is this supost to do so im leaving it like this!!
function Thing:AncestorOf(Descendant)
    for i,v in pairs(self:GetDescendants()) do
        if v == Descendant then
            return true
        end
    end

    return false
end

function Thing:FindFirstChildOfClass(Class)
    for ChildUUID,_ in pairs(self.Children) do
        local Child = Things.Get(ChildUUID)

        if Child:IsA(Class) then
            return Child
        end
    end
end

function Thing:GetChildrenByIsA(Class)
    local ReturnChild = {}

    for _,Child in pairs(self:GetChildren()) do
        if Child:IsA(Class) then
            table.insert(ReturnChild,Child)
        end
    end

    return ReturnChild
end

function Thing:FindFirstChild(Name)
    for ChildUUID,_ in pairs(self.Children) do
        local Child = Things.Get(ChildUUID)

        if Child.Name == Name then
            return Child
        end
    end
end

function Thing:ClearAllChildren(NameFilter)
    if NameFilter and type(NameFilter) == "string" then assert("ClearAllChildren filter needs to be a table of strings") end
    NameFilter = NameFilter or {}

    for ChildUUID, _ in pairs(self.Children) do
        local Child = Things.Get(ChildUUID)

        if Child and (not table.find(NameFilter, Child.Name)) then
            Child:Destroy()
        end
    end 
end

function Thing:PostUpdate() end
function Thing:Invalidate() end
function Thing:Update() end

return Thing