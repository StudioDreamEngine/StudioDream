--[[
    Builtin lua functions: 
        string, table, print, tostring, tonumber, math, pairs, time, setmetatable, pcall, xpcall, loadstring, require
        (Require uses an actual thing/instance object)

    StudioDream API:
        Scheduler: lua Scheduler, Shared/Helper/Signal.lua
        Shared: shared table between all running scripts
        Service: Grab services (defined in Runtime/Backend/Services)
            USAGE: local Mouse = Service("MouseService")
        CreateThing: Create an object in the scene, returns an object
            USAGE: local Object = CreateThing("Primitive") {
                Scale = Vector3.new(40,2,40),
                Position = Vector3.new(0,-10,0),
                Parent = Environment
            }
            
            The second argument is currently an optional UUID, however use with caution!
        GetThing: Advanced experimental function, use with caution, objects returned are NOT proxied
            USAGE: local Thing = GetThing("RenderRoot") -- Get the RenderRoot, which is always under the UUID "RenderRoot"
        Current Builtin types: 
            Transform3D, Vector2, Vector3, Pivot2D, Enum, Rect, Color, Effect, GradientSequence
            
    Builtin Object references:
        Script: Returns the object this script resource is running under
        Root: The root object, simillar to the roblox "game" global
        Environment, Lighting, Assets, HUD: Shortcuts to root children
]]

print("Hello World!")