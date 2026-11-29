-- ForeverDungeonGuide - Faehigkeiten-Check: Was kann dieser Client wirklich?
--
-- Ergebnis steht in ForeverDungeonGuideDB.caps und im Export (Abschnitt "caps"):
--   caps.draussen / caps.instanz = Momentaufnahme (APIs, Karte, Position, Etagen, Journal,
--                                  Eingaenge, Wegpunkte, Chat-Sperre, Templates)
--   caps.events                  = wie oft ENCOUNTER_START / ENCOUNTER_END / BOSS_KILL kamen
--   caps.journal                 = alle Instanzen aus dem Dungeon-Journal mit Bossen
--                                  (lokalisierte Namen + Encounter-IDs), falls der Client es hat
-- Nur Lesezugriffe, alles ueber ns.Call abgesichert.

local _, ns = ...
local C = {}
ns.Caps = C

local function db()
    local DB = ForeverDungeonGuideDB
    if type(DB) ~= "table" then return nil end
    DB.caps = DB.caps or {}
    return DB.caps
end

-- Nur einfache, nicht geheime Werte speichern.
local function plain(v)
    if v == nil then return nil end
    if ns.IsSecret(v) then return "<secret>" end
    local t = type(v)
    if t == "string" or t == "number" or t == "boolean" then return v end
    return t
end

local function has(path)
    local cur = _G
    for part in string.gmatch(path, "[^%.]+") do
        if type(cur) ~= "table" then return false end
        cur = cur[part]
    end
    return type(cur) == "function"
end

-- APIs, von denen spaetere Funktionen abhaengen
C.APIS = {
    "issecretvalue", "canaccesssecrets",
    "C_ChatInfo.SendChatMessage", "SendChatMessage", "C_ChatInfo.InChatMessagingLockdown",
    "C_RestrictedActions.IsAddOnRestrictionActive",
    "C_Map.GetBestMapForUnit", "C_Map.GetMapInfo", "C_Map.GetPlayerMapPosition",
    "C_Map.GetMapGroupID", "C_Map.GetMapGroupMembersInfo",
    "C_Map.SetUserWaypoint", "C_Map.CanSetUserWaypointOnMap", "C_SuperTrack.SetSuperTrackedUserWaypoint",
    "UnitPosition", "UnitFactionGroup",
    "EJ_GetNumTiers", "EJ_GetInstanceByIndex", "EJ_GetEncounterInfoByIndex", "EJ_GetInstanceForMap",
    "C_EncounterJournal.GetEncountersOnMap", "C_EncounterJournal.GetDungeonEntrancesForMap",
    "C_QuestLog.GetQuestObjectives", "C_QuestLog.GetInfo", "C_QuestLog.IsOnQuest",
    "ToggleWorldMap",
}

function C.Count(event)
    local c = db()
    if not c then return end
    c.events = c.events or {}
    c.events[event] = (c.events[event] or 0) + 1
end

-- Templates einmal pro Sitzung testweise erzeugen (Export/Uebersicht nutzen sie).
local TEMPLATES = {
    { "Button", "UIPanelButtonTemplate" },
    { "Button", "UIPanelCloseButton" },
    { "CheckButton", "UICheckButtonTemplate" },
    { "EditBox", "InputBoxTemplate" },
    { "ScrollFrame", "UIPanelScrollFrameTemplate" },
    { "Frame", "BackdropTemplate" },
}
local templateResult
local function checkTemplates()
    if templateResult then return templateResult end
    templateResult = {}
    for i, t in ipairs(TEMPLATES) do
        local ok, f = pcall(CreateFrame, t[1], "ForeverDungeonGuideCapsTest" .. i, UIParent, t[2])
        if ok and type(f) == "table" and f.Hide then f:Hide() end
        templateResult[t[2]] = ok and "ok" or ("FEHLER: " .. ns.Str(f))
    end
    return templateResult
end
C.CheckTemplates = checkTemplates

local done = {}

