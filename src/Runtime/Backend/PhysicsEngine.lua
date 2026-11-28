-- General utility functions for the physics engine
local PhysicsEngine = {}

-- this is evil broken (sorry windows)

-- Shape from mesh code, thanks to trusti for providing this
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

return PhysicsEngine
