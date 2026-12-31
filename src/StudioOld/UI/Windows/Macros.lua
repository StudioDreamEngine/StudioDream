-- We might let users create these later on, for now, only by devs
return function(Macros)
    Macros.MacroList = {
        ["Reload Resources"] = function()
            Runtime.Resources.ReloadResources()
        end,
        ["Unload resources"] = function ()
            Runtime.Resources.Unload()
        end,
        ["Eyes emoji"] = function()
            Runtime.Services.Service("SatisfactoryService"):EyesEmoji()
        end,
        ["Export Project"] = function()
            Studio.Build.BuildProject()
        end,
        ["Move up"] = function()
            local Selected = Studio.Editor3D.Selecting[1]

            Selected:SetPosition(Selected.Position + (Vector3.yAxis * 5))
        end,
        ["Create context"] = function()
            local Context = Studio.Components.ContextPlus:Create(
                {
                    {
                        Type = "Button",
                        Text = #Studio.Editor3D.Selecting > 1 and "Duplicate things" or "Duplicate thing",
                        --SubText = "Sets cloned thing to current parent",
                        Image = "Internal/Studio/ContextMenu/Clone.png",
                        --Applicable = #Studio.Editor3D.Selecting > 0,
                        Function = function(Menu)
                            print("bleh")
                            --Studio.Editor3D.SelectionManager.DuplicateAll()
                           -- Explorer.Redraw()
                        end,
                    },
                }
            )
        end,
        ["STRESS TEST - text objects"] = function()
            local Objects = {}
            local Bench = Profiler.Benchmark("Create 500 text objects")

            for i = 0,500 do
                table.insert(Objects, Runtime.Things.Create("Text") {
                    Parent = Runtime.Things.RenderRoot,
                    Name = i
                })
            end
            Bench.End()

            local Bench2 = Profiler.Benchmark("Destroy all")
            for _, object in pairs(Objects) do
                object:Destroy()
            end

            table.clear(Objects)
            Bench2.End()
        end,
        ["STRESS TEST - basegui objects"] = function()
            local Objects = {}
            local Bench = Profiler.Benchmark("Create 500 basegui objects")

            for i = 0,500 do
                table.insert(Objects, Runtime.Things.Create("BaseGui") {
                    Parent = Runtime.Things.RenderRoot,
                    Name = i
                })
            end
            Bench.End()

            local Bench2 = Profiler.Benchmark("Destroy all")
            for _, object in pairs(Objects) do
                object:Destroy()
            end

            table.clear(Objects)
            Bench2.End()
        end,
        ["Infuriate me x20"] = function()
            for i = 1,20 do
                Runtime.Services.Service("SatisfactoryService"):InfuriateMe()
            end
        end,
        ["Test Unload"] = function()
            Runtime.Services.Service("RuntimeService"):Unload()
        end
    }

    function Macros.Init()
        Studio.Components.CreateStyle("ListLayout",{
            Parent = Macros.Container
        })

        for Name, Macro in pairs(Macros.MacroList) do
            Studio.Components.CreateStyle("TextButton", {
                Size = Pivot2D.FromScale(1,0.1),
                Clicked = Macro,
                Text = Name,
                Parent = Macros.Container
            })
        end
    end

    return Macros
end