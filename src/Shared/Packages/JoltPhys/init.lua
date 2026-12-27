--[[
    Reference from Bullet

    function PhysicsEngine.ShapeFromMesh(m, size)
        local tm = Bullet.btTriangleMesh()

        local vs = m.vertices:getSize()
        local nvs = {}
        for i=1,vs do
            local v = m.vertices:get(i)
            nvs[i] = {x = v.x * size.X, y = v.y  * size.Y, z = v.z  * size.Z}
        end

        local fs = m.faces:getSize()
        local nfs = {}
        for i=1,fs do
            local v = m.faces:get(i)
            table.insert(nfs, {x = v.x, y = v.y, z = v.z})
        end

        local v1 = Bullet.btVector3(0, 0, 0)
        local v2 = Bullet.btVector3(0, 0, 0)
        local v3 = Bullet.btVector3(0, 0, 0)
        for _,v in pairs(nfs) do
            local p1 = nvs[v.x]
            local p2 = nvs[v.y]
            local p3 = nvs[v.z]
            v1:setValue(p1.x, p1.y, p1.z)
            v2:setValue(p2.x, p2.y, p2.z)
            v3:setValue(p3.x, p3.y, p3.z)
            tm:addTriangle(v1, v2, v3, true)
        end

        local cvs = Bullet.btConvexTriangleMeshShape(tm, true)
        cvs.meshDataReference = tm

        return cvs
    end
]]

local ffi = require("ffi")

---@diagnostic disable-next-line: param-type-mismatch
local joltLib
Jolt = {}

ffi.cdef("void free(void *ptr)")

Jolt.JPH_Activation_Activate = 0
Jolt.JPH_Activation_DontActivate = 1

function Jolt.Load()
    joltLib = ffi.load(package.searchpath("libjoltc", package.cpath))

    local Header = Filesystem.read("Shared/Packages/JoltPhys/Jolt.h")
    assert(Header, "Couldnt find joltC header")

    ffi.cdef(Header)
end

function Jolt.GetEmptyShape()
    return ffi.cast("struct JPH_Shape *", Jolt.EmptyShape)
end

local function ContactCallback(BodyID1, BodyID2, Event)
    local Success, Message = pcall(function()
        local Object1, Object2 = Runtime.Things.Get(BodyID1), Runtime.Things.Get(BodyID2)

        if Object1:IsA("Drawable3D") then
            Object1[Event]:Invoke(Object2)
        end

        if Object2:IsA("Drawable3D") then
            Object2[Event]:Invoke(Object1)
        end
    end)

    if (not Success) then
        warn("Failed to resolve contact callback: "..Message)
    end
end

-- Create basic systems needed for jolt, as per the joltc hello world
function Jolt.Init()   
    printVerbose("Initalizing jolt")
    Jolt.Load()

    joltLib.JPH_RegisterDefaultAllocator()
    joltLib.JPH_SetTraceHandler(function(...)
        
    end)

    joltLib.JPH_CreateFactory()
    joltLib.JPH_RegisterTypes()

    Jolt.Allocator = joltLib.JPH_TempAllocatorImpl_Create(1 * 1024 * 1024)
    Jolt.JobSystem = joltLib.JPH_JobSystemThreadPool_Create(nil)

    local bplInterface = joltLib.JPH_BroadPhaseLayerInterfaceTable_Create(1,1)
    joltLib.JPH_BroadPhaseLayerInterfaceTable_MapObjectToBroadPhaseLayer(bplInterface, 0,0);

    local objectLayerPairFilter = joltLib.JPH_ObjectLayerPairFilterTable_Create(1);
    joltLib.JPH_ObjectLayerPairFilterTable_EnableCollision(objectLayerPairFilter, 0, 0);

    local objectVsBroadPhaseLayerFilter = joltLib.JPH_ObjectVsBroadPhaseLayerFilterTable_Create(bplInterface, 2, objectLayerPairFilter, 2)

    local EmptySettings = joltLib.JPH_EmptyShapeSettings_Create(Jolt.ConvertTo(Vector3.zero));
    Jolt.EmptyShape = joltLib.JPH_EmptyShapeSettings_CreateShape(EmptySettings);

    Jolt.DefaultSettings = ffi.new("JPH_PhysicsSystemSettings", {
        maxBodies = 1024,
        numBodyMutexes = 0,
        maxBodyPairs=1024,
        maxContactConstraints=1024,
        broadPhaseLayerInterface = bplInterface,
        objectVsBroadPhaseLayerFilter = objectVsBroadPhaseLayerFilter,
        objectLayerPairFilter = objectLayerPairFilter,
    })

    Jolt.Procs = ffi.new("JPH_ContactListener_Procs", {
        OnContactValidate = function(...)
            return 1
        end,
        OnContactAdded = function(_, body1, body2, _, _)
            printVerbose("Contact Started")

            local _, BodyID1 = Jolt.GetBodyFromID(joltLib.JPH_Body_GetID(body1))
            local _, BodyID2 = Jolt.GetBodyFromID(joltLib.JPH_Body_GetID(body2))

            ContactCallback(BodyID1, BodyID2, "ContactStarted")
        end,
        OnContactRemoved = function(_, SubShapePair)
            printVerbose("Contact Stopped")

            local _, BodyID1 = Jolt.GetBodyFromID(SubShapePair.Body1ID)
            local _, BodyID2 = Jolt.GetBodyFromID(SubShapePair.Body2ID)

            ContactCallback(BodyID1, BodyID2, "ContactStopped")
        end,
        OnContactPersisted = function(...) end
    })

    joltLib.JPH_ContactListener_SetProcs(Jolt.Procs)

    print("Jolt physics is Ready.")
