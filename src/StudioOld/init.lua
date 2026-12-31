-- Only named StudioMain cuz init.lua is taken by the main script for stepping this version of the client... MIKL...
-- Why yall blaming me vro!!!
Studio = {}

function Studio.Init()
    Studio.SettingsManager = require("StudioOld.SettingsManager")
    Studio.SettingsManager.Init()

    Studio.Theme = require("StudioOld.Theme")
    Studio.EditorUI = require("StudioOld.EditorUI")
    Studio.Theme.UpdateSelectionColor()

    Studio.Backend = require("StudioOld.Backend")
    Studio.Backend.Init()
    
    Studio.CurrentTheme = Studio.Theme.GetCurrentTheme()
    Studio.Editor3D = require("StudioOld.Editor3D")

    Studio.Layout = require("StudioOld.UI.StudioLayout")
    Studio.Components = require("StudioOld.UI.Components")

    Studio.Build = require("StudioOld.Build")
    Studio.ProjectManager = require("StudioOld.ProjectManager")
    
    Studio.EditorServices = Studio.Backend -- Mikl api backwards compat, remove later!

    Studio.Components.Init()
    Studio.Layout.CreateLayout()

    Studio.Editor3D.Init()
    Studio.EditorUI.Init()

    Studio.ProjectManager.SetupSignals()

    --[[Scheduler.DelayTask(3, function()
        Studio.Components.CreateDialog("Option", {
            Text = "Your free trial of STUDIODREAM has expired.",
            Choices = {
                {
                    Text = "Renew ($199)",
                    OnClick = function()
                        
                    end
                },
                {
                    Text = "Quit",
                    OnClick = function()
                        love.event.quit()
                    end
                },
            }
        })
    end)]]

    Utils.Warning = function(Message)
        warn(Message)
        Studio.Notify(Message, "Warn")
    end

    printVerbose("Finished Initalizing studio")
    Shared.ProcessQueue()
end

function Studio.Notify(Message, Type)
    Studio.Layout.GetHandle("Windows.Notification").Notify(Message, Type or "Info")
end

function Studio.Update(dt)
    Studio.Editor3D.Update(dt)
    Studio.Layout.Update(dt)
    Studio.Components.Update(dt)

    -- improve this some other time -konadi :3
    Studio.PresenceService.State    = "Editing"
    Studio.PresenceService.Details  = Runtime.Project.Config.Get("Name") or "fucked up :3"
end

return Studio