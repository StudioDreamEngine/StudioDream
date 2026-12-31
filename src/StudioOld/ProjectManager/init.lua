-- Handles the opening and saving of a project
local ProjectManager = {}
local RuntimeService = Runtime.Services.Service("RuntimeService") ---@class RuntimeService

local History = require("StudioOld.ProjectManager.History")

ProjectManager.AlreadyRunning = false

Runtime.Project.NotificationCallback = function(Message, Type)
    Studio.Layout.GetWindowHandle("Notification").Notify(Message,Type or "Info")
end

local CurrentProgress

-- Setup the loading dialog
function ProjectManager.SetupSignals()
    Runtime.Project.LoadingProject:Connect(function()
        local DialogWindow = Studio.Layout.GetWindowHandle("Dialogs")
        CurrentProgress = DialogWindow.CreateDialog("Progress")

        CurrentProgress:NextStage("Loading Project...")
    end)

    Runtime.Project.LoadedProject:Connect(function()
        if CurrentProgress then
            CurrentProgress:Destroy()
            CurrentProgress = nil

            Studio.Layout.ToggleWindow(Studio.Layout.GetWindowHandle("Dialogs"), false)
        end
    end)
end

function ProjectManager.FindRecoveryProject()
    local Path = Platform.GetDocuments().."/Recovery"
    local Info = NativeFS.getInfo(Path)

    if Info and Info.type == "directory" then
        return Path
    end
end

function ProjectManager.AddHistory()
    History.Add(Runtime.ProjectFS, Runtime.Project.Config.Get("Name"))
end

function ProjectManager.RemoveHistory(Path)
    History.Remove(Path)
end

-- Load a project
function ProjectManager.LoadProject(Callback)
    local Succeded = false
    Platform.OpenWithCallback("Load Project (sdc or sdp)", Enum.OpenDialog.File, function(ProjectPath)
        local Success = Runtime.Project.Load(ProjectPath)
        if Callback then Callback() end

        if Success then
            Succeded = true
            ProjectManager.AddHistory()
        else
            ProjectManager.RemoveHistory(ProjectPath)
        end
    end)
    return Succeded
end

-- Save the project to a new directory
function ProjectManager.SaveProjectTo(Callback)
    if ProjectManager.AlreadyRunning then return end
    
    Platform.OpenWithCallback("Save Project", Enum.OpenDialog.Folder, function(ProjectPath)
        Runtime.Project.SaveTo(ProjectPath)
        if Callback then Callback() end

        Utils.Warning("Please note that resources currently do not transfer between project") -- TODO: I think this is wrong now
    end)
end

function ProjectManager.RunStudioProject()
    if ProjectManager.AlreadyRunning then return end

    --Runtime.Project.SaveTo("")
    Runtime.Resources.ReloadResources()
    Runtime.Project.Save()
    Studio.EditorUI.Playtest.StartPlayline()
    RuntimeService:Start()

    ProjectManager.AlreadyRunning = true
end

function ProjectManager.StopStudioProject()
    if not ProjectManager.AlreadyRunning then return end
    
    Studio.Editor3D.SelectionManager.DeselectAll()
    Studio.EditorUI.Playtest.EndPlayline()
    Studio.History.Clear()
    RuntimeService:Stop()
    
    ProjectManager.AlreadyRunning = false
end

function ProjectManager.SaveProject()
    if ProjectManager.AlreadyRunning then return end

    local Success = Runtime.Project.Save()

    if Success then
        ProjectManager.AddHistory()
    end
end

function ProjectManager.PackageProject()
    Runtime.Project.Export()
end

function ProjectManager.NewProject(Name)
    local Directory = Platform.GetDocuments().."/"..Platform.PathFriendly(Name)
    
    Runtime.Project.CreateProject(Directory)
    Runtime.Project.Config.Set("Name",Name)
    Runtime.Project.Config.Set("WindowResize",true)

    ProjectManager.AddHistory()
end

return ProjectManager