local Things = Runtime.Things
local BillboardNode = Runtime.Nodes.Get("Billboard")

---@class BillboardViewport: SurfaceViewport
local BillboardViewport = Things.Extend("SurfaceViewport")

function BillboardViewport:ViewportDefineAPI()
    self.Proxy.Icon("BillboardViewport")
end

function BillboardViewport:DefineAPI()
    BillboardViewport.super.DefineAPI(self)
    self.Proxy.Icon("BillboardViewport")
end

function BillboardViewport:UpdateDrawable(Parent)
    local ParentViewport = self:GetDisplayUI(true)
    if (not ParentViewport) then return end

    BillboardNode.UpdateTransform(self, Parent.Position, ParentViewport)
end

return BillboardViewport