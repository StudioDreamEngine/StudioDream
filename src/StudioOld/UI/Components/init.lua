-- Stores shared ui elements used around the studio ui (Dialogs, Dropdowns, etc)
local Things = Runtime.Things
local Components = {}

local Updators = {}

function Components.CreateButton(Name, Properties)
    Properties.Text = Name
    Properties.CornerRadius = Corners.new(Properties.CornerRadius or 5)
    Properties.Alignment = Vector2.new(0.5,0.5)

    ---@class TextButton
    local Button = Components.CreateStyle("TextButton", Properties)
    Button:SetFont(Studio.CurrentTheme.FontBold)
    return Button
end

---@class Square
local DropdownFrame

function Components.RegisterUpdator(Updator) 
    local UUID = CreateUUID()
    Updators[UUID] = Updator 
    return UUID
end

function Components.UnregisterUpdator(UUID) Updators[UUID] = nil end

function Components.Init()
    print("Initalizing Studio Components")

    DropdownFrame = Components.CreateStyle("Square", {
        Parent = Things.RenderRoot,
        Name = "DropdownElementSimple",
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = Pivot2D.FromOffset(200,0),
        Layer = 100
    })

    local DialogWindows = require("StudioOld.UI.Components.DialogWindows")

    Components.ContextMenu = require("StudioOld.UI.Components.ContextMenu")
    Components.ContextPlus = require("StudioOld.UI.Components.ContextPlus")
    Components.PropertyValue = require("StudioOld.UI.Components.PropertyValue")
    Components.DropdownPlus = require("StudioOld.UI.Components.DropdownPlus")
    Components.Settings = require("StudioOld.UI.Components.Settings")
    Components.StockVisuals = require("StudioOld.UI.Components.StockVisuals")

    Components.CreateDialog = DialogWindows.CreateDialogWindow
    Components.ShowFade = DialogWindows.ShowFade
    Components.HideFade = DialogWindows.HideFade
    
    Components.ContextPlus.Init()
    
    Shared.AbortAPI = Components.SimpleDialog
end

function Components.ToggleFade(Toggle, OnClose)
    if Toggle then
        Components.ShowFade(OnClose)
    else
        Components.HideFade()
    end
end

function Components.OpenResourcePicker(Callback, Title)
    Platform.OpenWithCallback(Title or "Select Resource", Enum.OpenDialog.File, function(NewPath) -- Make this check attributes before actually setting thing resource (aka to limit stuff like an Audio thiing resource being set as a image ect ect@!!)
        local Identifier, _ = Runtime.Resources.LoadIdentifierIDFromPath(NewPath)
        if (not Identifier) then return end

        Callback(Identifier)
    end, Runtime.ProjectFS.GetMount())
end

function Components.SimpleDialog(Text, Callback)
    return Studio.Components.CreateDialog("Option", {
        Text = Text,
        OnClick = Callback
    })
end

function Components.CreateIconObject(Name, Icon)
    local NodeInner = {}

    NodeInner.Button = Studio.Components.CreateStyle("TextButton", {
        Position = Pivot2D.FromScale(1,0),
        Pivot = Vector2.new(1,0),
        Size = Pivot2D.new(1,0,0,20),
        BackgroundColor = "Primary",
        --BackgroundTransparency = 0.5,
        Text = "",
        Layer = 3,
        Name = Name,
        SinkHovering = true,
        OutlineSize = 0,
        OutlineColor = "Outline",
        CornerRadius = 5,
    })
    
    Studio.Components.CreateStyle("Text", {
        Size =  Pivot2D.FromScale(0.95,1),
        Position = Pivot2D.FromScale(0.55,0.5),
        Pivot = Vector2.new(0.5,0.5),
        Text = Name,
        Name = "NodeText",
        Parent = NodeInner.Button,
        BackgroundTransparency = 1,
        ForegroundColor = "Text"
    })

    local NotFoundIcon = Runtime.Resources.GetIdentifierFromID("Internal/Studio/EditorIcons/File_Not_Found.png")
    local Icon = Runtime.Resources.GetIdentifierFromID("Internal/Studio/EditorIcons/" .. Icon .. ".png") or NotFoundIcon
    
    NodeInner.Icon = Studio.Components.CreateStyle("Image2D",{
        Size = Pivot2D.FromScale(1,1),
        SquareAxis = Enum.SquareAxis.Y,
        Pivot = Vector2.new(-0.1,0.5),
        Position = Pivot2D.FromScale(0,0.5),
        Name = "NodeIcon",
        Resource = Icon,
        Parent = NodeInner.Button
    })
    
    function NodeInner.Destroy()
        table.clear(NodeInner)
    end

    return NodeInner
end

