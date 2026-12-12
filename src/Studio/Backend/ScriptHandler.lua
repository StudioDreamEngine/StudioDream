---@class StudioScriptHandler
local ScriptHandler = {}

local AllowedExecutableTypes = {"exe"}
local ConfiguredEditor

local StarterScript = love.filesystem.read("Assets/Template.lua")

function ScriptHandler.ConfigureEditor()
    local Dialog = Studio.Components.SimpleDialog("You currently do not have a configured editor, press ok to assign one.", function()
        Platform.OpenWithCallback(
            "Configure an Editor", 
            Enum.OpenDialog.File,
            ScriptHandler.ValidateEditor
        )
    end)

    Dialog.OnClose:Wait()
    print("Closed")
end

function ScriptHandler.ConfigureOrValidateEditor()
    ConfiguredEditor = Studio.SettingsManager.Get("CodeEditor") -- Re-sync setting
    printVerbose("Configured Editor: "..(ConfiguredEditor or "None"))

    if (not ConfiguredEditor) then -- If we do not find an editor at all, configure a new one
        ScriptHandler.ConfigureEditor()
    else -- Otherwise, validate the existing one
        ScriptHandler.ValidateEditor(ConfiguredEditor)
    end

    Studio.SettingsManager.Set("CodeEditor", ConfiguredEditor)
end

function ScriptHandler.ValidateEditor(EditorPath)
    local InvalidFileType = true

    if type(EditorPath) == "string" then
        EditorPath = Path.new(EditorPath)

        InvalidFileType = EditorPath.FileType and (not table.find(AllowedExecutableTypes, EditorPath.FileType)) or false
    end

    if InvalidFileType then
        print("Invalid editor")

        ConfiguredEditor = nil
        Studio.Components.SimpleDialog("EditorPath was invalid! Press ok to assign a new editor.", ScriptHandler.ConfigureEditor)
    else
        ConfiguredEditor = EditorPath.FilePath
        return ConfiguredEditor
    end
end 

function ScriptHandler.CreateOrSelect(ScriptObject)
    if Studio.SettingsManager.Get("AutomaticCreation") then
        Runtime.Resources.CreateBuiltinFolders() -- Temporary for now, needs improvement
        local IdentifierID = Runtime.Resources.GetOrCreateIdentifierID("Scripts/"..ScriptObject.Name..".lua", true)

        Runtime.Resources.WriteResource(IdentifierID, StarterScript)

        return IdentifierID
    else
        local _, Path = Platform.OpenWithCallback("Open a script", Enum.OpenDialog.File, function() end)
        if (not Path) then return end

        local Identifier, _ = Runtime.Resources.LoadIdentifierIDFromPath(Path)
        if (not Identifier) then return end

        return Identifier
    end
end

---@param ScriptObject BaseScript
function ScriptHandler.HandleOpenScript(ScriptObject)
    if (not Studio.SettingsManager.Get("FlagCreation")) then
        local Dialog = Studio.Components.CreateDialog(Enum.StudioDialog.Option, {
            Text = "Choose how you want to deal with opening scripts with no assigned resource",
            Choices = {
                {
                    Text = "Select a resource",
                    OnClick = function()
                        Studio.SettingsManager.Set("AutomaticCreation", false)
                    end
                },
                {
                    Text = "Create automatically",
                    OnClick = function()
                        Studio.SettingsManager.Set("AutomaticCreation", true)
                    end
                }
            }
        })

        Dialog.OnClose:Wait()
        Studio.SettingsManager.Set("FlagCreation", true)
    end

    -- Create new resource for object if none is found
    if (not ScriptObject.Resource) then
        local Identifier = ScriptHandler.CreateOrSelect(ScriptObject)

        if (not Identifier) then
            Utils.Warning("Could not create or set the resource, Either something went wrong, or you didnt give one")
            return
        end

        ScriptObject:SetResource(Identifier)
        assert(ScriptObject.Resource, "No resource set (for some reason, seriously did you forget to set one? or did we do something stupid)")
    end

    -- Configure editor if needed
    ScriptHandler.ConfigureOrValidateEditor()

    -- Open the script
    if ConfiguredEditor then
        local Resource = Runtime.Resources.GetIdentifierFromID(ScriptObject.Resource)
        local Data = Resource.Data

        if Resource.ResourceType == "Project" then
            print("Starting script editor")
            Platform.Execute(Platform.ParsePath(ConfiguredEditor), Runtime.ProjectFS.GetFullPath(Data.FilePath))
        else
            print("Cannot edit")
        end
    else
        print("Did not configure editor")
    end
end

return ScriptHandler