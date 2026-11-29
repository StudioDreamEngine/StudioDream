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
local jolt = {}

jolt.JPH_Activation_Activate = 0
jolt.JPH_Activation_DontActivate = 1

function jolt.Load()
    joltLib = ffi.load(package.searchpath("libjoltc", package.cpath))

    local Header = love.filesystem.read("Shared/Packages/JoltPhys/Jolt.h")
    assert(Header, "Couldnt find joltC header")

    ffi.cdef(Header)
end

-- Create basic systems needed for jolt, as per the joltc hello world
function jolt.Init()   
    printVerbose("Initalizing jolt")
    jolt.Load()

    joltLib.JPH_RegisterDefaultAllocator()
    joltLib.JPH_SetTraceHandler(function(...)
        print("Trace handler unimplemented")
        print(...)
    end)

    joltLib.JPH_CreateFactory()
    joltLib.JPH_RegisterTypes()

    jolt.Allocator = joltLib.JPH_TempAllocatorImpl_Create(1 * 1024 * 1024)
    jolt.JobSystem = joltLib.JPH_JobSystemThreadPool_Create(nil)

    local bplInterface = joltLib.JPH_BroadPhaseLayerInterfaceTable_Create(2,2)
    joltLib.JPH_BroadPhaseLayerInterfaceTable_MapObjectToBroadPhaseLayer(bplInterface, 0,0);
    joltLib.JPH_BroadPhaseLayerInterfaceTable_MapObjectToBroadPhaseLayer(bplInterface, 1,1);

    local objectLayerPairFilter = joltLib.JPH_ObjectLayerPairFilterTable_Create(2);
    joltLib.JPH_ObjectLayerPairFilterTable_EnableCollision(objectLayerPairFilter, 0, 1);
    joltLib.JPH_ObjectLayerPairFilterTable_EnableCollision(objectLayerPairFilter, 1, 0);

    local objectVsBroadPhaseLayerFilter = joltLib.JPH_ObjectVsBroadPhaseLayerFilterTable_Create(bplInterface, 2, objectLayerPairFilter, 2)

    local EmptySettings = joltLib.JPH_EmptyShapeSettings_Create(jolt.ConvertType(Vector3.zero));
    jolt.EmptyShape = joltLib.JPH_EmptyShapeSettings_CreateShape(EmptySettings);

    jolt.DefaultSettings = ffi.new("JPH_PhysicsSystemSettings", {
        maxBodies = 1024,
        numBodyMutexes = 0,
        maxBodyPairs=1024,
        maxContactConstraints=1024,
        broadPhaseLayerInterface = bplInterface,
        objectVsBroadPhaseLayerFilter = objectVsBroadPhaseLayerFilter,
        objectLayerPairFilter = objectLayerPairFilter,
    })

    print("Jolt physics is Ready")
end

function jolt.NewPhysicsWorld()
    local PhysicsSystem = joltLib.JPH_PhysicsSystem_Create(jolt.DefaultSettings)
    local Interface = joltLib.JPH_PhysicsSystem_GetBodyInterface(PhysicsSystem)

    local World = {
        System = PhysicsSystem,
        Interface = Interface
    }

    function World.SetGravity(Gravity)
        joltLib.JPH_PhysicsSystem_SetGravity(World.System, jolt.ConvertType(Gravity))
    end

    return World
end

-- Convert StudioDream-format types
function jolt.ConvertType(Object, UseReal)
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

function jolt.CreateShape(ShapeType, Data)
    local Shape

    if ShapeType == "Box" then
        Shape = joltLib.JPH_BoxShape_Create(jolt.ConvertType(Data.Size), 0.05)
    --elseif ShapeType == "Sphere" then
    --elseif ShapeType == "Capsule" then
    --elseif ShapeType == "Mesh" then -- This type should only be used WHEN NEEDED. its probably not very performance friendly!
    else
        error("Unsupported Shape "..ShapeType)
    end
    
    return Shape and ffi.cast("const JPH_Shape*", Shape)
end

