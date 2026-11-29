-- Smoke-Test: Anlernen, Erkennung, Fortsetzen, Boss-Hinweis, Übersicht, Questlog-Auswahl,
-- Kampfmodus, Gruppenchat, Export + Zusammenführen. Aufruf: lua5.1 tools/scripts/smoke_learning.lua
package.path = "tools/scripts/?.lua;" .. package.path
local mock = require("wowmock")
local state = { quests = { [1048] = true }, subzone = "Waffenkammer", mapID = 435 }
mock.install(state)
local popups = {}
StaticPopup_Show = function(which, a1, a2, data) popups[#popups + 1] = { which = which, a1 = a1, a2 = a2, data = data } end
local chat = {}
IsInGroup = function() return true end
SendChatMessage = function(msg, channel) chat[#chat + 1] = channel .. ":" .. msg end
GetLocale = function() return "deDE" end

mock.loadToc("ForeverDungeonGuide", "ForeverDungeonGuide.toc", "ForeverDungeonGuide")
mock.fire("ADDON_LOADED", "ForeverDungeonGuide")
mock.fire("PLAYER_ENTERING_WORLD")
local main = ForeverDungeonGuideFrame
local DB, CDB = ForeverDungeonGuideDB, ForeverDungeonGuideCharDB
local function routeName() return main.routeBtn.label:GetText() end
local function clickRoute(id)
    main.routeBtn:Click()
    for _, f in ipairs(mock.frames) do if rawget(f, "route") and f.route.id == id then f:Click() end end
end
local function findButton(label)
    for _, f in ipairs(mock.frames) do if rawget(f, "text") == label then return f end end
end

-- 1) erster Besuch: mehrdeutig, Friedhof vorgeschlagen; Spieler waehlt Waffenkammer.
--    Gelernt wird erst, wenn er in der Route weiterschaltet.
assert(routeName():find("Friedhof"), routeName())
clickRoute("SM_ARMORY")
assert(routeName():find("Waffenkammer"))
assert(DB.data.learned.SM_ARMORY == nil, "nur Auswahl darf noch nichts lernen")
ForeverDungeonGuide_Next()
local L = DB.data.learned.SM_ARMORY
assert(L and L.subzones["Waffenkammer"] == 3 and L.instanceIDs[189] == 3 and L.mapIDs[435] == 3, "Anlernen fehlt")
assert(#DB.data.runs == 1 and DB.data.runs[1].route == "SM_ARMORY")

-- 2) Weiter per Taste -> Beobachtungen pro Schritt (Schritt 1 -> 2 kam schon oben)
ForeverDungeonGuide_Next()
local o = DB.data.obs.SM_ARMORY.steps
assert(o[1] and o[1].n == 1 and o[1].subzones["Waffenkammer"] == 1, "Beobachtung Schritt 1 fehlt")
assert(o[2] and o[2].n == 1)
ForeverDungeonGuide_Prev()
assert(CDB.progress.SM_ARMORY == 2)

-- 3) Bosskill, waehrend man noch weiter vorne steht -> Hinweis + Springen (Handbetrieb,
--    Mitlaufen aus; das Mitlaufen testet smoke_follow.lua)
DB.settings.autoFollow = false
mock.fire("ENCOUNTER_END", 4711, "Herod", 1, 5, 1)
assert(main.boss:GetText():find("Herod"), "Boss-Hinweis fehlt")
assert(main.jumpBtn:IsShown(), "Springen-Knopf fehlt")
main.jumpBtn:Click()
local herodIdx = 7 -- Herod ist Schritt 7 in Routes/SM_Armory.lua
assert(CDB.progress.SM_ARMORY > herodIdx, "nach Springen sollte der Schritt nach Herod aktiv sein: " .. CDB.progress.SM_ARMORY)
assert(DB.data.obs.SM_ARMORY.steps[herodIdx].encounters["4711:Herod"] == 1, "Encounter nicht zugeordnet")
DB.settings.autoFollow = true