end

function Jolt.NewPhysicsWorld()
    local UUID = ffi.string(CreateUUID())

    local PhysicsSystem = joltLib.JPH_PhysicsSystem_Create(Jolt.DefaultSettings)
    local Interface = joltLib.JPH_PhysicsSystem_GetBodyInterface(PhysicsSystem)
    local ContactListener = joltLib.JPH_ContactListener_Create(ffi.cast("void *",UUID))

    joltLib.JPH_PhysicsSystem_SetContactListener(PhysicsSystem, ContactListener)

    local World = {
        System = PhysicsSystem,
        Interface = Interface,
        ContactListener = ContactListener,
        UUID = UUID
    }

    function World:SetGravity(Gravity)
        joltLib.JPH_PhysicsSystem_SetGravity(World.System, Jolt.ConvertTo(Gravity))
    end

    return World
end

-- Convert StudioDream-format types
function Jolt.ConvertTo(Object, UseReal)
    if Object.Type == "Vector3" then -- Convert a list-based Vector3 to a jolt vector3
        local VectorType = UseReal and "JPH_RVec3" or "JPH_Vec3"
        local Vector = ffi.new(VectorType, {
            x = Object.X,
            y = Object.Y,
            z = Object.Z
        })
    
        return Vector
    end
end

function Jolt.ConvertFrom(Object, Type)
    if Type == "Vec3" then
        return Vector3.new(
            Object.x,
            Object.y,
            Object.z
        )
    end
end

function Jolt.CreateShape(ShapeType, Data)
    local Shape

    printVerbose("Creating collider w/ shape:",ShapeType)

    if ShapeType == "Box" then
        Shape = joltLib.JPH_BoxShape_Create(Jolt.ConvertTo(Data.Size), 0.05)
    elseif ShapeType == "Sphere" then
        Shape = joltLib.JPH_SphereShape_Create((Data.Size:Magnitude()/2) * 1.2)
    elseif ShapeType == "Capsule" then
        Shape = joltLib.JPH_CapsuleShape_Create(Data.Size.Y/2, (Vector2.new(Data.Size.X, Data.Size.Z):Magnitude())/2)
    --[[elseif ShapeType == "Mesh" then -- Please never let me write ffi interface code again - bloctans
        local DreamMesh = Data.Mesh
        local Size = Data.Size

        print(Size)

        local VertexSize = DreamMesh.vertices:getSize()
        local FaceSize = DreamMesh.faces:getSize()

        local Vertices = ffi.new("JPH_Vec3[?]", VertexSize)

        for i = 1,VertexSize do
            local v = DreamMesh.vertices:get(i)

            local Vec3 = ffi.new("JPH_Vec3", {
                x = v.x,-- * Size.X,
                y = v.y,-- * Size.Y,
                z = v.z-- * Size.Z
            })

            Vertices[i-1] = Vec3
        end

        local Faces = ffi.new("JPH_IndexedTriangle[?]", FaceSize)

        for i = 1,FaceSize do
            local v = DreamMesh.faces:get(i)

            local Tri = ffi.new("JPH_IndexedTriangle", {
                i1 = v.x - 1,
                i2 = v.y - 1,
                i3 = v.z - 1,
                materialIndex = 0,
                userData = 0
            })

            Faces[i-1] = Tri
        end

        local ShapeSettings = joltLib.JPH_MeshShapeSettings_Create2(Vertices, VertexSize, Faces, FaceSize)
        Shape = joltLib.JPH_MeshShapeSettings_CreateShape(ShapeSettings)

        print("New mesh collider")]]

        Shape = joltLib.JPH_SphereShape_Create(Data.Size:Magnitude()/2)
    else
        warn("Unsupported Shape "..ShapeType..", defaulting to sphere.")
        Shape = joltLib.JPH_SphereShape_Create(Data.Size:Magnitude()/2)
    end
    
    return Shape and ffi.cast("const JPH_Shape*", Shape)
