local TestWindow = {}
local UI = Studio.UI

TestWindow.Configuration = {
    Name = "Test Window",
    Dockable = true, -- If this window can be docked or not
    Titlebar = true -- if this window has a title bar
}

function TestWindow.Init(Handle, MainContainer)
    UI.Components:Object("Text", {
        Text = "Woaw! :3",
        Parent = MainContainer
    })
end

return TestWindow