function Components.CreateContainer(Size, Parent)
    return Things.Create("TextButton") {
        BackgroundTransparency = 0,
        Text = "",
        Size = Size,
        Name = "ContainerComponent",
        Parent = Parent
    }
end

function Components.PropertyList(Size, Parent)
    return {
        Size = Size,
        Parent = Parent
    }
end

function Components.ExpandButton(Parent)
    local ExpandButton = {}

    ExpandButton.Clicked = Signal:New("Clicked")

    ExpandButton.Button = Studio.Components.CreateStyle("ImageButton",{
        Resource = "Internal/Studio/OpenMenu.png",
        Size = Pivot2D.FromScale(0.8,0.8),
        SquareAxis = Enum.SquareAxis.Y, -- Would be much simplier if we had ScaleType or something but idk!@!
        Position = Pivot2D.FromScale(1,0.5),
        Pivot = Vector2.new(1,0.5),
        Parent = Parent,
        Layer = 999,
        IgnoreOverrides = true,
        ImageRect = Rect.new(Vector2.new(64,0),Vector2.new(64,64)),
        ForegroundColor = "Text",
    })

    function ExpandButton.Toggle(Visible)
        ExpandButton.Button:SetImageRect(Rect.new(
            Vector2.new(Visible and 64 or 0, 0),
            Vector2.new(64,64)
        ))
    end

    function ExpandButton:Destroy()
        ExpandButton.Clicked:DisconnectAll()
        ExpandButton.Clicked = nil
        ExpandButton.Button:Destroy()
    end

    ExpandButton.Button.Clicked:Connect(function()
        ExpandButton.Clicked:Invoke()
    end)

    return ExpandButton
end

---@param List BaseGui
function Components.ExpandableDropdown(Header, List, CustomName)
    assert(List:FindFirstChildOfClass("ListLayout"), "Components.ExpandableDropdown is only intended for ListLayouts!")
    local ExpandableDropdown = {
        Visible = true -- Shit's getting crowded...
    }

    ExpandableDropdown.VisibleChanged = Signal:New("Unexpand")
    ExpandableDropdown.Button = Components.ExpandButton(Header)

    --[[ExpandableDropdown.OuterContainer = Runtime.Things.Create("Square") { 

    }]]

    ExpandableDropdown.Container = Studio.Components.CreateStyle("Square",{
        Size = Pivot2D.FromScale(0.98,1),
        Name = CustomName or Header.Name.."1",
        AutomaticSize = Enum.AutomaticSize.Y,
        Pivot = Vector2.new(0,0),
        Position = Pivot2D.FromScale(0.5,1),
        BackgroundTransparency = 1,
        BackgroundColor = "Outline",
        Layer = 3,
        Order = Header.Order,
        Parent = List,
    })

    ExpandableDropdown.Layout = Studio.Components.CreateStyle("ListLayout",{
        Parent = ExpandableDropdown.Container,
        Alignment = Enum.Alignment.TopCenter,
        Padding = 2,
    })

    function ExpandableDropdown.Toggle(Visible)
        print("toggled")
        ExpandableDropdown.Visible = Visible
        ExpandableDropdown.Button.Toggle(Visible)
        ExpandableDropdown.Container:SetVisible(Visible)
    end

    function ExpandableDropdown:Destroy()
        ExpandableDropdown.VisibleChanged:DisconnectAll()
        ExpandableDropdown.Button:Destroy()
        ExpandableDropdown.Button = nil
        ExpandableDropdown.VisibleChanged = nil
        ExpandableDropdown.Container:Destroy()
    end

    ExpandableDropdown.Button.Clicked:Connect(function()
        ExpandableDropdown.Toggle(not ExpandableDropdown.Visible)  
        ExpandableDropdown.VisibleChanged:Invoke(ExpandableDropdown.Visible) 
    end)
    
    ExpandableDropdown.Container.OnDestroy:ConnectOnce(function()
        table.clear(ExpandableDropdown)
    end)

    return ExpandableDropdown
end

local Styles = {
    Container = {
        BackgroundColor = "Secondary",
        ForegroundColor = "Text"
    },
    Seperator = {
        BackgroundColor = "Outline",
        CornerRadius = 2
    },
    RoundedContainer = {
        BackgroundColor = "Secondary",
        ForegroundColor = "Text",
        Font = "FontNormal",
        CornerRadius = 2
    },
    Text = {
        BackgroundTransparency = 1,
        BackgroundColor = "Text",
        Font = "FontNormal"
    },
    Scroll = {
        BarColor = "Outline"
    }
}

local TypeAssociations = {
    Text = "Text",
    TextButton = "RoundedContainer",
    TextInput = "Text",
    Square = "Container",
    Image2D = "Container",
    ImageButton = "Container",
    ScrollContainer = "Scroll"
}