end

function Jolt.MakeQuat()
    return ffi.new("JPH_Quat", {
        x = 0,
        y = 0,
        z = 0,
        w = 1
    })
end

local function BodyPtr(BodyObject)
    return ffi.cast("struct JPH_Body*", BodyObject.BodyPtr)
end

Jolt.IdentifierLookup = {}

function Jolt.AddBody(World, Dynamic)
    local DefaultSettings = joltLib.JPH_BodyCreationSettings_Create3(
        ffi.cast("const struct JPH_Shape *", Jolt.EmptyShape), -- Define body with no/empty shape so Drawable can handle changing of shape during runtime
        Jolt.ConvertTo(Vector3.new(0,0,0), true),
        nil,
        2,
        0
    )

    local Body = joltLib.JPH_BodyInterface_CreateAndAddBody(World.Interface, DefaultSettings, Jolt.JPH_Activation_Activate)

    local BodyObject = {
        BodyID = Body,
        BodyPtr = joltLib.JPH_PhysicsSystem_GetBodyPtr(World.System, Body),
        World = World,
        Unrefed = false
    }

    function BodyObject:GetVelocity()
        local Velocity = ffi.new("JPH_Vec3")
        joltLib.JPH_Body_GetLinearVelocity(BodyPtr(BodyObject), Velocity)

        return Jolt.ConvertFrom(Velocity, "Vec3")
    end

    function BodyObject:SetIdentifier(UUID)
        Jolt.IdentifierLookup[BodyObject.BodyID] = {
            Body = BodyObject,
            ObjectID = UUID
        }
    end

    function BodyObject:SetVelocity(Velocity)
        local JoltV = Jolt.ConvertTo(Velocity)

        joltLib.JPH_Body_SetLinearVelocity(BodyPtr(BodyObject), ffi.cast("const JPH_Vec3*", JoltV))
        BodyObject:Activate()
    end

    function BodyObject:GetAngularVelocity()
        local AngularVelocity = ffi.new("JPH_Vec3")
        joltLib.JPH_Body_GetAngularVelocity(BodyPtr(BodyObject), AngularVelocity)

        return Jolt.ConvertFrom(AngularVelocity, "Vec3")
    end

    function BodyObject:SetAngularVelocity(Velocity)
        local JoltA = Jolt.ConvertTo(Velocity)

        return joltLib.JPH_Body_SetAngularVelocity(BodyPtr(BodyObject), JoltA)
    end

    function BodyObject:SetTransform(Transform)
        local Quaternion = ffi.new("JPH_Quat")
        local Position = ffi.new("JPH_Vec3")

        local DreamMatrix = Transform.Matrix
        local JoltMatrix = ffi.new("JPH_Mat4")

        local Column1, Column2, Column3, Column4 = JoltMatrix.column[0], JoltMatrix.column[1], JoltMatrix.column[2], JoltMatrix.column[3]

        Column1.x, Column2.x, Column3.x, Column4.x = DreamMatrix[1], DreamMatrix[2], DreamMatrix[3], DreamMatrix[4]
        Column1.y, Column2.y, Column3.y, Column4.y = DreamMatrix[5], DreamMatrix[6], DreamMatrix[7], DreamMatrix[8]
        Column1.z, Column2.z, Column3.z, Column4.z = DreamMatrix[9], DreamMatrix[10], DreamMatrix[11], DreamMatrix[12]
        Column1.w, Column2.w, Column3.w, Column4.w = DreamMatrix[13], DreamMatrix[14], DreamMatrix[15], 1.0

        local AsPointer = ffi.cast("JPH_Mat4*", JoltMatrix)

        joltLib.JPH_Mat4_GetTranslation(AsPointer, Position)
        joltLib.JPH_Mat4_GetQuaternion(AsPointer, Quaternion)

        local RealPosition = ffi.new("JPH_RVec3")
        RealPosition.x = Position.x
        RealPosition.y = Position.y
        RealPosition.z = Position.z

        --joltLib.JPH_BodyInterface_SetPosition(BodyObject.World.Interface, BodyObject.BodyID, RealPosition, jolt.JPH_Activation_Activate)
        joltLib.JPH_BodyInterface_SetPositionAndRotation(BodyObject.World.Interface, BodyObject.BodyID, RealPosition, ffi.cast("const struct JPH_Quat*", Quaternion), Jolt.JPH_Activation_Activate)
    end

    function BodyObject:AddForce(Vector)
        local JoltF = Jolt.ConvertTo(Vector)

        joltLib.JPH_BodyInterface_AddForce(BodyObject.World.Interface, BodyObject.BodyID, JoltF)
    end

    function BodyObject:AddTorque(Vector)
        local JoltF = Jolt.ConvertTo(Vector)

        joltLib.JPH_BodyInterface_AddTorque(BodyObject.World.Interface, BodyObject.BodyID, JoltF)
    end

    function BodyObject:SetDynamic(Dynamic, Object)
        joltLib.JPH_Body_SetMotionType(ffi.cast("struct JPH_Body *", BodyObject.BodyPtr), Dynamic and 2 or 0)
    end

    function BodyObject:Activate()
        joltLib.JPH_BodyInterface_ActivateBody(BodyObject.World.Interface, BodyObject.BodyID)
    end

    function BodyObject:GetTransform()
        local JoltMatrix = ffi.new("JPH_RMat4")
        joltLib.JPH_Body_GetCenterOfMassTransform(BodyObject.BodyPtr, JoltMatrix)

        local Column1 = JoltMatrix.column[0]
        local Column2 = JoltMatrix.column[1]
        local Column3 = JoltMatrix.column[2]
        local Column4 = JoltMatrix.column[3]

        local Transform = Transform3D.FromMatrix(Dream.mat4(
            Column1.x, Column2.x, Column3.x, Column4.x,
            Column1.y, Column2.y, Column3.y, Column4.y,
            Column1.z, Column2.z, Column3.z, Column4.z,
            Column1.w, Column2.w, Column3.w, 1.0
        ))

        return Transform
    end

    return BodyObject
