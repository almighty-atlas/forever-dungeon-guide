-- Smoke-Test fuer FDG_Probe: lua5.1 tools/scripts/smoke_probe.lua
package.path = "tools/scripts/?.lua;" .. package.path
local mock = require("wowmock")
mock.install({ quests = { [1048] = true } })
mock.loadToc("tools/FDG_Probe", "FDG_Probe.toc", "FDG_Probe")
mock.fire("ADDON_LOADED", "FDG_Probe")
mock.fire("PLAYER_ENTERING_WORLD")
mock.fire("ZONE_CHANGED_INDOORS")
mock.fire("ENCOUNTER_END", 1, "Herod", 1, 5, 1)
mock.fire("COMBAT_LOG_EVENT_UNFILTERED")
mock.fire("NAME_PLATE_UNIT_ADDED", "nameplate1")
for _, c in ipairs({ "", "mark Treppe oben", "quest 1048", "quest", "quests", "events", "copy", "help", "clear" }) do
  SlashCmdList["FDGPROBE"](c)
end
for _, l in ipairs(mock.chat) do print((l:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))) end
assert(#FDG_ProbeDB.log >= 1)
for _, l in ipairs(mock.chat) do assert(not l:find("Interner Fehler") and not l:find("Fehler im Event"), l) end
print("SMOKE OK")