function Components.CreateDropshadow(Parent)
    return Studio.Components.CreateStyle("Image2D",{
        Size = Pivot2D.new(1,30,1,30),
        Position = Pivot2D.FromScale(0.5,0.5),
        Pivot = Vector2.new(0.5,0.5),
        Resource = "Internal/Studio/Blur.png",
        ForegroundColor = Color.new(0,0,0),
        Name = "Shadow",
        ForegroundTransparency = 0.5,
        Parent = Parent,
        NineSlice = Rect.new(Vector2.new(25,25), Vector2.new(25,25)),
        FilterType = Enum.FilterType.Default,
        Layer = -1,
        IgnoreOverrides = true
    })
end

local ComponentRegistry = setmetatable({}, {
    __mode = "k"
})

function Components.RegisterToTheme(Object, PropertyName, PaletteID)
    if (not ComponentRegistry[Object]) then ComponentRegistry[Object] = {} end

    Runtime.Things.SetProperty(Object, PropertyName, Studio.CurrentTheme[PaletteID])

    table.insert(ComponentRegistry[Object], {
        ColorName = PaletteID,
        PropertyName = PropertyName
    })
end

Studio.Theme.ThemeChanged:Connect(function()
    for Object, ThemeConfigurations in pairs(ComponentRegistry) do
        for _, v in pairs(ThemeConfigurations) do
            if (not Studio.CurrentTheme[v.ColorName]) then
                print(Studio.CurrentTheme, v.ColorName)
            end

            Runtime.Things.SetProperty(Object, v.PropertyName, Studio.CurrentTheme[v.ColorName])
        end
    end
end)

local function SetupTheme(Type, Properties)
    local MatchedUpOnTheme = {}

    for Name, Value in pairs(Properties) do
        local ApiDump = Runtime.Things.API[Type]
        local IntendedType = ApiDump.Types[Name]
        if (IntendedType == "Color" or Name == "Font") and table.find(Studio.Theme.GetPalette(), Value) then
            table.insert(MatchedUpOnTheme,{ColorName = Value,PropertyName = Name})

            Properties[Name] = Studio.CurrentTheme[Value]
        end
    end

    return MatchedUpOnTheme
end

function Components.CreateStyle(Type, Properties, Style)
    local MatchedUpOnTheme = {}
    local ThingCreated
    
    if (not Style) then
        Style = TypeAssociations[Type]
    end

    if Style then
        for Name, Value in pairs(Styles[Style]) do
            if (not Properties[Name]) then
                Properties[Name] = Value
            end
        end
    end

    MatchedUpOnTheme = SetupTheme(Type, Properties)

    ---@class Thing
    ThingCreated = Things.Create(Type) (Properties)
    ComponentRegistry[ThingCreated] = MatchedUpOnTheme

    ThingCreated.OnDestroy:ConnectOnce(function()
        ComponentRegistry[ThingCreated] = nil
    end)

    return ThingCreated
end

function Components.CreateButtonStyle(Info)
    local ObjStyler = {}

    ObjStyler.Clicked = Signal:New("ButtonStyleClicked")

    ObjStyler.Container = Components.CreateStyle("Square",{
        Size = Info.Size,
        BackgroundColor = "Outline",
        Position = Info.Position,
        Pivot = Info.Pivot or Vector2.new(0.5,0.5),
        Parent = Info.Parent,
        CornerRadius = Info.CornerRadius or 5,
    })

    ObjStyler.Button = Components.CreateStyle("TextButton",{
        Size = Pivot2D.FromScale(1,1),
        BackgroundColor = Info.BackgroundColor,
        Position = Pivot2D.FromScale(0.5,0.2),
        Pivot = Vector2.new(0.5,0.5),
        Parent = ObjStyler.Container,
        Text = Info.Text,
        Font = "FontBold",
        Alignment = Vector2.new(0.5,0.5),
        CornerRadius = Info.CornerRadius or 5,
    })

    ObjStyler.Button.Clicked:Connect(function()
        ObjStyler.Button:SetPosition(Pivot2D.FromScale(0.5,0.5))
    end)

    ObjStyler.Button.Released:Connect(function()
        ObjStyler.Button:SetPosition(Pivot2D.FromScale(0.5,0.2))
        ObjStyler.Clicked:Invoke()
    end)

    -- mikl thats not how it works!
    --ObjStyler.Button:AddPlaceholderSignal(ObjStyler.Clicked)

    function ObjStyler:Destroy()
        ObjStyler.Container:Destroy()
    end

    return ObjStyler
end

function Components.Update(dt)
    for _, Updator in pairs(Updators) do
        Updator(dt)
    end
end

return Components