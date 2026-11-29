-- Smoke-Test: Datenfundament (Phase 3).
-- Migration der SavedVariables aus 0.2.x, Auflage statt Vollkopie (Routen-Updates kommen an),
-- Fortschritt ueber Schritt-ID, Export-Format 3 und altes Format 2 im Bericht, Anlernen nur
-- beim Benutzen, Erkennung vergessen, Runs ueber Tod/Geisterlauf und /reload, Bereichsnamen
-- pro Sprache. Aufruf: lua5.1 tools/scripts/smoke_data.lua
package.path = "tools/scripts/?.lua;" .. package.path
local mock = require("wowmock")
local state = { quests = {}, subzone = "Waffenkammer", mapID = 435, faction = "Horde" }
mock.install(state)
GetLocale = function() return state.locale or "deDE" end
local ns = mock.loadToc("ForeverDungeonGuide", "ForeverDungeonGuide.toc", "ForeverDungeonGuide")
local armory = ns.GetRoute("SM_ARMORY")

---------------------------------------------------------------------------
-- 1) SavedVariables wie von 0.2.x: Vollkopie der Waffenkammer. _key war die Position in
--    der Datei von Version 1 = heutige Schritt-ID. Dazu ein Schritt, den es inzwischen
--    nicht mehr gibt (id 8, alter Quest-Hinweis): der darf nicht als "neu" auftauchen.
---------------------------------------------------------------------------
local copy = {}
for _, st in ipairs(armory.steps) do
    local c = {}
    for k, v in pairs(st) do if k ~= "id" then c[k] = v end end
    c._key = st.id
    copy[#copy + 1] = c
end
table.insert(copy, 8, { type = "quest", questID = 1048, text = "alter Quest-Hinweis", verified = false, _key = 8 })
copy[1].verified, copy[1].seenSubzone, copy[1].hint = true, "Waffenkammer", nil   -- geprueft, Tipp geloescht
copy[2].text, copy[2].edited = "Eigener Text für Schritt 2", true
table.insert(copy, 4, { type = "move", text = "Eigener neuer Schritt", verified = true, edited = true,
    _key = "n1700000000", seenSubzone = "Trainingsgelände" })
table.remove(copy, 6)   -- = Schritt 5 der Datei geloescht
ForeverDungeonGuideDB = {
    settings = { checkMode = true },
    edits = { SM_ARMORY = { baseVersion = 1, changed = "2026-11-28 20:00:00", steps = copy } },
    diag = {},
    data = { learned = {}, runs = {},
        obs = { SM_ARMORY = { v = 1, steps = { [3] = { n = 2, secs = 60, subzones = {}, mapIDs = {}, encounters = {} } } } } },
}
ForeverDungeonGuideCharDB = { progress = { SM_ARMORY = 4 }, selected = "SM_ARMORY", lastVisit = {} }
mock.fire("ADDON_LOADED", "ForeverDungeonGuide")
local DB, CDB = ForeverDungeonGuideDB, ForeverDungeonGuideCharDB

assert(DB.schema == 2 and DB.edits == nil and DB.legacyEdits.SM_ARMORY, "Migration 1->2 fehlt")
local ov = DB.overlay.SM_ARMORY
assert(ov.steps[1].verified == true and ov.steps[1].seen.deDE == "Waffenkammer" and ov.steps[1].cleared.hint, "Schritt 1")
assert(ov.steps[2].text == "Eigener Text für Schritt 2", "Schritt 2")
assert(ov.steps[5].deleted == true, "Schritt 5 geloescht")
assert(ov.steps[3] == nil and ov.steps[4] == nil, "unveraenderte Schritte brauchen keine Auflage")
assert(#ov.added == 1 and ov.added[1].id == "n1700000000" and ov.added[1].after == 3, "eigener Schritt")
local steps = ns.GetSteps(armory)
assert(#steps == #armory.steps, "11 - 1 geloescht + 1 neu = " .. #armory.steps .. ", war " .. #steps)
assert(steps[1].hint == nil and steps[1].verified == true, "Auflage auf Schritt 1")
assert(steps[4].text == "Eigener neuer Schritt" and steps[4].seen.deDE == "Trainingsgelände")
for _, st in ipairs(steps) do assert(st.id ~= 5, "geloeschter Schritt sichtbar") end
assert(ns.GetIndex(armory) == 4 and steps[4].id == "n1700000000", "Fortschritt nach Migration")
-- Anzeige: gepflegter Name aus der Datei vor dem beim Pruefen gesehenen; ohne Datei-Namen der gesehene
assert(ns.AreaName(steps[1]) == "Das Große Vestibül" and steps[1].seen.deDE == "Waffenkammer")
assert(ns.AreaName(steps[4]) == "Trainingsgelände")

---------------------------------------------------------------------------
-- 2) Neue Routen-Version: Verbesserungen aus der Datei kommen an, eigene bleiben
---------------------------------------------------------------------------
local oldText, oldVersion = armory.steps[3].text, armory.version
armory.steps[3].text = "Verbesserter Text aus der Datei"
table.insert(armory.steps, 3, { id = 12, type = "move", text = "Neuer Datei-Schritt", verified = false })
armory.version = 2
ns.InvalidateSteps(armory)
local function byId(id) for k, st in ipairs(ns.GetSteps(armory)) do if st.id == id then return st, k end end end
assert(byId(3).text == "Verbesserter Text aus der Datei", "Datei-Verbesserung kommt nicht an")
assert(byId(2).text == "Eigener Text für Schritt 2", "eigene Aenderung verloren")
local _, k12 = byId(12)
local _, k3 = byId(3)
local _, kn = byId("n1700000000")
assert(k12 < k3 and k3 < kn, "Reihenfolge nach Routen-Update")
assert(ns.GetSteps(armory)[ns.GetIndex(armory)].id == "n1700000000", "Fortschritt bleibt am Schritt")
table.remove(armory.steps, 3)
armory.steps[3].text, armory.version = oldText, oldVersion
ns.InvalidateSteps(armory)

---------------------------------------------------------------------------
-- 3) Bearbeiten im neuen Modell: Aendern, auf Datei-Stand zurueck, Feld leeren, Loeschen
---------------------------------------------------------------------------
mock.fire("PLAYER_ENTERING_WORLD")
assert(armory.steps[4].hint, "Testannahme: Schritt 4 hat einen Tipp")
local _, k4 = byId(4)
ns.UpdateStep(armory, k4, { type = "move", text = armory.steps[4].text, hint = "", verified = false })
assert(DB.overlay.SM_ARMORY.steps[4].text == nil, "unveraenderter Text darf nicht gespeichert werden")
assert(DB.overlay.SM_ARMORY.steps[4].cleared.hint, "geleerter Tipp muss gemerkt werden")
assert(byId(4).hint == nil)
-- Quest-Schritt zum Weg-Schritt machen: questID muss weg (RFD, Schritt id 8 = Quest 3525)
local rfd = ns.GetRoute("RFD")
local rfdK
for k, st in ipairs(ns.GetSteps(rfd)) do if st.id == 8 then rfdK = k end end
assert(ns.GetSteps(rfd)[rfdK].questID == 3525, "Testannahme: RFD id 8 ist Quest 3525")
ns.UpdateStep(rfd, rfdK, { type = "move", text = "Quest als Weg", hint = "", verified = true })
assert(ns.GetSteps(rfd)[rfdK].questID == nil and DB.overlay.RFD.steps[8].cleared.questID, "questID bei Typwechsel")
local n = #ns.GetSteps(armory)
local _, kn2 = byId("n1700000000")
ns.DeleteStep(armory, kn2)
assert(#ns.GetSteps(armory) == n - 1 and #DB.overlay.SM_ARMORY.added == 0, "eigenen Schritt loeschen")

---------------------------------------------------------------------------
-- 4) Export Format 3 + altes Format 2 im Bericht
---------------------------------------------------------------------------
ForeverDungeonGuideFrame:Show()
ForeverDungeonGuideFrame.exportBtn:Click()
local exp = ForeverDungeonGuideExport.edit:GetText()
local data = assert(loadstring(exp))()
assert(data.format == 3 and data.overlay.SM_ARMORY.steps[2].text and data.routes.SM_ARMORY == armory.version)
local legacySteps = {}
for i, st in ipairs(ns.GetRoute("SM_LIBRARY").steps) do
    local c = {}
    for k2, v in pairs(st) do if k2 ~= "id" then c[k2] = v end end
    c._key = i
    legacySteps[i] = c
end
legacySteps[2].verified, legacySteps[2].seenSubzone = true, "Huntsman's Cloister"
local legacy = "return " .. ns.Data.Literal({ format = 2, addon = "0.2.0", locale = "enUS", learned = {}, obs = {},
    runs = {}, edits = { SM_LIBRARY = { baseVersion = 1, steps = legacySteps } } })
local f1, f2 = os.tmpname(), os.tmpname()
local fh = io.open(f1, "w"); fh:write(exp); fh:close()
fh = io.open(f2, "w"); fh:write(legacy); fh:close()
local pipe = io.popen("lua5.1 tools/scripts/merge_exports.lua " .. f1 .. " " .. f2 .. " 2>&1")
local report = pipe:read("*a"); pipe:close()
os.remove(f1); os.remove(f2)
for _, pat in ipairs({ "#1 geändert %(geprüft%): hint: .-; Bereich deDE: Waffenkammer", "#2 geändert", "#5 GELÖSCHT",
    "#4 geändert %(ungeprüft%): hint:", "altes Format", "#2 geprüft, Bereich enUS: Huntsman's Cloister" }) do
    assert(report:find(pat), "Bericht: '" .. pat .. "' fehlt\n" .. report)
end
assert(not report:find("SM_LIBRARY.-#1 geändert"), "unveraenderte Felder im alten Format als Aenderung gemeldet")

---------------------------------------------------------------------------
-- 5) Anlernen: nur beim Benutzen, eindeutig erkannt = nur ansehen, vergessen
---------------------------------------------------------------------------
local function clickRoute(id)
    local main = ForeverDungeonGuideFrame
    main.routeBtn:Click()
    for _, fr in ipairs(mock.frames) do if rawget(fr, "route") and fr.route.id == id then fr:Click() end end