end

function Jolt.GetBodyFromID(BodyID)
    local Result = Jolt.IdentifierLookup[BodyID]

    if Result then
        return Result.Body, Result.ObjectID 
    end
end

function Jolt.ChangeBodyShape(Body, Shape)
    print(Shape)

    joltLib.JPH_BodyInterface_SetShape(Body.World.Interface, Body.BodyID, Shape, true, Jolt.JPH_Activation_DontActivate)
end

-- Play it safe, destroy the body before adding it to a new physicssystem
function Jolt.DestroyBody(Body)
    print("Remove body")

    Jolt.IdentifierLookup[Body.BodyID] = nil

    joltLib.JPH_BodyInterface_RemoveAndDestroyBody(Body.World.Interface, Body.BodyID)
    table.clear(Body)
    Body.Unrefed = true
end

function Jolt.DestroyWorld(World)
    joltLib.JPH_PhysicsSystem_Destroy(World.System)
    joltLib.JPH_ContactListener_Destroy(World.ContactListener)
end

function Jolt.DestroyShape(Shape)
    joltLib.JPH_Shape_Destroy(ffi.cast("struct JPH_Shape *", Shape))
end

function Jolt.StepPhysicsWorld(DeltaTime, CollisionSteps, World)
    joltLib.JPH_PhysicsSystem_Update(World.System, DeltaTime, CollisionSteps, Jolt.Allocator, Jolt.JobSystem);
end

function Jolt.Destroy()
    joltLib.JPH_UnregisterTypes()
    joltLib.JPH_DestroyFactory()
    joltLib.JPH_JobSystem_Destroy(Jolt.JobSystem)
end

return Jolt
