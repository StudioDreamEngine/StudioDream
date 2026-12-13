-- General script utilities for the runtime
local ScriptUtil = {}
local Things = Runtime.Things

local LoadQueued = {}
local StartedScripts = false
local RunningScripts = false

local Bridge = require("Runtime.Backend.ScriptUtility.Bridge")
local PreProcessor = require("Runtime.Backend.ScriptUtility.Preprocessor")

ScriptUtil.BridgeProxy = Bridge.Proxy
ScriptUtil.Shared = {}

-- Run the script contents through the preprocessor, then loads the processed script into a function for use with script objects
function ScriptUtil.PreProcess(ScriptContent, ID)
    local ScriptContents = PreProcessor.ProcessScript(ScriptContent)

    -- Wrap contents in function, compile error handler
    local Contents = "return function()\n"..ScriptContents.."\nend"    
    local Function, Error = load(Contents, ID, "t", {})

    if (not Function) then
        print(Error)

        local FallbackFunc, Error2 = load([[
            return function()
                print("Failed to Compile ]]..ID..[[, see logs for details")
            end
        ]], ID, "t", {
            print = print,
            Error = Error
        })

        return FallbackFunc
    end

    return Function
end

function ScriptUtil.LoadScript(Script)
    RunningScripts = true
    Script:Load()
end

function ScriptUtil.DisconnectEvents()
    printVerbose("Connected Events:",Bridge.EventObjects)

    for _, Object in pairs(Bridge.EventObjects) do
        Object:Disconnect()
        table.clear(Object)
    end

    table.clear(Bridge.EventObjects)
end

-- Queue a script for loading, as we may not want to start scripts immediately
---@param Script BaseScript
function ScriptUtil.RequestLoad(Script)
    if StartedScripts then ScriptUtil.LoadScript(Script) return end

    printVerbose("Queued Script for loading")
    table.insert(LoadQueued, Script) 
end

function ScriptUtil.IsRunningScripts()
    return RunningScripts
end

--[[
    Start every currently queued script.
    
    once this is called, all future scripts will be started immediately after RequestLoad is called
]]
function ScriptUtil.StartScripts()
    StartedScripts = true

    print("Start")

    ---@param Queued BaseScript
    for _, Queued in pairs(LoadQueued) do ScriptUtil.LoadScript(Queued) end
    table.clear(LoadQueued)
end

function ScriptUtil.Reset()
    StartedScripts = false
    RunningScripts = false
    table.clear(LoadQueued)

    ScriptUtil.DisconnectEvents()
end

function ScriptUtil.StartedScripts()
    return StartedScripts
end

-- Returns a table of the global variables that a script will have on initialization, used as the env
function ScriptUtil.CreateGlobals(Script)
    return {
        Script = ScriptUtil.BridgeProxy(Script),
        Scheduler = Scheduler,

        Shared = ScriptUtil.Shared, -- im cryin

        string = string,
        table = table,
        tostring = tostring,
        tonumber = tonumber,
        print = function(...)
            --text = text or "Hello World! :D"
            local Rebuilt = {}

            for i,v in pairs({...}) do
                if type(v) == "table" then
                    local stringfunc = table.getToString(v)

                    table.insert(Rebuilt, (stringfunc and stringfunc or table.format)(v))
                else
                    table.insert(Rebuilt,tostring(v))
                end
            end

            local text = tostring(table.concat(Rebuilt,", "))
            local Output = "["..tostring(os.clock()).."] Root."..Script:GetPath()..":"..(debug.getinfo(2).currentline-1)..": "..text

            -- mikl why the fuck did you do it that way :sob:
            PrintCallback(Output)
            PrintOG(Output)
        end,
        math = math,
        pairs = pairs,
        time = function()
            return GlobalTick
        end,

        setmetatable = setmetatable,

        Root = ScriptUtil.BridgeProxy(Things.Root),
        Environment = ScriptUtil.BridgeProxy(Things.Root:GetEnvironment()),
        Lighting = ScriptUtil.BridgeProxy(Things.Root:FindFirstChild("Lighting")),
        Assets = ScriptUtil.BridgeProxy(Things.Root:FindFirstChild("Assets")),
        HUD = ScriptUtil.BridgeProxy(Things.Root:FindFirstChild("HUD")),

        Service = function(...)
            return ScriptUtil.BridgeProxy(Runtime.Services.Service(...))
        end,
        CreateThing = Runtime.Things.Create,
        GetThing = Runtime.Things.Get,

        pcall = pcall,
        xpcall = xpcall,

        Transform3D = Transform3D,
        Vector2 = Vector2,
        Vector3 = Vector3,
        Pivot2D = Pivot2D,
        Enum = Enum,
        Rect = Rect,
        Color = Color,
        Effect = Effect,
        GradientSequence = GradientSequence,
        loadstring = loadstring,

        ---@param Object RequirableScript
        require = function(Object)
            if Object:IsA("RequirableScript") then
                local Required = Object:Require()
                
                if (not Required) then
                    error("Cannot load requested module as it failed to compile")
                end

                return Required
            end
        end
    }
end

return ScriptUtil