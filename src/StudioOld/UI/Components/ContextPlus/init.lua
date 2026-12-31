local module = {}

function module:Create(Choices)
    if self.Current then
        self.Current:Destroy()
    end

    local CreatedDropdown = self.Object.new(Choices)
    self.Current = CreatedDropdown
    
    return CreatedDropdown
end

function module.Init()
    module.Object = require("StudioOld.UI.Components.ContextPlus.Object")
    module.ButtonTypes = Utils.LoadModules("StudioOld/UI/Components/ContextPlus/Types/", true)
    module.Current = nil
end

return module