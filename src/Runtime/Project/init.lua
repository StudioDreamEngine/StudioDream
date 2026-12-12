-- Handles all things project-related
local Project = {}
local Resources = require("Runtime.Project.Resources")
local RootScene = require("Runtime.Project.RootScene")

local ProjectFS = Runtime.ProjectFS

Project.Scenes = require("Runtime.Project.Scenes")
Project.Config = require("Runtime.Project.Configuration")

Project.LoadDefault = RootScene.LoadDefault
Project.LoadEnviornment = RootScene.LoadEnviornment
Project.CreateScene = RootScene.CreateScene

Project.NotificationCallback = function(Message, Type) print(Message, Type) end

Project.IsLoadingProject = false

Project.SavingProject = Signal:New("ProjectSaved") -- Called when project as finished saving
Project.LoadedProject = Signal:New("ProjectLoaded") -- Called when project loading has ended
Project.LoadingProject = Signal:New("ProjectLoading") -- Called when project loading has started

Project.CurrentProjectPath = nil

function Project.Init()
    Project.LoadedProject:Connect(function()
        local DataStore = Runtime.Services.Service("DataService")
        DataStore.LoadProjectData()
    end)
end

function Project.SetupSignals()
    Project.Config.OnChange:Connect(function()
        love.window.setTitle(string.format("StudioDream %s - %s (%s)", VERSION_FULL, Runtime.Project.Config.Get("Name"), FLAGS.Target))
    end)
end

-- Unload the project and any resources
function Project.Unload()
    Runtime.Resources.Unload()
    RootScene.Unload()
end

-- Check if ProjectPath is valid, if so, Mount ProjectPath into ProjectFS
function Project.ValidateAndMount(ProjectPath)
    ProjectFS.UnmountProject() -- i dont like this

    if FLAGS.Independent then -- dumb way to do this perhaps, idk
        printVerbose("Independent flag set, Forcing load of project.sdp regardless of ProjectPath")
        local CouldMount = ProjectFS.MountProject("project.sdp", true)
        if (not CouldMount) then error("Failed to mount project.sdp") end

        return
    end

    assert(ProjectPath, "ProjectPath was blank!")

    local Info = NativeFS.getInfo(ProjectPath)
    ProjectPath = Platform.ParsePath(ProjectPath)

    -- Make sure project path is valid
    if (not ProjectPath) then
        return Shared.QueueAbort("Project doesnt seem to exist!")
    end

    -- Automatically point path to sdc if its a directory
    if Info and Info.type == "directory" then
        ProjectPath = ProjectPath.."Project.sdc"
        Info = NativeFS.getInfo(ProjectPath)
    end

    -- Check if project exists
    if (not Info) then
        return Shared.QueueAbort("Failed to load Project: "..ProjectPath)
    end

    -- Convert to a path object
    printVerbose("ProjectPath: "..ProjectPath)
    local ProjectPath = Path.new(ProjectPath)
    local RealPath

    printVerbose(ProjectPath)

    -- Check file type
    if ProjectPath.FileType == "sdc" then -- Unpackaged project
        RealPath = ProjectPath.ParentPath
    elseif ProjectPath.FileType == "sdp" then -- Packaged project
        RealPath = ProjectPath.FilePath
    else -- Unsupported/Invalid
        return Shared.QueueAbort("Invalid file type for project")
    end

    local CouldMount = ProjectFS.MountProject(RealPath)

    -- Final check that should never fail, may fail if it attempts to mount a path already mounted, but idk
    if not CouldMount then
        error("Failed to mount (CRITICAL), Its very possible this folder has already been mounted, or acts weirdly")
        return Shared.QueueAbort("Critical mount error")
    end
end

-- Get some useful information about the project, including its thumbnail and config.
function Project.GetSummary(ProjectPath)
    local BaseFS = Runtime.BaseFS
    local Mount = BaseFS.Mount(ProjectPath, "Summary")

    if (not Mount) then
        --Project.History.Remove(ProjectPath)
        return
    end

    if (not Mount.FileExists("Project.sdc")) then
        print("Project.sdc doesnt exist")
        Mount.Unmount()
        --Project.History.Remove(ProjectPath)
        return
    end

    local Config = Project.Config.Load(Mount)
    local IdentifierLookup = Resources.GetIdentifers(Mount)

    local Image = "Internal/Studio/EditorIcons/File_Not_Found.png"

    if Config and Config.Icon then
        local IconPath = IdentifierLookup[Config.Icon]

        if IconPath then
            local ImageData = Mount.ReadFile(IconPath)
            ImageData = Runtime.Resources.InitiateLoader("Image", ImageData)

            Image = Runtime.Resources.CreateBuffer(ImageData).ID
        end
    end

    printVerbose("Identifier Lookup for",ProjectPath..": ",IdentifierLookup)

    Mount.Unmount()

    return {
        Config = Config,
        ImageResource = Image
    }
