--[[
    luajit-friendly server version of studiodream
    currently unfinished, finishes initalization, but probably doesnt 
]]

package.path = package.path..";./?/init.lua"

require("Shared")
FLAGS = require("flags")

function DebugLog(msg)
    print("DEBUG LOG: "..msg)
end

Shared.SetupBullet = require("Shared.SetupGlobals")()

print("Initalizing StudioDream Server, things may break!")
Shared.Init({
    "--Target",
    "Empty",
    "--Verbose"
})