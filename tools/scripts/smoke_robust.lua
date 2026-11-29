-- Smoke-Test: Robustheit gegen Eigenheiten neuerer Clients (12.x) und Faehigkeiten-Check.
-- Fehlende Templates, Fehler in der Datensammlung, Chat-Sperre, UTF-8-Kuerzung, geheime
-- Boss-Werte, doppelte Bosskill-Meldungen, Weitermachen-Abfrage, Journal im Export.
-- Aufruf: lua5.1 tools/scripts/smoke_robust.lua
package.path = "tools/scripts/?.lua;" .. package.path
local mock = require("wowmock")
local state = {
    quests = {}, subzone = "Waffenkammer", mapID = 435,
    missingTemplates = { UIPanelScrollFrameTemplate = true, InputBoxTemplate = true },
    journal = {
        { id = 311, name = "Scharlachrotes Kloster", areaMapID = 435, instanceID = 189,
          encounters = { { "Herod", 101, 1145 }, { "Hundemeister Loksey", 102, 1146 } } },
    },
}
mock.install(state)
local sent = {}
IsInGroup = function() return true end
SendChatMessage = function(msg, channel) sent[#sent + 1] = { msg = msg, channel = channel } end
GetLocale = function() return "deDE" end

local ns = mock.loadToc("ForeverDungeonGuide", "ForeverDungeonGuide.toc", "ForeverDungeonGuide")
mock.fire("ADDON_LOADED", "ForeverDungeonGuide")
mock.fire("PLAYER_ENTERING_WORLD")
local main = ForeverDungeonGuideFrame
local DB, CDB = ForeverDungeonGuideDB, ForeverDungeonGuideCharDB
local function chatHas(pat)
    for _, l in ipairs(mock.chat) do if l:find(pat) then return true end end
    return false
end
local function clickRoute(id)
    main.routeBtn:Click()
    for _, f in ipairs(mock.frames) do if rawget(f, "route") and f.route.id == id then f:Click() end end
end
clickRoute("SM_ARMORY")

-- 1) Faehigkeiten-Check lief beim Betreten, fehlende Templates werden gemeldet
assert(DB.caps and DB.caps.instanz, "Faehigkeiten-Check fehlt")
assert(DB.caps.instanz.templates.UIPanelScrollFrameTemplate:find("FEHLER"), "fehlendes Template nicht erkannt")
assert(DB.caps.instanz.templates.UIPanelButtonTemplate == "ok")
assert(DB.caps.instanz.apis["C_ChatInfo.InChatMessagingLockdown"] == true)
assert(DB.caps.instanz.faction == "Horde")

-- 2) Export und Editor funktionieren trotz fehlender Templates (Rueckfall ohne Template)
main.exportBtn:Click()
local exp = ForeverDungeonGuideExport.edit:GetText()
assert(exp:find("caps = {") and exp:find("Hundemeister Loksey") and exp:find("1146"), "Journal/caps fehlt im Export")
local data = assert(loadstring(exp))()
assert(data.caps.journal.vorhanden == true and data.caps.journal.instances[1].encounters[1].encounterID == 1145)
assert(data.caps.journal.instances[1].instanceID == 189)
main.edit:Click()
assert(ForeverDungeonGuideEditor:IsShown(), "Editor ohne InputBoxTemplate")
ForeverDungeonGuideEditor:Hide()

-- 3) Fehler in der Datensammlung blockiert "Weiter" nicht und erscheint genau einmal im Chat
local orig = ns.Data.OnStepLeave
ns.Data.OnStepLeave = function() error("Testfehler Datensammlung") end
local before = CDB.progress.SM_ARMORY or 1
ForeverDungeonGuide_Next()
assert(CDB.progress.SM_ARMORY == before + 1, "Weiter blockiert durch Datensammlungs-Fehler")
ForeverDungeonGuide_Next()
local n = 0
for _, l in ipairs(mock.chat) do if l:find("Testfehler Datensammlung") then n = n + 1 end end
assert(n == 1, "Fehler sollte genau einmal im Chat stehen, war " .. n)
ns.Data.OnStepLeave = orig

-- 4) Fehler beim Betreten (Timer-Aufruf) wird gemeldet statt still zu verschwinden
local origDetect = ns.Detect
ns.Detect = function() error("Testfehler Erkennung") end
mock.fire("PLAYER_ENTERING_WORLD")
assert(chatHas("Testfehler Erkennung") and chatHas("Betreten"), "Fehler beim Betreten nicht gemeldet")
ns.Detect = origDetect

