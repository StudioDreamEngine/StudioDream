local Things = Runtime.Things

---@class Root: Thing
local Root = Things.Extend("Thing")

local AllowedIDs = {"Root", "RenderRoot"}

function Root:new() 
    Root.super.new(self)

    self.ViewportChanged = Signal:New("ViewportChanged")
    
    self.EnvironmentViewport = nil ---@class Viewport3D
    self.HudViewport = nil ---@class Viewport2D

    self.LODDistance = 10
    self.FrustumCheck = true
end

function Root:OnReady()
    assert(table.find(AllowedIDs, self.UUID), "Root needs to be either of UUID Root or RenderRoot")
end

function Root:Collect()
    Scheduler.Yield()
    collectgarbage("collect")

    local ThingStats = Runtime.Things.GetCount()

    print("Root Collection cycle, current orphaned children: "..ThingStats.Orphans)

    return ThingStats.Orphans
end

-- Clear and cleanup all objects
function Root:WarnResourceRemoval()
    for i,v in pairs(self:GetDescendants()) do
        v:ResourceRemoval()
    end
end

function Root:Clear()
    printVerbose("Clearing root")
    self:ClearAllChildren()

    Runtime.ScriptUtil.Reset()
    Runtime.Project.LoadEnviornment(nil)

    if self.EnvironmentViewport then
        self.EnvironmentViewport:SetRenderContainer(nil)
    end

    if self.HudViewport then
        self.HudViewport:SetRenderContainer(nil)
    end

    local Services = Runtime.Services

    if Services then
        local SpatialService = Services.Service("SpatialService") ---@class SpatialService
        SpatialService:ClearCasts()
    else
        printVerbose("Not clearing casts as services not initialized")
    end
    
    Runtime.Things.TreeChanged:Invoke()
    Scheduler.Yield()
    return self:Collect()
end

function Root:SetViewports(EnvironmentViewport, HudViewport)
    self.EnvironmentViewport = EnvironmentViewport
    self.HudViewport = HudViewport

    self.ViewportChanged:Invoke()
end

function Root:SetLODDistance(Number)
    self.LODDistance = Number
    Dream:setLODDistance(Number)
end

function Root:SetFrustumCheck(Boolean)
    self.FrustumCheck = Boolean
    Dream:setFrustumCheck(Boolean)
end

function Root:DefineAPI()
    Root.super.DefineAPI(self)
    
    self.Proxy.Property("boolean FrustumCheck","number LODDistance")
    self.Proxy.Group("Render","FrustumCheck","LODDistance")
    self.Proxy.MakeNonDuplicatable()
    self.Proxy.Icon("Root")
end

--[[function Root:ReloadScripts()
    for i,v in pairs(self:GetDescendants()) do
        if v:IsA("BaseScript") then
            v:Reload()
        end
    end
end]]

-- Service() is reccommended to be used instead, but this is here for compatability
function Root:GetService(Service)
    return Runtime.Services.Service(Service)
end

function Root:OnRemove()
    printVerbose(debug.traceback("Removal Traceback"))
    warn("Attempted to remove root, Please use Root:Clear() Instead.")
end

---@return Camera
function Root:GetCamera()
    return self.EnvironmentViewport and self.EnvironmentViewport:GetCamera()
end

---@return Environment
function Root:GetEnvironment()
    return self:FindFirstChildOfClass("Environment")
end

---@return HUD
function Root:GetHUD()
    return self:FindFirstChildOfClass("GuiContainer")
end

return Root