---@class RuntimeService
local RuntimeService = {}
local Running = false

function RuntimeService:IsRunning() return Running end

-- Starts any scripts within the project, and also sends an event that can be used by other stuff in the runtime
-- This is called manually by the client
function RuntimeService:Start()
    Running = true
    Runtime.ScriptUtil.StartScripts()

    RuntimeService.OnRunning:Invoke()
end

-- Returns weither or not any user scripts are currently running
function RuntimeService:IsRunningScripts()
    return Runtime.ScriptUtil.IsRunningScripts()
end

function RuntimeService:Unload()
    Runtime.Project.Unload()
    local Orphans = Runtime.Things.Root:Clear()

    if #Orphans > 0 then
        warn("There are still orphaned objects, Project reload may be unsuccessful!")
    end
end

function RuntimeService:Stop()
    if Runtime.Project.IsLoadingProject then print("RuntimeService.Stop() called when project is being loaded") return end

    Running = false
    RuntimeService.Quitting:Invoke()

    Runtime.Things.Root:WarnResourceRemoval()

    RuntimeService:Unload()

    Runtime.Project.Reload()
    Runtime.Project.LoadedProject:Invoke()
end

-- Returns the current time since the game has started, calculated based of DeltaTime
function RuntimeService:GetGlobalTime()
    return GlobalTick
end

-- Returns the current unix time
function RuntimeService:GetUnixTime()
    return os.time()
end

-- Returns the current cpu time, as provided by os.clock
function RuntimeService:GetCpuTime()
    return os.clock()
end

-- Ignore the code blockout!! cus idk how to do services rn
function RuntimeService:Init()
    RuntimeService.OnStep = Signal:New("GameStep")
    RuntimeService.OnRunning = Signal:New("OnRunning")
    RuntimeService.Quitting = Signal:New("OnQuitting")
end

function RuntimeService.Update(dt)
    if Running then
        RuntimeService.OnStep:Invoke(dt)
    end
end

return RuntimeService