end

function Project.EditName(NewName)
    -- Requires rewrite due to new MountFS system, not gonna do that rn tho
    --[[local ProjectDirectory = ProjectFS.GetMount()
    local NewDirectoryName = Platform.GetDocuments().."/"..NewName
    ProjectFS.SetMount(NewDirectoryName)
    Project.Config.Set("Name",NewName)
    local Success,Err = os.rename(ProjectDirectory,NewDirectoryName)

    if Success then
        Project.History.Remove(ProjectDirectory)
        Project.History.Add(ProjectFS, Project.Config.Get("Name"))
        Runtime.ChangeTitle()
        return true
    else
        return false
    end]]
end

-- Reload a project.
function Project.Reload()
    return xpcall(function()
        Project.IsLoadingProject = true
        Project.Unload()

        local Config = Project.Config.Load()
        if (not Config) then 
            Shared.QueueAbort("Project has not been loaded.")
            return
        end

        Resources.Load()
        RootScene.Load()

        Project.IsLoadingProject = false
    end, function(Error)
        return debug.traceback(Error)
    end)
end

-- Mount and then load a new project based off ProjectPath
function Project.Load(ProjectPath)
    local WasInvalid = Project.ValidateAndMount(ProjectPath)
    if WasInvalid then return end
    Project.LoadingProject:Invoke()
    Scheduler.Yield()

    local LoadProject = Profiler.Benchmark("Load Project")
    local Success, Message = Project.Reload()
    LoadProject.End()

    if (not Success) then
        print(Message)
        Shared.QueueAbort("Error while loading project: "..ProjectPath)
    end

    Project.CurrentProjectPath = ProjectPath
    Project.LoadedProject:Invoke()
    
    return true
end

-- Remount to a new directory and save project
function Project.SaveTo(ProjectPath)
    ProjectFS.ToggleQueueWrites(true) -- We dont need to do this, but Project.Save only saves resources if we're queuing writes and im too lazy
    Project.Save()
    ProjectFS.ApplyWrites(ProjectPath)
    ProjectFS.Remount(ProjectPath)
end

-- Create a new project
function Project.CreateProject(ProjectPath)
    NativeFS.createDirectory(ProjectPath)
    NativeFS.createDirectory(ProjectPath.."/Assets")
    NativeFS.createDirectory(ProjectPath.."/Scripts")

    ProjectFS.Remount(ProjectPath)

    local SceneID = Project.CreateScene("MainScene")
    Project.Config.Set("MainScene", SceneID) -- Also saves the config, so we dont need to worry about that before calling reload!!
    Project.Config.Set("EditorData", { -- I know we shouldnt have editor stuff here, but this is an exception
        Tabs = { SceneID }
    })

    -- Load the project itself
    local Success, Message = Project.Reload()

    if (not Success) then
        print(Message)
        Shared.QueueAbort("Error while creating project")
    end

    Project.LoadedProject:Invoke()

    ---- Now do our initial project save, as we have setup the project itself.
    Project.Save()
end

-- Take current project and package it into a zip file, returns the zip file as bytes
function Project.Package()
    local Zip = love.zip:newZip() ---@class LoveZip

    ProjectFS.ToggleQueueWrites(true) -- Refer to above function
    Project.Save()

    -- Manually write our writes to the ZIP
    local Writes = ProjectFS.GetWrites()

    Zip:_add("README", "Well atleast it works!\nThis is a PACKAGED version of a studiodream project.")

    for Path, Data in pairs(Writes) do
        Zip:_add(Path, Data)
    end

    ProjectFS.ToggleQueueWrites(false)

    return Zip:finish()
end

-- Take existing project and save to zip
function Project.Export()
    local TargetPath = Platform.GetDocuments().."/Export_"..Project.Config.Get("Name")..".sdp" -- TODO: python-like path system?
    NativeFS.write(TargetPath, Project.Package())
end

-- Save a project
function Project.Save()
    Project.NotificationCallback("Saving project...")

    if Project.IsLoadingProject then
        error("Cannot save project while another or the same project is being loaded")
        return
    end

    if not ProjectFS.GetMount() then 
        Project.NotificationCallback("Please first load a project first in order to save", "Error")
        return
    end

    if (not ProjectFS.IsWritable()) then
        Project.NotificationCallback("Project is read-only", "Error")
        return
    end

    local Success, Message = xpcall(function()
        Project.Config.Save()

        -- Only save resources if they're going somewhere else (we can check via queued writes)
        if ProjectFS.IsQueuingWrites() then
            printVerbose("Save resources")
            Resources.Save()
        end

        RootScene.Save()

        Project.SavingProject:Invoke()
    end, function(Error)
        return debug.traceback(Error)
    end)

    if (not Success) then
        print(Message)
        Shared.QueueAbort("Error while saving project")
        return
    else
        Project.NotificationCallback("Project saved!")
    end

    return true
end

return Project
