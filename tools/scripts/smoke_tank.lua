-- Smoke-Test: Fenster fuer den Tank (Phase 2). Vorab-Hinweise, Vorschau "Danach",
-- Boss-Tipp im Kampf, Fraktionsfilter, optionale Bosse ausblenden, Uebersicht,
-- geschlossenes Fenster bleibt in derselben Instanz zu.
-- Aufruf: lua5.1 tools/scripts/smoke_tank.lua
package.path = "tools/scripts/?.lua;" .. package.path
local mock = require("wowmock")
local state = { quests = {}, subzone = "Kammer der Buße", mapID = 302, faction = "Horde" }
mock.install(state)
GetLocale = function() return "deDE" end
mock.loadToc("ForeverDungeonGuide", "ForeverDungeonGuide.toc", "ForeverDungeonGuide")
mock.fire("ADDON_LOADED", "ForeverDungeonGuide")
mock.fire("PLAYER_ENTERING_WORLD")
local main = ForeverDungeonGuideFrame
local DB = ForeverDungeonGuideDB
local function clickRoute(id)
    main.routeBtn:Click()
    for _, f in ipairs(mock.frames) do if rawget(f, "route") and f.route.id == id then f:Click() end end
end
local function count() return tonumber(main.status:GetText():match("von (%d+)")) end
local function shown(fs) return fs:IsShown() and (fs:GetText() or "") ~= "" end
local function setOpt(cb, on) cb:SetChecked(on); cb:GetScript("OnClick")(cb) end

clickRoute("SM_GRAVEYARD")

-- 1) Vorab-Hinweise beim ersten Schritt, danach nicht mehr; Vorschau auf den naechsten Schritt
assert(main.status:GetText():find("Schritt 1 von"), main.status:GetText())
assert(shown(main.notes) and main.notes:GetText():find("^Vorab: Kein Schlüssel"), "Vorab-Hinweis fehlt")
assert(shown(main.nextStep) and main.nextStep:GetText():find("^Danach: Weg %- Dem Gang folgen"), main.nextStep:GetText())
ForeverDungeonGuide_Next()
assert(not shown(main.notes), "Vorab-Hinweis nur beim ersten Schritt")

-- 2) Fraktionsfilter: Horde sieht den Horde-Schritt (Vorrel), Allianz nicht
local horde = count()
state.faction = "Alliance"
main.next:Click(); main.prev:Click()
local alliance = count()
assert(alliance == horde - 1, "Allianz sollte einen Schritt weniger sehen: " .. horde .. "/" .. alliance)
main.optBtn:Click()
local opt = ForeverDungeonGuideOptions
setOpt(opt.cbFaction, true)
assert(count() == horde, "Option 'andere Fraktion anzeigen' wirkt nicht")
setOpt(opt.cbFaction, false)
state.faction = "Horde"

-- 3) Optionale Bosse ausblenden
setOpt(opt.cbOptional, true)
assert(count() == horde - 1, "optionaler Boss sollte ausgeblendet sein")
setOpt(opt.cbOptional, false)
assert(count() == horde)

-- 4) Im Kampf: Tipp beim Weg-Schritt weg, beim Boss-Schritt bleibt er
main.prev:Click()   -- Schritt 1 hat einen Tipp
assert(shown(main.hint))
mock.fire("PLAYER_REGEN_DISABLED")
assert(not shown(main.hint), "Weg-Tipp sollte im Kampf ausgeblendet sein")
assert(shown(main.nextStep), "Vorschau auch im Kampf")
mock.fire("PLAYER_REGEN_ENABLED")
local thalnos = 9
ForeverDungeonGuideCharDB.progressId.SM_GRAVEYARD = thalnos
main.next:Click(); main.prev:Click()
assert(main.body:GetText():find("Thalnos"), main.body:GetText())
mock.fire("PLAYER_REGEN_DISABLED")
assert(shown(main.hint) and main.hint:GetText():find("Feuernova"), "Boss-Tipp muss im Kampf bleiben")
mock.fire("PLAYER_REGEN_ENABLED")

-- 5) Uebersicht: Vorab-Hinweis oben, Grund fuer ausgeblendete Schritte, Tooltip
state.faction = "Alliance"
ForeverDungeonGuide_Overview()
local ov = ForeverDungeonGuideOverview
assert(ov.notes:GetText():find("^Vorab:"), "Vorab fehlt in der Übersicht")
local found = false
for _, r in ipairs(ov.rows) do
    if r:IsShown() and r.label:GetText():find("andere Fraktion") then found = true end
end
assert(found, "Grund 'andere Fraktion' fehlt in der Übersicht")
ov.rows[1]:GetScript("OnEnter")(ov.rows[1])
state.faction = "Horde"

-- 6) Fenster selbst geschlossen: bleibt in derselben Instanz zu, in der naechsten geht es auf
ForeverDungeonGuide_Toggle()   -- schliessen
assert(not main:IsShown())
mock.fire("PLAYER_ENTERING_WORLD")
assert(not main:IsShown(), "Fenster sollte in derselben Instanz zu bleiben")
state.outside = true
mock.fire("PLAYER_ENTERING_WORLD")
state.outside = nil
mock.fire("PLAYER_ENTERING_WORLD")
assert(main:IsShown(), "in der nächsten Instanz sollte das Fenster wieder aufgehen")

for _, l in ipairs(DB.diag) do assert(not l:find("FEHLER"), l) end
print("SMOKE OK")
