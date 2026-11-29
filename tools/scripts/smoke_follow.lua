-- Smoke-Test: Mitlaufen und Fluegel-Erkennung im Scharlachroten Kloster, nachgestellt nach
-- dem echten Run vom 2026-11-29 (Bereichsfolge und Encounter-IDs aus dem Export; der
-- Forever-Client liefert im Kloster keine Karten-ID, alle Fluegel haben Instanz 189).
-- Aufruf: lua5.1 tools/scripts/smoke_follow.lua
package.path = "tools/scripts/?.lua;" .. package.path
local mock = require("wowmock")
local GENERIC = "Das Scharlachrote Kloster"
local state = { quests = { [1048] = true }, faction = "Horde", noMap = true,
    zone = GENERIC, instanceName = "Scharlachrotes Kloster", instanceID = 189, subzone = GENERIC }
mock.install(state)
GetLocale = function() return "deDE" end
local ns = mock.loadToc("ForeverDungeonGuide", "ForeverDungeonGuide.toc", "ForeverDungeonGuide")
mock.fire("ADDON_LOADED", "ForeverDungeonGuide")
local DB, CDB = ForeverDungeonGuideDB, ForeverDungeonGuideCharDB
local main = ForeverDungeonGuideFrame

local function area(name) state.subzone = name; mock.fire("ZONE_CHANGED") end
local function kill(id, name) mock.fire("ENCOUNTER_START", id, name); mock.fire("ENCOUNTER_END", id, name, 1, 5, 1) end
local function cur() local r = ns.Current(); return r.id, ns.GetSteps(r)[ns.GetIndex(r)].id end
local function expect(route, id, why)
    local r, s = cur()
    assert(r == route and s == id, why .. ": erwartet " .. route .. " #" .. tostring(id) .. ", ist " .. r .. " #" .. tostring(s))
end
local function shown(fs) return fs:IsShown() and (fs:GetText() or "") ~= "" end

---------------------------------------------------------------------------
-- 1) Betreten: Fluegel unklar -> Auswahlknoepfe im Fenster
---------------------------------------------------------------------------
mock.fire("PLAYER_ENTERING_WORLD")
assert(main:IsShown() and ns.ambiguous, "beim Betreten ist der Fluegel unklar")
local labels = {}
for _, b in ipairs(main.wingBtns) do if b:IsShown() then labels[#labels + 1] = b:GetText() end end
assert(#labels == 4 and table.concat(labels, ","):find("Friedhof") and table.concat(labels, ","):find("Bibliothek"),
    "Fluegel-Knoepfe fehlen: " .. table.concat(labels, ","))

---------------------------------------------------------------------------
-- 2) Friedhof wie im echten Run: nichts klicken, das Addon laeuft mit
---------------------------------------------------------------------------
area("Die Kammer der Buße")
assert(not ns.ambiguous, "Kammer der Buße erkennt den Friedhof")
expect("SM_GRAVEYARD", 3, "Kammer der Buße")
assert(shown(main.autoNote) and main.autoNote:GetText():find("Kammer der Buße"), "Hinweis 'automatisch weiter' fehlt")
for _, b in ipairs(main.wingBtns) do assert(not b:IsShown(), "Fluegel-Knoepfe sollten weg sein") end
kill(444, "Befrager Vishas")
expect("SM_GRAVEYARD", 5, "nach Vishas (Horde: Vorrel)")
assert(main.autoNote:GetText():find("Befrager Vishas"), main.autoNote:GetText())
assert(DB.data.obs.SM_GRAVEYARD.steps[4].encounters["444:Befrager Vishas"] == 1, "Encounter Vishas zugeordnet")
area(GENERIC)
expect("SM_GRAVEYARD", 5, "allgemeiner Bereich darf nichts aendern")
area("Der Unglückselige Kreuzgang")
expect("SM_GRAVEYARD", 6, "Friedhofsgelände")
area(GENERIC)
area("Das Ehrengrabmal")
expect("SM_GRAVEYARD", 9, "Ehrengrabmal")
kill(2779, "Blutmagier Thalnos")
expect("SM_GRAVEYARD", 10, "nach Thalnos")
assert(ns.IsDone(ns.Current()), "Friedhof ist durch")
-- Rueckweg durch fruehere Raeume: bleibt am Ende
area("Der Unglückselige Kreuzgang"); area(GENERIC); area("Die Kammer der Buße"); area(GENERIC)
expect("SM_GRAVEYARD", 10, "Rueckweg darf nicht zurueckspringen")
local gyRun = ns.currentRun
assert(gyRun and gyRun.route == "SM_GRAVEYARD" and gyRun.moved, "Friedhof-Run")

