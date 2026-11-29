local Things = Runtime.Things
local Components = Studio.Components

return function(Credits)
    local CreditsDisplay = {
        {
            Name = "StudioDream",
            Content = {
                "Bloctans - Runtime, Studio Interface",
                "Mikl - Studio Interface, Graphics, General Support, Mascots",
                "konadi - General Support"
            }
        },
        {
            Name = "Launcher",
            Content = {
                "konadi - Creator",
                "Mikl - Windows zip export",
                "Bloctans - General Improvements"
            }
        },
        {
            Name = "Special Thanks",
            Content = {
                "Luawiz, Emk530 - Reused code (Improved object creation, utf8sub)",
                "Sasha + LOVE server members - Misc. Support",
                "trusti - Old physics engine support (bullet3)",
                "JasperKr - Physics engine support (jolt)",
                "Daisean - Start Jingle, SFX",
                "Freesound - SFX"
            }
        },
        {
            -- Put your name here alongside what you do
            Name = "Contributors",
            Content = {
                "Alecstey - NetworkService",
                "Globerto - Camera rotation fix"
            }
        },
        { 
            Name = "Packages",
            Content = {
                "bakpakin/binser (Github), Licensed under MIT",
                "rxi/classic (Github), Licensed under MIT",
                "meepen/Lua-5.1-UTF-8 (Github), Licensed under MIT",
                "3dreamengine/3DreamEngine (Github), Licensed under MIT",
                "EngineerSmith/nativefs (Github), Licensed under MIT",
                "SwadicalRag/bullet3-lua (Github), Licensed under Zlib",
                "kikito/tween.lua (Github), Code used (Tween functions) Licensed under MIT",
                "pfirsich/lua-discordRPC (Github), Licensed under MIT",
                "ellraiser/love-zip (Github), Licensed under MIT",
                "pfirsich/jprof (Github), Licensed under MIT",
                "StudioDreamEngine/LuauPolyfill (Github), Licensed under MIT",
                "Bloctans/NAML, Currently no seperate repository",
                "StudioDreamEngine/Platform (Github), Licensed under MIT"
            }
        }
    }

    local Scroll

    function Credits.CreateName(Name)
        Studio.Components.CreateStyle("Text", {
            Size = Pivot2D.new(0.8,0,0,25),
            BackgroundTransparency = 1,
            Parent = Scroll,
            Text = Name,
            Alignment = Enum.Alignment.MiddleLeft,
            ForegroundColor = "Text",
        })
    end

    function Credits.CreateCategory(Name,MyTable)
        local Text=Studio.Components.CreateStyle("Text", {
            Size = Pivot2D.new(1,0,0,50),
            BackgroundTransparency = 1,
            Parent = Scroll,
            Text = Name,
            Alignment = Enum.Alignment.MiddleLeft,
            ForegroundColor = "Text",
        })

        for i,v in pairs(MyTable) do
            Credits.CreateName(v)
        end
    end

    function Credits.Init()
        Scroll = Things.Create("ScrollContainer") {
            Size = Pivot2D.FromScale(1,1),
            Parent = Credits.Container,
            Name = "Credits",
            CanvasSize = Pivot2D.new(1,0,0,900),
        }

        Studio.Components.CreateStyle("ListLayout", {
            Parent = Scroll,
        })

        for i,v in pairs(CreditsDisplay) do
            Credits.CreateCategory(v.Name,v.Content)
        end
    end

    function Credits.Update(dt)
        
    end

    return Credits
end