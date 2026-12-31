local Components = Studio.Components
local Input = Runtime.Services.Service("InputService") ---@class InputService

return function(StudioConfig)
    -- i dont like this
    local function ReturnDisplay(Inputs)
        local First = Enum.InputCode.NameFromValue(Inputs.First)

        if Inputs.Second then
            local Second = Enum.InputCode.NameFromValue(Inputs.Second)

            return First.."+"..Second
        else
            return First
        end
    end

    -- Generate the options for the shortcut tab
    function StudioConfig.GenerateShortcuts()
        local Options = {}

        for BindName, _ in pairs(Studio.ShortcutsHandler.GetKeys()) do
            local Inputs = Studio.ShortcutsHandler.GetInput(BindName)

            table.insert(Options, {
                Title = BindName,
                Type = "Button",
                ReturnDisplay = function() -- Called each time the updator is called, return a text-friendly version of `Value`
                    return ReturnDisplay(Inputs)
                end,
                UserChange = function(Text) -- Called every time the user changes the value, its your job to take `Text` and update the corresponding `Value`
                    -- DONE by UserRequest, ignore!!
                end,
                UserRequest = function(OnFinished)
                    Input.KeyEvent:ConnectOnce(function(_, Key)
                        -- Which key to change
                        local TargetKey = Inputs.Second and "Second" or "First"
                        Studio.ShortcutsHandler.SetInput(BindName, TargetKey, Key)

                        OnFinished()
                    end)

                    return "Waiting for input..."
                end,
                Choices = {}
            })
        end

        return Options
    end

    function StudioConfig.Init()
        Components.Settings.new({
            General = {
                {
                    Title = "Theme",
                    Type = "Dropdown",
                    ReturnDisplay = function() -- Called each time the updator is called, return a text-friendly version of `Value`
                        return Studio.Theme.CurrentName
                    end,
                    UserChange = function(Text) -- Called every time the user changes the value, its your job to take `Text` and update the corresponding `Value`
                        Studio.Theme.ChangeTheme(Text)
                    end,
                    Choices = Studio.Theme.GetNames()
                },
                {
                    Title = "Code Editor",
                    Type = "Button",
                    UserRequest = function(Change)
                        Platform.OpenWithCallback("Locate your preferred editor", Enum.OpenDialog.File,function(NewPath)
                            local Editor = Studio.ScriptHandler.ValidateEditor(NewPath)
                            Change(Editor)
                        end)
                    end,
                    UserChange = function(InfoGiven)
                        Studio.SettingsManager.Set("CodeEditor", InfoGiven)
                    end,
                    ReturnDisplay = function()
                        return Path.new(Studio.SettingsManager.Get("CodeEditor")).FileName or "No code editor set."
                    end,
                },
                {
                    Title = "SFX Enabled",
                    Type = "Checkbox",
                    UserChange = function(InfoGiven)
                        local Display = Studio.SettingsManager.Get("SFXEnabled") -- we do not need extra checks as the SettingsManager handles that for us with fallbacks
                        Studio.SettingsManager.Set("SFXEnabled", (not Display))
                    end,
                    ReturnDisplay = function()
                        local Display = Studio.SettingsManager.Get("SFXEnabled")
                        return Display
                    end
                },
                {
                    Title = "Camera Sensitivity",
                    Type = "Input",
                    UserChange = function(InfoGiven)
                        Studio.SettingsManager.Set("CameraSensitivity", tonumber(InfoGiven))
                    end,
                    ReturnDisplay = function()
                        return Studio.SettingsManager.Get("CameraSensitivity") or 1
                    end,
                },
                {
                    Title = "Automatically Create Scripts",
                    Type = "Checkbox",
                    UserChange = function(InfoGiven)
                        local Display = Studio.SettingsManager.Get("AutomaticCreation")
                        Studio.SettingsManager.Set("AutomaticCreation", (not Display))
                    end,
                    ReturnDisplay = function()
                        return Studio.SettingsManager.Get("AutomaticCreation")
                    end
                }
            },
            Shortcuts = StudioConfig.GenerateShortcuts()
        }, StudioConfig)
    end

    function StudioConfig.Update(dt)
        
    end

    return StudioConfig   
end