end
-- (der beim Pruefen gemerkte Bereich "Waffenkammer" wuerde den Fluegel schon eindeutig
-- erkennen -> fuer diesen Test ein unbekannter Bereich)
assert(ns.Detect().id == "SM_ARMORY", "gemerkter Bereich erkennt den Fluegel")
state.subzone = "Unbekannter Gang"
DB.data.learned = {}
mock.fire("PLAYER_ENTERING_WORLD")
assert(ns.ambiguous, "Kloster ohne Gelerntes ist mehrdeutig")
clickRoute("SM_LIBRARY")                      -- Fehlklick ...
clickRoute("SM_ARMORY")                       -- ... gleich korrigiert, noch nichts benutzt
assert(DB.data.learned.SM_LIBRARY == nil and DB.data.learned.SM_ARMORY == nil, "Auswahl allein lernt nichts")
ForeverDungeonGuide_Next()
assert(DB.data.learned.SM_ARMORY.mapIDs[435] == 3 and DB.data.learned.SM_LIBRARY == nil, "Benutzen lernt")
local det, amb = ns.Detect()
assert(det.id == "SM_ARMORY" and not amb, "jetzt eindeutig")
clickRoute("SM_CATHEDRAL")                    -- Nachlesen, waehrend eindeutig erkannt
ForeverDungeonGuide_Next()
assert(DB.data.learned.SM_CATHEDRAL == nil, "Nachlesen darf nicht lernen")
-- Mehrheit: ein einzelner falscher Eintrag kippt die Erkennung nicht
DB.data.learned.SM_LIBRARY = { mapIDs = { [435] = 1 }, instanceIDs = { [189] = 1 } }
assert(ns.Detect().id == "SM_ARMORY", "Mehrheit muss gewinnen")
clickRoute("SM_ARMORY")
ForeverDungeonGuide_Overview()
for _, fr in ipairs(mock.frames) do if rawget(fr, "text") == "Erkennung vergessen" then fr:Click() end end
assert(DB.data.learned.SM_ARMORY == nil, "Erkennung vergessen")

