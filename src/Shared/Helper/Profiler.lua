local Profiler = {}

function Profiler.Init()
    print("Framecap is targeting "..(Runtime.FrameCap*1000).."ms")
end

function Profiler.Benchmark(Name, AlertStart)
    local Benchmark = {}

    local Start = Utils.GetTime()

    if AlertStart then
        printVerbose("Starting Benchmark: "..Name)
    end

    function Benchmark.End()
        local Diff = Utils.GetTime() - Start

        printVerbose("Completed Benchmark: "..Name.." in "..tostring(Diff*1000).."ms")
    end

    return Benchmark
end

if Dream then
    function Profiler.Start(Name)
        Dream.delton:start(Name)

        if Profiler.Frame then
            Jprof.push(Name)
        end
    end

    function Profiler.EndStart(Name)
        Dream.delton:stop(Name)
        Dream.delton:start(Name)

        if Profiler.Frame then
            Jprof.pop()
            Jprof.push(Name)
        end
    end

    function Profiler.End(Name)
        Dream.delton:stop(Name)

        if Profiler.Frame then
            Jprof.pop(Name)
        end
    end

    function Profiler.Step()
        Dream.delton:step()
    end

    function Profiler.Render()
        Dream.delton:present()
    end

    function Profiler.Quit()
        Jprof.write("prof.mpack")
    end
else
    function Profiler.Start(Name)
        if Profiler.Frame then
            Jprof.push(Name)
        end
    end

    function Profiler.EndStart(Name)
        if Profiler.Frame then
            Jprof.pop()
            Jprof.push(Name)
        end
    end

    function Profiler.End(Name)
        if Profiler.Frame then
            Jprof.pop(Name)
        end
    end

    function Profiler.Step()
    end

    function Profiler.Render()
    end

    function Profiler.Quit()
        Jprof.write("prof.mpack")
    end
end

return Profiler