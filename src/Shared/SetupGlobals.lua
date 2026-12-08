-- Seperate parts of the game (AHEM. AHEM. engine. -konadi) like the runtime will also have their own globals
-- in the future we could perhaps make an api for handling creation of globals, depends tho
return function ()
    -- Polyfill and Dependencies
    utf8 = require("Shared.Packages.utf8")
    require("Shared.Packages.LuauPolyfill")

    -- Define base flags
    POLYFILL_FLAGS = {
        Verbose = FLAGS.Verbose, -- If verbose printing is enabled
        ExternalOutput = FLAGS.ExternalOutput,
        utf8 = true -- If you do not have a utf8 library, set this to false
    }
    print("Polyfill Ready, Loading shared components")

    -- Packages
    printVerbose("Setting up LUA packages")
    JSON = require("Shared.Packages.json")
    TweenFunctions = require("Shared.Packages.Tweener")
    DiscordRPC = require("Shared.Packages.discordRPC")
    NAML = require("Shared.Packages.NAML")

    if love then
        Dream = require("Shared.Packages.3DreamEngine")
        require("Shared.Packages.lovezip")
    end

    require("table.clear")

    printVerbose("Setting up C Packages")
    Platform = require("Shared.Packages.Platform")
    NativeFS = require("Shared.Packages.nativefs")

    -- Helpers
    printVerbose("Setting up helpers & types")
    Filesystem = require("Shared.Helper.Filesystem")
    Signal = require("Shared.Helper.Signal")
    Scheduler = require("Shared.Helper.Scheduler")
    Utils = require("Shared.Helper.Utils")
    LoveEvents = require("Shared.Helper.LoveEvents")
    Profiler = require("Shared.Helper.Profiler")

    -- Types
    require("Shared.SetupTypes")()

    -- Globals
    GlobalTick = 0

    --Example()

    -- Load the second stage of globals
    return function()
        Jolt = require("Shared.Packages.JoltPhys")
        Jolt.Init()
    end
end