-- Momentaufnahme fuer den aktuellen Ort. auto = true: nur einmal pro Sitzung und Ort.
function C.Snapshot(auto)
    local c = db()
    if not c then return end
    local ctx = ns.Context()
    local key = ctx.inInstance and "instanz" or "draussen"
    if auto and done[key] then return end
    done[key] = true

    local s = {
        at = ns.NowText(), zone = plain(ctx.zone), sub = plain(ctx.sub),
        instanceName = plain(ctx.name), instanceID = plain(ctx.instanceID), mapID = plain(ctx.mapID),
    }
    s.apis = {}
    for _, p in ipairs(C.APIS) do s.apis[p] = has(p) end

    local mapID = (type(ctx.mapID) == "number" and not ns.IsSecret(ctx.mapID)) and ctx.mapID or nil
    if mapID then
        local info = ns.Call("C_Map.GetMapInfo", mapID)
        if type(info) == "table" then
            s.mapName, s.mapType, s.parentMapID = plain(info.name), plain(info.mapType), plain(info.parentMapID)
        end
        -- Spielerposition (in Instanzen meist nicht verfuegbar)
        s.position = false
        local pos = ns.Call("C_Map.GetPlayerMapPosition", mapID, "player")
        if type(pos) == "table" and type(pos.GetXY) == "function" then
            local ok, x = pcall(pos.GetXY, pos)
            s.position = ok and type(x) == "number" and not ns.IsSecret(x)
        end
        -- Etagen der Karte
        local grp = ns.Call("C_Map.GetMapGroupID", mapID)
        if type(grp) == "number" then
            local members = ns.Call("C_Map.GetMapGroupMembersInfo", grp)
            if type(members) == "table" then
                s.floors = {}
                for i, m in ipairs(members) do
                    if i > 20 then break end
                    if type(m) == "table" then s.floors[#s.floors + 1] = { mapID = plain(m.mapID), name = plain(m.name) } end
                end
            end
        end
        s.journalInstance = plain(ns.Call("EJ_GetInstanceForMap", mapID))
        local encs = ns.Call("C_EncounterJournal.GetEncountersOnMap", mapID)
        if type(encs) == "table" then s.encountersOnMap = #encs end
        local entrances = ns.Call("C_EncounterJournal.GetDungeonEntrancesForMap", mapID)
        if type(entrances) == "table" then
            s.entrances = {}
            for i, e in ipairs(entrances) do
                if i > 15 then break end
                if type(e) == "table" then s.entrances[#s.entrances + 1] = plain(e.name) or "?" end
            end
        end
        s.waypointAllowed = plain(ns.Call("C_Map.CanSetUserWaypointOnMap", mapID))
    end
    local y = ns.Call("UnitPosition", "player")
    s.unitPosition = type(y) == "number" and not ns.IsSecret(y)
    s.faction = plain(ns.Call("UnitFactionGroup", "player"))
    s.chatLockdown = plain(ns.Call("C_ChatInfo.InChatMessagingLockdown"))
    s.inGroup = plain(ns.Call("IsInGroup")) and true or false
    s.templates = checkTemplates()
    c[key] = s
    local _, build, _, iface = ns.Call("GetBuildInfo")
    c.build, c.interface, c.locale = plain(build), plain(iface), plain(ns.Call("GetLocale"))
end

-- Alle Instanzen aus dem Dungeon-Journal mit ihren Bossen.
function C.Journal()
    local c = db()
    if not c then return end
    if not (has("EJ_GetNumTiers") and has("EJ_GetInstanceByIndex") and has("EJ_GetEncounterInfoByIndex")) then
        c.journal = { vorhanden = false }
        return
    end
    local out = { vorhanden = true, instances = {} }
    local curTier = ns.Call("EJ_GetCurrentTier")
    local nTiers = ns.Call("EJ_GetNumTiers")
    if type(nTiers) ~= "number" then nTiers = 0 end
    out.tiers = nTiers
    for t = 1, math.min(nTiers, 30) do
        ns.Call("EJ_SelectTier", t)
        for _, raid in ipairs({ false, true }) do
            for i = 1, 200 do
                local id, name = ns.Call("EJ_GetInstanceByIndex", i, raid)
                if type(id) ~= "number" then break end
                local inst = { tier = t, raid = raid, id = plain(id), name = plain(name), encounters = {} }
                local info = { ns.Call("EJ_GetInstanceInfo", id) }
                inst.areaMapID, inst.instanceID = plain(info[7]), plain(info[10])
                for j = 1, 40 do
                    local ename, _, journalID, _, _, _, encounterID = ns.Call("EJ_GetEncounterInfoByIndex", j, id)
                    if ename == nil then break end
                    inst.encounters[#inst.encounters + 1] = {
                        name = plain(ename), journalID = plain(journalID), encounterID = plain(encounterID),
                    }
                end
                out.instances[#out.instances + 1] = inst
            end
        end
    end
    -- Forever: Journal ist leer (0 Stufen) -> nichts zuruecksetzen (EJ_SelectTier(0) ist ein Fehler)
    if type(curTier) == "number" and curTier >= 1 and nTiers >= 1 then ns.Call("EJ_SelectTier", curTier) end
    out.at = ns.NowText()
    c.journal = out
end
