local Backend = {}

function Backend.Init()
    printVerbose("Initalizing Studio Backend")
    Studio.History = require("StudioOld.Backend.History")
    Studio.ScriptHandler = require("StudioOld.Backend.ScriptHandler")
    Studio.ShortcutsHandler = require("StudioOld.Backend.Shortcuts")
    Studio.AudioInternal = require("StudioOld.Backend.AudioInternal")
    Studio.PresenceService = Runtime.Services.Service("PresenceService")

    Studio.PresenceService:InitDiscord()
    Studio.History.Init()
    Studio.ShortcutsHandler.Init()
end

function Backend:SetProperty(Object,Index,Value) -- ONLY USED FOR INSPECTOR
    Runtime.Things.SetProperty(Object,Index,Value) -- handle errors...
end

return Backend