---------------------------------------------------------------------------
-- 6) Runs: Tod/Geisterlauf unterbricht nur, anderer Dungeon schliesst ab, /reload nimmt auf
---------------------------------------------------------------------------
DB.data.runs = {}
ns.currentRun = nil
mock.fire("PLAYER_ENTERING_WORLD")
assert(#DB.data.runs == 1, "Run beim Betreten")
local run = DB.data.runs[1]
state.outside = true
mock.fire("PLAYER_ENTERING_WORLD")
assert(run.left and not run.finish, "Verlassen darf den Run nur unterbrechen")
state.outside = nil
mock.fire("PLAYER_ENTERING_WORLD")
assert(#DB.data.runs == 1 and run.left == nil and not run.finish, "Zurueck im Dungeon: derselbe Run")
ns.currentRun = nil                           -- wie nach /reload
ns.Data.RestoreRun()
assert(ns.currentRun == run, "offener Run nach /reload")
state.zone, state.instanceName, state.instanceID, state.subzone, state.mapID = "Die Todesminen", "Die Todesminen", 36, "Mondbruch", 291
mock.fire("PLAYER_ENTERING_WORLD")
assert(run.finish and #DB.data.runs == 2 and DB.data.runs[2].route == "DEADMINES", "anderer Dungeon = neuer Run")
local old = DB.data.runs[2]
old.last, old.left = old.last - 3600, old.last - 3600
ns.currentRun = nil
ns.Data.RestoreRun()
assert(ns.currentRun == nil and old.finish, "alter Run wird beim Laden abgeschlossen")

---------------------------------------------------------------------------
-- 7) Bereichsnamen pro Sprache (Freunde mit englischem Client)
---------------------------------------------------------------------------
state.locale = "enUS"
state.subzone = "The Deadmines"
local dm = ns.GetRoute("DEADMINES")
ns.MarkVerified(dm, 1)
local p = DB.overlay.DEADMINES.steps[1]
assert(p.seen.enUS == "The Deadmines" and p.seen.deDE == nil, "Bereich pro Sprache")
assert(ns.AreaName(ns.GetSteps(dm)[1]) == "The Deadmines")
state.locale = "deDE"
assert(ns.AreaName(ns.GetSteps(dm)[1]) == "The Deadmines", "ohne deDE-Namen den vorhandenen zeigen")

for _, l in ipairs(DB.diag) do assert(not l:find("FEHLER"), l) end
print("SMOKE OK")
