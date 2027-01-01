local MiscSaving = {}

function MiscSaving.Get(Setting)
    local Misc = Studio.Data.Configuration.Get("MiscSaving")
    return Misc[Setting]
end

function MiscSaving.Set(Value,Index)
    local Misc = Studio.Data.Configuration.Get("MiscSaving")
    Misc[Value] = Index
    Studio.Data.Configuration.Save()
end

function MiscSaving.Init()
    MiscSaving.Docking = require("Studio.Data.Misc.Docking")
    MiscSaving.Docking.Init()
end

return MiscSaving