-- 4) zweiter Besuch nach langer Pause: angelernte Erkennung + Fortsetzen-Abfrage
CDB.selected = "SM_GRAVEYARD"
CDB.lastVisit.SM_ARMORY = 0
mock.fire("PLAYER_ENTERING_WORLD")
assert(routeName():find("Waffenkammer"), "Erkennung per Angelerntem fehlgeschlagen: " .. routeName())
assert(not main.ambig:IsShown(), "sollte eindeutig sein")
-- Abfrage steht jetzt im Fenster (kein Popup mehr)
for _, p in ipairs(popups) do assert(p.which ~= "FDG_RESUME", "kein Popup mehr erwartet") end
assert(main.resumeNo:IsShown() and main.resumeText:GetText():find("Schritt"), "Fortsetzen-Abfrage fehlt")
main.resumeNo:Click()
assert(CDB.progress.SM_ARMORY == 1, "Von vorn hat nicht zurückgesetzt")
assert(not main.resumeNo:IsShown(), "Abfrage sollte nach Klick weg sein")

-- 5) neuer Dungeon mit unbekanntem deutschen Namen: erst manuell, dann automatisch
state.zone, state.instanceName, state.instanceID, state.subzone, state.mapID = "Die Ertrunkene Stadt", "Die Ertrunkene Stadt", 2001, "Höhle", 9001
CDB.selected = "SM_ARMORY"
mock.fire("PLAYER_ENTERING_WORLD")
assert(routeName():find("Waffenkammer"), "ohne Treffer bleibt die Auswahl")
clickRoute("DROWNED_CITY")
ForeverDungeonGuide_Next()
CDB.selected = "RFD"
mock.fire("PLAYER_ENTERING_WORLD")
assert(routeName():find("Drowned"), "neuer Dungeon nicht angelernt: " .. routeName())

-- 6) Uebersicht: Zeile anklicken springt
ForeverDungeonGuide_Overview()
local ov = ForeverDungeonGuideOverview
assert(ov and ov:IsShown() and #ov.rows >= 5)
ov.rows[4]:Click()
assert(CDB.progress.DROWNED_CITY == 4)
assert(ov.title:GetText():find("Drowned"))

-- 7) Questlog-Auswahl im Editor
main.edit:Click()
local ed = ForeverDungeonGuideEditor
ed.textBox.edit:SetText("")
ed.questPick:Click()
local qp = ForeverDungeonGuideQuestPicker
assert(qp and qp:IsShown() and qp.rows[1])
qp.rows[1]:Click()
assert(ed.questBox:GetText() == "1048" and ed.stepType == "quest" and ed.textBox.edit:GetText():find("Scharlachrote"))
findButton("Abbrechen"):Click()

-- 8) Kampfmodus
mock.fire("PLAYER_REGEN_DISABLED")
assert(not main.ok:IsShown() and not main.exportBtn:IsShown(), "Kampfmodus sollte Knöpfe ausblenden")
mock.fire("PLAYER_REGEN_ENABLED")
assert(main.ok:IsShown() and main.exportBtn:IsShown())

-- 9) Optionen: Größe/Deckkraft/Sperre
main.optBtn:Click()
local opt = ForeverDungeonGuideOptions
local before = DB.settings.scale
findButton("+"):Click()
assert(DB.settings.scale > before)
opt.cbLock:SetChecked(true); opt.cbLock:GetScript("OnClick")(opt.cbLock)
assert(DB.settings.locked == true)

-- 10) Gruppenchat
ForeverDungeonGuide_Post()
assert(chat[1] and chat[1]:find("^INSTANCE_CHAT:%[Guide%]") or chat[1]:find("^PARTY:%[Guide%]"), tostring(chat[1]))

-- 11) Export -> Datei -> Zusammenfuehren
main.exportBtn:Click()
local exp = ForeverDungeonGuideExport.edit:GetText()
local tmp = os.tmpname()
local fh = io.open(tmp, "w"); fh:write(exp); fh:close()
local pipe = io.popen("lua5.1 tools/scripts/merge_exports.lua " .. tmp .. " 2>&1")
local report = pipe:read("*a"); pipe:close()
os.remove(tmp)
assert(report:find("## SM_ARMORY") and report:find("Erkennung") and report:find("4711:Herod"), report)
assert(report:find("## DROWNED_CITY") and report:find("Die Ertrunkene Stadt"), report)

for _, l in ipairs(DB.diag) do assert(not l:find("FEHLER"), l) end
for i, r in ipairs(DB.data.runs) do print("run", i, r.route, r.reason, r.maxStep, r.finish and "fertig" or "offen") end
print(report:sub(1, 300))
print("SMOKE OK")