---------------------------------------------------------------------------
-- 3) Raus und direkt in die Bibliothek (neue Instanz, sieht beim Betreten gleich aus)
---------------------------------------------------------------------------
state.outside = true; state.zone, state.subzone = "Tirisfal", "Das Große Vestibül"
mock.fire("PLAYER_ENTERING_WORLD")
state.outside = nil; state.zone, state.subzone = GENERIC, GENERIC
mock.fire("PLAYER_ENTERING_WORLD")
expect("SM_GRAVEYARD", 1, "erledigte Route beginnt beim Betreten neu")
area("Der Kreuzgang des Jägers")
expect("SM_LIBRARY", 3, "Kreuzgang des Jägers erkennt die Bibliothek")
assert(gyRun.finish and #DB.data.runs == 2 and DB.data.runs[2].route == "SM_LIBRARY",
    "Friedhof-Run abgeschlossen, neuer Bibliothek-Run")
assert(gyRun.finish == gyRun.pausedAt, "Friedhof-Run endet beim Verlassen, nicht beim Fluegelwechsel")
-- Quest-Hinweis am Boss-Schritt (1048 ist im Log, die Allianz-Quest nicht anzeigen)
assert(shown(main.questInfo) and main.questInfo:GetText():find("Into the Scarlet Monastery"), "Quest-Hinweis fehlt")
assert(not main.questInfo:GetText():find("In the Name of the Light"), "Allianz-Quest darf nicht erscheinen")
kill(446, "Hundemeister Loksey")
expect("SM_LIBRARY", 6, "nach Loksey: Galerie (ohne die alten Quest-Klickschritte)")
area(GENERIC); area("Die Galerie der Schätze")
expect("SM_LIBRARY", 6, "schon in der Galerie")
area(GENERIC); area("Das Athenaeum")
expect("SM_LIBRARY", 8, "Athenaeum")
kill(447, "Arkanist Doan")
expect("SM_LIBRARY", 12, "nach Doan: Truhe mit dem Schlüssel")

---------------------------------------------------------------------------
-- 4) Der allgemeine Bereich wird weder angelernt noch beim Pruefen gemerkt
---------------------------------------------------------------------------
area(GENERIC)
ns.MarkVerified(ns.Current(), ns.GetIndex(ns.Current()))
for rid, L in pairs(DB.data.learned) do
    assert(not (L.subzones and L.subzones[GENERIC]), "allgemeiner Bereich angelernt bei " .. rid)
end
local p = DB.overlay.SM_LIBRARY.steps[12]
assert(p.verified and p.seen == nil, "allgemeiner Bereich darf nicht als gesehen gelten")

---------------------------------------------------------------------------
-- 5) Mitlaufen aus: nichts bewegt sich von selbst
---------------------------------------------------------------------------
DB.settings.autoFollow = false
ns.FreshStart(ns.Current())
area("Der Kreuzgang des Jägers")
expect("SM_LIBRARY", 1, "ohne Mitlaufen bleibt der Schritt")
kill(446, "Hundemeister Loksey")
expect("SM_LIBRARY", 1, "ohne Mitlaufen kein Sprung nach dem Bosskill")
assert(ns.bossHint and ns.bossHint.idx, "Boss-Hinweis mit Springen bleibt im Handbetrieb")
main.optBtn:Click()
local opt = ForeverDungeonGuideOptions
assert(not opt.cbAuto:GetChecked())
opt.cbAuto:SetChecked(true); opt.cbAuto:GetScript("OnClick")(opt.cbAuto)
assert(DB.settings.autoFollow == true)

for _, l in ipairs(DB.diag) do assert(not l:find("FEHLER"), l) end
print("SMOKE OK")