-- 5) Chat-Sperre: nichts senden, lokal anzeigen
state.chatLockdown = true
ForeverDungeonGuide_Post()
assert(#sent == 0, "trotz Chat-Sperre gesendet")
assert(chatHas("gesperrt"), "Hinweis auf Sperre fehlt")
state.chatLockdown = false
ForeverDungeonGuide_Post()
assert(#sent == 1 and sent[1].msg:find("^%[Guide%]"), "ohne Sperre sollte gesendet werden")

-- 6) UTF-8-sicher kuerzen
local long = string.rep("Tür ", 120)
local cut = ns.Utf8Trunc(long, 250)
assert(#cut <= 250, "zu lang: " .. #cut)
assert(not cut:find("\195%."), "Umlaut zerschnitten")
assert(ns.Utf8Trunc("kurz", 250) == "kurz")
for i = 240, 256 do
    local t = ns.Utf8Trunc(string.rep("ä", 200), i)
    assert(#t <= i and not t:find("\195%.%.%.$"), "Kuerzung kaputt bei " .. i)
end

-- 7) Geheime Boss-Werte: kein Fehler, nichts Geheimes angelernt, Hinweis trotzdem da
local secId, secName = mock.secret(), mock.secret()
mock.fire("ENCOUNTER_END", secId, secName, 1, 5, 1)
assert(main.boss:GetText():find("Boss besiegt"), "Boss-Hinweis fehlt bei geheimen Werten")
for _, o in pairs(DB.data.obs) do
    for _, so in pairs(o.steps or {}) do
        for k in pairs(so.encounters or {}) do assert(not tostring(k):find("secret"), "geheimer Wert angelernt") end
    end
end
-- success selbst geheim -> kein Bosskill (BOSS_KILL liefert ihn dann)
ns.bossHint = nil
mock.fire("ENCOUNTER_END", 77, "Testboss", 1, 5, mock.secret())
assert(ns.bossHint == nil, "geheimer Erfolg darf nicht als Kill zaehlen")

-- 8) ENCOUNTER_END + BOSS_KILL fuer denselben Kill: nur einmal zaehlen
ns.lastKill = nil
clickRoute("SM_ARMORY")
local herodIdx = 7
ns.GoTo(ns.Current(), herodIdx, "liste")
mock.fire("ENCOUNTER_END", 4711, "Herod", 1, 5, 1)
mock.fire("BOSS_KILL", 4711, "Herod")
local enc = DB.data.obs.SM_ARMORY.steps[herodIdx].encounters
assert(enc["4711:Herod"] == 1, "doppelte Bosskill-Meldung gezaehlt: " .. tostring(enc["4711:Herod"]))
assert(DB.caps.events.ENCOUNTER_END >= 1 and DB.caps.events.BOSS_KILL == 1, "Event-Zaehler fehlen")

-- 9) Weitermachen-Abfrage verschwindet, sobald man selbst weiterschaltet
CDB.lastVisit.SM_ARMORY = 0
mock.fire("PLAYER_ENTERING_WORLD")
assert(main.resumeYes:IsShown(), "Weitermachen-Abfrage fehlt")
ForeverDungeonGuide_Next()
assert(not main.resumeYes:IsShown(), "Abfrage sollte nach Weiter verschwinden")

-- 10) Bericht zeigt Faehigkeiten und Journal
local tmp = os.tmpname()
local fh = io.open(tmp, "w"); fh:write(ForeverDungeonGuideExport.edit:GetText()); fh:close()
local pipe = io.popen("lua5.1 tools/scripts/merge_exports.lua " .. tmp .. " 2>&1")
local report = pipe:read("*a"); pipe:close()
os.remove(tmp)
assert(report:find("Client%-Fähigkeiten") and report:find("UIPanelScrollFrameTemplate"), report)
assert(report:find("Dungeon%-Journal") and report:find("Hundemeister Loksey %(1146%)"), report)

-- Diagnose: nur die absichtlich ausgeloesten Fehler
for _, l in ipairs(DB.diag) do
    if l:find("FEHLER") then assert(l:find("Testfehler"), l) end
end
print("SMOKE OK")
