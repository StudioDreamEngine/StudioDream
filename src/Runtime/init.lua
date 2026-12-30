local Runtime = {}

Runtime.Things = require("Runtime.Things")
Runtime.Resources = require("Runtime.Resources")
Runtime.Renderer = require("Runtime.Renderer")

Runtime.FrameCap = 1/60

function Runtime.Init()
    Profiler.Init()
    Platform.Init("StudioDream")

    Runtime.Client = (love and true or false)
    Runtime.Server = not Runtime.Client

    print("Runtime Context: Client -",Runtime.Client,", Server -",Runtime.Server)

    if Runtime.Client then
        Runtime.Backend3D = Runtime.Renderer.Get3DBackend()

        Runtime.Backend2D = Runtime.Renderer.Get2DBackend()
        Runtime.Backend2D.ManageCompat()

        Runtime.Renderer.Init()
    else
        Runtime.Backend2D = {}
        Runtime.Renderer = {}
    end

    Runtime.Resources.Init()
    Runtime.Things.Init()

    -- init WindowManager here, as doing it in PostInit can fuck up the splash screen and resizing routines (for some reason)
    --Runtime.WindowManager = require("Runtime.Backend.WindowManager")
    --Runtime.WindowManager.Init()
end

Runtime.RestartRequested = false

function Runtime.RequestRestart(NextTarget)
    Runtime.RestartRequested = true

    love.event.restart({
        Runtime.ProjectFS.GetMount(),
        "--Target",
        NextTarget,
        "--SecondRun"
    })
end

function Runtime.PostInit()
    Runtime.Backend = require("Runtime.Backend")
    Runtime.Backend.Init()

    Runtime.Things.CreateApiDump()

    if Runtime.Client then
        Runtime.Backend3D.Init()
    end

    Runtime.Project = require("Runtime.Project")
    Runtime.Project.Init()
    Runtime.Project.SetupSignals()

    print("Finished PostInit")
end

function Runtime.GetMode()
    return FLAGS.Target
end

-- runs after the target is initalized
function Runtime.PostTarget(ProjectPath)
    printVerbose("Loading project:",ProjectPath)

    if ProjectPath then
        Runtime.Project.Load(ProjectPath)
    else
        Runtime.Project.LoadDefault()
    end
end

function Runtime.Render()
    Runtime.Renderer.Render()
end

function Runtime.Update(dt)
   -- Runtime.WindowManager.Update(dt)

    if Runtime.Backend then
        Runtime.Backend.Update(dt)
    end

    Runtime.Things.Update(dt)
end

function Runtime.OnCrash()
    local Path = Platform.GetDocuments().."/Recovery"

    NativeFS.createDirectory(Path)
    Runtime.Project.SaveTo(Path)
end

return Runtime