function jolt.MakeQuat()
    return ffi.new("JPH_Quat", {
        x = 0,
        y = 0,
        z = 0,
        w = 1
    })
end

function jolt.AddBody(World)
    local DefaultSettings = joltLib.JPH_BodyCreationSettings_Create3(
        ffi.cast("const struct JPH_Shape *", jolt.EmptyShape), -- Define body with no/empty shape so Drawable can handle changing of shape during runtime
        jolt.ConvertType(Vector3.new(0,0,0), true),
        nil,
        1,
        1
    )

    local Body = joltLib.JPH_BodyInterface_CreateAndAddBody(World.Interface, DefaultSettings, jolt.JPH_Activation_Activate)

    local BodyObject = {
        BodyID = Body,
        BodyPtr = joltLib.JPH_PhysicsSystem_GetBodyPtr(World.System, Body),
        World = World,
        Unrefed = false
    }

    function BodyObject.SetTransform(Transform)
        local Quaternion = ffi.new("JPH_Quat*")
        local Position = ffi.new("JPH_Vec3*")

        local DreamMatrix = Transform.Matrix
        local JoltMatrix = ffi.new("JPH_RMat4*")

        local Column1, Column2, Column3, Column4 = JoltMatrix.column[0], JoltMatrix.column[1], JoltMatrix.column[2], JoltMatrix.column3

        Column1[0], Column1[1], Column1[2], Column1[3] = DreamMatrix[1], DreamMatrix[2], DreamMatrix[3], DreamMatrix[4]
        Column2[0], Column2[1], Column2[2], Column2[3] = DreamMatrix[5], DreamMatrix[6], DreamMatrix[7], DreamMatrix[8]
        Column3[0], Column3[1], Column3[2], Column3[3] = DreamMatrix[9], DreamMatrix[10], DreamMatrix[11], DreamMatrix[12]
        Column4[0], Column4[1], Column4[2], Column4[3] = DreamMatrix[13], DreamMatrix[14], DreamMatrix[15], DreamMatrix[16]

        joltLib.JPH_Mat4_GetTranslation(JoltMatrix, Position)
        joltLib.JPH_Mat4_GetQuaternion(JoltMatrix, Quaternion)
        joltLib.JPH_BodyInterface_SetPositionAndRotation(BodyObject.World, BodyObject.BodyID, Position, Quaternion, jolt.JPH_Activation_Activate)
    end

    function BodyObject.GetTransform()
        local JoltMatrix = ffi.new("JPH_RMat4*")
        joltLib.JPH_Body_GetWorldTransform(BodyObject.Body, JoltMatrix)

        local Column1 = JoltMatrix.column[0]
        local Column2 = JoltMatrix.column[1]
        local Column3 = JoltMatrix.column[2]
        local Column4 = JoltMatrix.column3

        local Transform = Transform3D.FromMatrix(Dream.mat4(
            Column1.X, Column1.Y, Column1.Z, Column1.W, 
            Column2.X, Column2.Y, Column2.Z, Column2.W, 
            Column3.X, Column3.Y, Column3.Z, Column3.W, 
            Column4.X, Column4.Y, Column4.Z, Column4.W
        ))

        return Transform
    end

    return BodyObject
end

function jolt.ChangeBodyShape(Body, Shape)
    joltLib.JPH_BodyInterface_SetShape(Body.World.Interface, Body.BodyID, Shape, true, jolt.JPH_Activation_Activate)
end

-- Play it safe, destroy the body before adding it to a new physicssystem
function jolt.DestroyBody(Body)
    joltLib.JPH_BodyInterface_RemoveBody(Body.World.Interface, Body.BodyID)
    Body.Unrefed = true
end

function jolt.StepPhysicsWorld(DeltaTime, CollisionSteps, World)
    joltLib.JPH_PhysicsSystem_Update(World.System, DeltaTime, CollisionSteps, jolt.Allocator, jolt.JobSystem);
end

function jolt.Destroy()
    joltLib.JPH_UnregisterTypes()
    joltLib.JPH_DestroyFactory()
    joltLib.JPH_JobSystem_Destroy(jolt.JobSystem)
end

return jolt
