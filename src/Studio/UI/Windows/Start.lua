return function(Start)
    local Things = Runtime.Things

    local SecondsPerMinute = 60
    local SecondsPerHour = SecondsPerMinute * 60
    local SecondsPerDay = SecondsPerHour * 24

    local AlreadyDidCloseButton = false

    local DoneLoad = Signal:New("DoneLoadProjects")

    local function TimeAgo(Time)
        local Difference = os.time()-Time

        if Difference > SecondsPerDay then
            return math.round(Difference/SecondsPerDay).." Days Ago"   
        elseif Difference > SecondsPerHour then
            return math.round(Difference/SecondsPerHour).." Hours Ago"   
        elseif Difference > SecondsPerMinute then
            return math.round(Difference/SecondsPerMinute).." Minutes Ago"  
        else
            return Difference.." Seconds ago"
        end
    end

    function CreateClose(Parent)
        if not AlreadyDidCloseButton then
            local Button = Studio.Components.CreateStyle("ImageButton",{
                Size = Pivot2D.FromScale(0.1,0.1),
                Parent = Parent,
                CornerRadius = 5,
                Pivot = Vector2.new(0,0),
                Position = Pivot2D.FromScale(0,0),
                BackgroundTransparency = 0,
                BackgroundColor = "Primary",
                Layer = 5,
                Resource = "Internal/Studio/Close.png",
                ScaleType = Enum.ScaleType.LockAspect,
                ForegroundColor = "Text",
            })
            Button.Clicked:Connect(Start.Close)
        end
        AlreadyDidCloseButton = true

        Start.Closable = true
    end

    function Start.LoadProject(Path, Summary)
        local Summary = Summary or Runtime.Project.GetSummary(Path)

        if Summary then
            Start.Close()
            print("Loading project")
            Runtime.Project.Load(Path)
            CreateClose(Start.Container)
        else
            Studio.Notify("Project no longer exists.", "Error")
            Studio.ProjectManager.RemoveHistory(Path)
        end
    end

    function Start.CreateProject(Scroll,Info,Path,FullContainer)
        local Summary = Runtime.Project.GetSummary(Path)
        local ImageToUse = Summary and Summary.ImageResource or "Internal/Studio/EditorIcons/File_With_Problem.png"

        local Base = Studio.Components.CreateStyle("TextButton",{
            Text = "",
            Size = Pivot2D.FromScale(0.95,0.2),
            Parent = Scroll,
            Name = tostring(-Info.Time), -- dumb way to sort
            Layer = 2,
            CornerRadius = 5,
            BackgroundColor = "Outline",
            --OutlineSize = 2,
            --OutlineColor = Studio.CurrentTheme.Outline,
        })

        local Image = Studio.Components.CreateStyle("Image2D",{
            Size = Pivot2D.FromScale(1,1),
            Position = Pivot2D.FromScale(.07,.5),
            SquareAxis = Enum.SquareAxis.Y,
            Resource = ImageToUse,
            Parent = Base,
            Pivot = Vector2.new(.5,.5),
            CornerRadius = 5,
            --ScaleType = Enum.ScaleTypes.Fit
        })

        local ProjectName = Studio.Components.CreateStyle("Text",{
            Text = Info.Name,
            ForegroundColor = "Text",
            Position = Pivot2D.FromScale(0,0),
            Parent = Base,
            Layer = 2,
            BackgroundTransparency = 1,
            Alignment = Vector2.new(0.5,0.5),
            Size = Pivot2D.FromScale(1,0.5),
            Font = "FontBold",
        })

        local Date = Studio.Components.CreateStyle("Text", {
            Text = "Last Mod: "..TimeAgo(Info.Time),
            ForegroundColor = "Text",
            Position = Pivot2D.FromScale(0,0.5),
            Parent = Base,
            Layer = 2,
            BackgroundTransparency = 1,
            Alignment = Vector2.new(0.5,0.5),
            Size = Pivot2D.FromScale(1,0.5)
        })

        Base.Clicked:Connect(function()
            Start.LoadProject(Path, Summary)
        end)

        DoneLoad:Connect(function(LastNumber)
            if Base.LayoutOrder == 1 then
                local ProjectName = Studio.Components.CreateStyle("Text",{
                    Text = "Most recent project",
                    ForegroundColor = "Text",
                    Position = Pivot2D.FromScale(0,0),
                    --Pivot = Vector2.new(1,0),
                    Parent = Base,
                    Layer = 2,
                    BackgroundTransparency = 1,
                    Alignment = Vector2.new(1,0),
                    Size = Pivot2D.FromScale(1,0.35),
                    Font = Studio.CurrentTheme.FontBold,
                })
            end
        end)
    end

    function Start.CreateButton(Options,Text,Image)
        local selfed = {}

        local Base = Studio.Components.CreateStyle("TextButton",{
            Text = Text,
            Size = Pivot2D.FromScale(0.95,0.15),
            Parent = Options,
            Layer = 2,
            CornerRadius = 5,
            BackgroundColor = "Outline",
            --OutlineSize = 2,
            Alignment = Vector2.new(1,0.5),
            TextSize = 5,
            --OutlineColor = Studio.CurrentTheme.Outline,
            ForegroundColor = "Text",
        })

        selfed.Image = Studio.Components.CreateStyle("Image2D",{
            Size = Pivot2D.FromScale(1,1),
            Position = Pivot2D.FromScale(.07,.5),
            SquareAxis = Enum.SquareAxis.Y,
            Resource = Image,
            Parent = Base,
            Pivot = Vector2.new(.5,.5),
            CornerRadius = 5,
            --ScaleType = Enum.ScaleTypes.Fit
        })

        return Base
    end

    function Start.Init()
        Studio.Components.CreateStyle("Image2D",{
            Size = Pivot2D.FromScale(1,0.5),
            Position = Pivot2D.FromScale(.5,.005),
            --SquareAxis = Enum.SquareAxis.X,
            Resource = "Internal/Thumbnails/Latest.png",
            Parent = Start.Container,
            Pivot = Vector2.new(.5,0),
            CornerRadius = 5,
            ScaleType = Enum.ScaleType.Crop
        })

        Studio.Components.CreateStyle("Text", {
            Text = "(Expect many crashes, annoyances and bugs, Studiodream is still in an early stage)",
            ForegroundColor = "Text",
            Position = Pivot2D.FromScale(0.5,-0.02),
            Size = Pivot2D.FromScale(1,0.05),
            Pivot = Vector2.new(0.5,1),
            Parent = Start.FullContainer,
            Layer = 2,
            BackgroundTransparency = 1,
            Alignment = Vector2.new(0.5,0.5)
        })

        local Version = Studio.Components.CreateStyle("Text", {
            Text = "Welcome to Early Riser! ("..VERSION..")",
            ForegroundColor = "Outline",
            Position = Pivot2D.FromScale(0.5,0),
            Size = Pivot2D.FromScale(1,0.05),
            Pivot = Vector2.new(0.5,0),
            Parent = Start.Container,
            Layer = 2,
            BackgroundTransparency = 1,
            Alignment = Vector2.new(0.5,0.5)
        })

        local Options = Studio.Components.CreateStyle("Square",{
            Size = Pivot2D.FromScale(0.48,0.48),
            Parent = Start.Container,
            Layer = 2,
            CornerRadius = 5,
            Pivot = Vector2.new(.5,.5),
            Position = Pivot2D.FromScale(.25,.75),
            BackgroundColor = "Secondary",
        -- OutlineSize = 2,
            OutlineColor = "Outline",
        })

        local RecentProjects = Studio.Components.CreateStyle("Square",{
            Size = Pivot2D.FromScale(0.48,0.48),
            Parent = Start.Container,
            Layer = 2,
            CornerRadius = 5,
            Pivot = Vector2.new(.5,.5),
            Position = Pivot2D.FromScale(.75,.75),
            BackgroundColor = "Secondary",
        -- OutlineSize = 2,
            OutlineColor = "Outline",
        })

        local Scroll = Studio.Components.CreateStyle("ScrollContainer",{
            Size = Pivot2D.FromScale(1,1),
            Parent = RecentProjects,
        })

        Studio.Components.CreateStyle("ListLayout",{
            Parent = Scroll,
            Alignment = Enum.Alignment.TopCenter,
            Reverse = true,
            Padding = 3
        })

        Studio.Components.CreateStyle("ListLayout",{
            Parent = Options,
            Alignment = Enum.Alignment.Center,
            Padding = 5
        })

        local NewProject = Start.CreateButton(Options,"New project","Internal/Studio/AddThing.png")
        local LoadProject = Start.CreateButton(Options,"Load project","Internal/Studio/TabIcons/InsertIcon.png")
        local StudioSettings = Start.CreateButton(Options,"Studio Settings","Internal/Studio/TabIcons/Config.png")

        Studio.Components.CreateStyle("Text", {
            Text = "StudioDream by Mikl, Bloctans and konadi, Full credits in the help tab",
            ForegroundColor = "Text",
            Size = Pivot2D.FromScale(1,0.05),
            Parent = Options,
            IgnoreOverrides = true,
            Position = Pivot2D.FromScale(0,1),
            Pivot = Vector2.new(0,1),
            Alignment = Vector2.new(0.5,0.5)
        })

        NewProject.Clicked:Connect(function()
            Start.Close()
            --Studio.ProjectManager.NewProject("Demo Project")
            Studio.Layout.GetWindowHandle("Dialogs").CreateDialog("Input",{
                Topic = "Input a name for your new project",
                Placeholder = "Name your new creation!",
                ApplyButton = "Create project",
                Filter = true,
                OnEnd = function(Dialog,Text)
                    CreateClose(Start.Container)
                    Studio.ProjectManager.NewProject(Text)
                end,
                Cancel = function()
                    Start.Open()
                end,
            })
        end)

        StudioSettings.Clicked:Connect(function()
            Studio.EditorUI.ToggleWindow("StudioConfig",true)
        end)

        local RecoveryProject = Studio.ProjectManager.FindRecoveryProject()

        if RecoveryProject and (not Studio.SettingsManager.Get("RecoveryDontAsk")) then
            Studio.Layout.GetWindowHandle("Dialogs").CreateDialog("Option",{
                Topic = "A project recovery was found, do you want to open it?",
                Choices = {
                    Yes = function()
                        Start.LoadProject(RecoveryProject)
                    end,
                    No = function()
                    end,
                    ["No, Dont ask again"] = function()
                        Studio.SettingsManager.Set("RecoveryDontAsk", true)
                    end
                }
            })
        end

        LoadProject.Clicked:Connect(function()
            local LoadedProject = Studio.ProjectManager.LoadProject(Start.Close)
            if LoadedProject then
                CreateClose(Start.Container)
            end
            --Studio.Layout.CallHandle("Explorer", "Redraw")
        end)

        --local wow = Start.CreateButton(Options,"Close Window","Internal/Studio/Placeholders/Jeremy.png")
        --wow.Clicked:Connect(Start.Close)

        Version.Size = Pivot2D.FromScale(1,0.05)

        for i,v in pairs(Studio.SettingsManager.Get("ProjectHistory")) do
            Start.CreateProject(Scroll,v,i,Start.FullContainer)
        end

        DoneLoad:Invoke(table.length(Scroll:GetChildren()))
    end

    return Start
end