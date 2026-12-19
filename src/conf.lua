-- Major.Minor.Patch
local LoveMajor,LoveMinor = love.getVersion()

VERSION = "0.10.1"
TITLE = "(New Pitstop)"
VERSION_FULL = VERSION.." "..TITLE
LOVER_FULL = "(LOVE: "..LoveMajor.."."..LoveMinor..")"

-- It's reccommended to no longer change these, you should instead use the command line arguments (StudioDream --Help)
DEFAULT_FLAGS = require("flags")

function love.conf(t)
    t.window.width = 1570
    t.window.height = 800
    t.window.depth = true
    t.console = true

    t.version = "12.0"
    t.window.title = "StudioDream "..VERSION_FULL
    t.window.resizable = true
    
    t.window.vsync = 0

    t.identity = "StudioDream"
end