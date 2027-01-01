local DockingSaving = {}

function DockingSaving:AssingSavedDockData(Table)
    if not DockingSaving.NeedsAssing then 
        -- Assing Actual data
        print("hi")
        print(DockingSaving.DockData)
        print(Table)
        Studio.UI.Windows.SetByDockData(DockingSaving.DockData)
        print(Studio.UI.Windows.GetDockData())
        return 
    end

    DockingSaving.DockData = Table
    DockingSaving:SaveDockData()
end

function DockingSaving:SaveDockData()
    assert(#DockingSaving.DockData~=0, "No dock data has been loaded yet!")
    Studio.Data.Misc.Set("Docking",DockingSaving.DockData)
end

function DockingSaving.Init()
    DockingSaving.NeedsAssing = true
    DockingSaving.DockData = {}

    if not Studio.Data.Misc.Get("Docking") then
        Studio.Data.Misc.Set("Docking",{})
    else
        if #Studio.Data.Misc.Get("Docking")~=0 then
            DockingSaving.NeedsAssing = false
            DockingSaving.DockData = Studio.Data.Misc.Get("Docking")
        end
    end
end

return DockingSaving