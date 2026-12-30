print("love.init required main @ "..love.timer.getTime().."s")
require("Shared")
require("ReportLog")

DebugFont = love.graphics.newFont("Assets/Fonts/monaco.ttf",20)

local function SetupModifications()
    -- Fix issue where empty directories return nothing
    local OldGetDirectoryItems = love.filesystem.getDirectoryItems
    love.filesystem.getDirectoryItems = function (dir)
        local Result = OldGetDirectoryItems(dir)
        if Result[1] == "" then Result = {} end

        return Result
    end

    -- __pairs support (https://stackoverflow.com/questions/70466069/pairs-and-ipairs-metamethods-does-not-work-at-all)
    ---@diagnostic disable-next-line: lowercase-global
    raw_pairs = pairs
    pairs = function(t) -- todo: possibility of adding to luaupolyfill
        local metatable = getmetatable(t)
        if metatable and metatable.__pairs then
            return metatable.__pairs(t)
        end
        return raw_pairs(t)
    end

    --apopopop
    --[[local oldpush, oldpop = love.graphics.push, love.graphics.pop

    stack = {}

    love.graphics.push = function(a,path)
        table.insert(stack, path or debug.traceback())
        oldpush(a)
    end

    love.graphics.pop = function(...)
        table.remove(stack)
        oldpop(...)
    end]]
end

local dbglog = {}

function DebugLog(msg)
    love.graphics.setFont(DebugFont)
    love.graphics.clear(0.1,0.1,0.3)
    love.graphics.setColor(1,1,1)

    if #dbglog > 70 then
        table.remove(dbglog, 1)
    end

    table.insert(dbglog, "["..os.clock().."] "..msg)

    love.graphics.print(table.concat(dbglog, "\n"), 6, 0)
    love.graphics.present()
end

function love.load(args)
    SetupModifications()
    local LoveMajor,LoveMinor = love.getVersion( )
    DebugLog("StudioDream V"..VERSION_FULL..", Setting up globals")
    Shared.SetupBullet = require("Shared.SetupGlobals")()
    print("StudioDream V"..VERSION_FULL.." "..LOVER_FULL)

    DebugLog("Starting runtime, hold on!")

    Shared.Init(love.restart or args)

    print("Runtime is ready.")

    love.mouse.setCursor(love.mouse.newCursor("/Assets/Cursors/Main.png", 0,0))
    MYFPSCAPPER9001 = love.timer.getTime()
    DebugLog("Ready!")
end

local ERROR_SEPERATE = "---------------------------------------------------------------------------------------"

function love.errorhandler(msg)
    local success, errormsg = pcall(function()
        local traceback = debug.traceback(msg)

        InternalPrint(false, false, "31", traceback)
        ReportLog.ReportError()

        local crash_extra = "Operating System: "..love.system.getOS()

        local success, msg = pcall(Runtime.OnCrash)
        
        if (not success) then
            crash_extra = crash_extra.."\nCouldnt save project: "..msg.."\n(ABOVE ONLY APPEARS WHEN THE CRASH CALLBACK FAILS, IT IS NOT THE ERROR!)"
        else
            crash_extra = crash_extra.."\nRecovery project was successfully saved"
        end

        local full_trace = crash_extra.."\n"..ERROR_SEPERATE.."\n"..traceback

        -- I'd make this a little better, but eh its fine enough for now
        love.graphics.setCanvas()
        love.graphics.reset()

        love.system.setClipboardText(full_trace)

        love.graphics.origin()
        love.graphics.setColor(0,0,0,0.7)
        love.graphics.rectangle("fill",0,0,love.graphics.getWidth(),love.graphics.getHeight())

        love.graphics.setColor(1,0.2,0.2)

        love.graphics.setFont(DebugFont)

        DebugLog("")
        DebugLog("Something happened! (Non-Recoverable Error)")
        DebugLog("The error has been copied to your clipboard, Press ESC to exit.")
        DebugLog("You can find any extra information needed at "..ReportLog.GetDir())
        DebugLog("")
        for i,v in pairs(string.split(full_trace, "\n")) do
            DebugLog(v)
        end
    end)

    if (not success) then
        love.graphics.setCanvas()
        love.graphics.reset()
        DebugLog("Error in error handling: "..errormsg.."\nOriginal error: "..msg)
    end

    return function()
        love.event.pump()

        for e, a, b, c in love.event.poll() do
            if e == "quit" then
                return 1
            elseif e == "keypressed" and a == "escape" then
                return 1
            end
        end

        if love.timer then
            love.timer.sleep(0.1)
        end
    end
end

function love.draw()
    Shared.Render()

    Profiler.End("frame")
    Profiler.Frame = false

    Profiler.Step()

    if love.keyboard.isDown("f3") then
        Shared.RenderStats()
        Profiler.Render()
    end

    local MYFPSINATOR = love.timer.getTime()
    if MYFPSCAPPER9001 <= MYFPSINATOR then
        MYFPSCAPPER9001 = MYFPSINATOR
        return
    end

    love.timer.sleep(MYFPSCAPPER9001 - MYFPSINATOR)
end

function love.update(dt)
    Profiler.Frame = true
    Profiler.Start("frame")
    MYFPSCAPPER9001 = MYFPSCAPPER9001 + Runtime.FrameCap

    Shared.Update(dt)
end

function love.quit()
    if (not Runtime.RestartRequested) then
        if (not FLAGS.Independent) and (FLAGS.Target == "Client") then
            print("Conditions met to restart to studio, halting quit")

            Runtime.RequestRestart("Studio")
            return true
        end
    end

    print("Gracefully shutting down StudioDream...")
    print("(IF YOU DO NOT SEE THE ABOVE DURING AN ABRUPT EXIT, SOMETHING WENT REALLY WRONG!)")

    Profiler.Frame = true
    Profiler.Start("frame")

    Shared.OnQuit:Invoke()
    ReportLog.ReportLatest()

    Profiler.End("frame")
    Profiler.Quit()
end