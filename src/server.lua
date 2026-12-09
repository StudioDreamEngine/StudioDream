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

local LastUpdate = os.clock()
local MaxTicks = nil
local TotalTicks = 0

if MaxTicks then
    print("Running for", MaxTicks, "ticks")
else
    print("Initalization finished, Running server indefinitely")
end

while true do
    if MaxTicks and TotalTicks > MaxTicks then
        print("Ran for", MaxTicks, "ticks, stopping execution.")
        break
    end

    if os.clock() - LastUpdate > 1/60 then -- simple busy wait
        LastUpdate = os.clock()
        TotalTicks = TotalTicks + 1

        Shared.Update(1/60)
    end
end