-- FDG_Probe: prueft, welche APIs der WoW-Forever-Client liefert.
-- Alles defensiv: jede API wird auf Existenz geprueft und per pcall aufgerufen.
-- Ausgabe in den Chat UND in FDG_ProbeDB.log (SavedVariables), damit die
-- Ergebnisse nach /reload oder Logout aus der WTF-Datei kopiert werden koennen.

local ADDON_NAME = ...
local PREFIX = "|cff33ccff[FDG-Probe]|r "
local MAX_LOG = 2000
local MAX_UNIQUE = 300

local db                      -- = FDG_ProbeDB nach ADDON_LOADED
local eventCounts = {}        -- Event-Name -> Anzahl
local eventReg = {}           -- Event-Name -> "ok" / Fehlertext
local seenDeathGUID = {}
local seenPlateNPC = {}
local numSeenPlate, numSeenDeath = 0, 0
local pendingLog = {}         -- Zeilen vor ADDON_LOADED

---------------------------------------------------------------------------
-- Hilfsfunktionen
---------------------------------------------------------------------------

-- Wert sicher in Text wandeln (auch "secret values" aus Mainline 12.x).
local function S(v)
    if type(issecretvalue) == "function" then
        local ok, isSecret = pcall(issecretvalue, v)
        if ok and isSecret then return "<SECRET>" end
    end
    local ok, s = pcall(tostring, v)
    if not ok then return "<tostring-Fehler>" end
    if type(v) == "string" then return '"' .. s .. '"' end
    return s
end

local function pack(...)
    return { n = select("#", ...), ... }
end

local function joinValues(t)
    if t.n == 0 then return "(keine Rueckgabe)" end
    local parts = {}
    for i = 1, t.n do parts[#parts + 1] = S(t[i]) end
    return table.concat(parts, ", ")
end

-- "C_Map.GetBestMapForUnit" -> Funktion oder nil
local function resolve(path)
    local cur = _G
    for part in string.gmatch(path, "[^%.]+") do
        if type(cur) ~= "table" then return nil end
        cur = cur[part]
    end
    return cur
end

local function timestamp()
    local ok, d = pcall(date, "%H:%M:%S")
    return ok and d or "?"
end

local function log(msg)
    local line = timestamp() .. " " .. msg
    if db then
        db.log = db.log or {}
        local l = db.log
        l[#l + 1] = line
        while #l > MAX_LOG do table.remove(l, 1) end
    else
        pendingLog[#pendingLog + 1] = line
    end
    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage(PREFIX .. msg)
    end
end

-- Ruft eine API auf und protokolliert Ergebnis / Fehlen / Fehler.
-- Gibt (ok, packedResults) zurueck.
local function probe(path, ...)
    local fn = resolve(path)
    local argText = {}
    for i = 1, select("#", ...) do argText[#argText + 1] = S((select(i, ...))) end
    local label = path .. "(" .. table.concat(argText, ", ") .. ")"
    if type(fn) ~= "function" then
        log(label .. " -> FEHLT")
        return false, nil
    end
    local res = pack(pcall(fn, ...))
    if not res[1] then
        log(label .. " -> FEHLER: " .. S(res[2]))
        return false, nil
    end
    local out = { n = res.n - 1 }
    for i = 2, res.n do out[i - 1] = res[i] end
    log(label .. " -> " .. joinValues(out))
    return true, out
end

-- NPC-ID aus GUID: "Creature-0-SERVER-INSTANZ-ZONE-NPCID-SPAWN"
local function npcIDFromGUID(guid)
    if guid == nil then return nil end
    local ok, unitType, _, _, _, _, npcID = pcall(strsplit, "-", guid)
    if not ok then return nil, "GUID nicht lesbar (secret?)" end
    if unitType == "Creature" or unitType == "Vehicle" then
        return tonumber(npcID), unitType
    end
    return nil, unitType
end

---------------------------------------------------------------------------
-- Snapshot
---------------------------------------------------------------------------

local function snapshot(note)
    log("===== SNAPSHOT" .. (note and (" [" .. note .. "]") or "") .. " =====")

    local ok, build = probe("GetBuildInfo")
    if ok and build then
        log(">> Interface-Nummer fuer TOC: " .. S(build[4]))
    end
    log("WOW_PROJECT_ID = " .. S(rawget(_G, "WOW_PROJECT_ID")))

    probe("IsInInstance")
    probe("GetZoneText")
    probe("GetRealZoneText")
    probe("GetSubZoneText")
    probe("GetMinimapZoneText")

    local okI, inst = probe("GetInstanceInfo")
    if okI and inst then
        log(">> Instanz: name=" .. S(inst[1]) .. " typ=" .. S(inst[2])
            .. " difficultyID=" .. S(inst[3]) .. " instanceID=" .. S(inst[8]))
    end

    local okM, map = probe("C_Map.GetBestMapForUnit", "player")
    local mapID = okM and map and map[1] or nil
    if type(mapID) == "number" then
        local okInfo, info = pcall(C_Map.GetMapInfo, mapID)
        if okInfo and type(info) == "table" then
            log(">> MapInfo: name=" .. S(info.name) .. " mapType=" .. S(info.mapType)
                .. " parentMapID=" .. S(info.parentMapID))
        else
            log(">> C_Map.GetMapInfo(" .. S(mapID) .. ") -> nicht verfuegbar")
        end
        local okP, pos = probe("C_Map.GetPlayerMapPosition", mapID, "player")
        if okP and pos and type(pos[1]) == "table" and pos[1].GetXY then
            local okXY, x, y = pcall(pos[1].GetXY, pos[1])
            if okXY then
                log(">> Kartenposition x,y = " .. S(x) .. ", " .. S(y))
            else
                log(">> pos:GetXY() -> FEHLER")
            end
        end
        local okG, grp = probe("C_Map.GetMapGroupID", mapID)
        if okG and grp and type(grp[1]) == "number" then
            local okMem, members = pcall(C_Map.GetMapGroupMembersInfo, grp[1])
            if okMem and type(members) == "table" then
                for _, m in ipairs(members) do
                    log("   Etage: mapID=" .. S(m.mapID) .. " name=" .. S(m.name)
                        .. " relativeHeightIndex=" .. S(m.relativeHeightIndex))
                end
            end
        end
    else
        log(">> Keine mapID -> GetPlayerMapPosition uebersprungen")
    end

    probe("UnitPosition", "player")
    probe("GetPlayerFacing")

    -- Ziel (falls vorhanden): GUID + NPC-ID
    if UnitExists and UnitExists("target") then
        local okT, g = probe("UnitGUID", "target")
        probe("UnitName", "target")
        if okT and g then
            local id, kind = npcIDFromGUID(g[1])
            log(">> Ziel NPC-ID: " .. S(id) .. " (" .. S(kind) .. ")")
        end
    else
        log("(kein Ziel ausgewaehlt - fuer NPC-ID-Test einen NPC anvisieren)")
    end

    log("API vorhanden? C_QuestLog=" .. S(type(rawget(_G, "C_QuestLog")))
        .. " CombatLogGetCurrentEventInfo=" .. S(type(rawget(_G, "CombatLogGetCurrentEventInfo")))
        .. " C_NamePlate=" .. S(type(rawget(_G, "C_NamePlate")))
        .. " issecretvalue=" .. S(type(rawget(_G, "issecretvalue"))))
    log("===== ENDE SNAPSHOT =====")
end

---------------------------------------------------------------------------
-- Quest-Abfragen
---------------------------------------------------------------------------

local function questCheck(questID)
    log("===== QUEST " .. S(questID) .. " =====")
    probe("C_QuestLog.IsOnQuest", questID)
    probe("C_QuestLog.GetLogIndexForQuestID", questID)
    probe("GetQuestLogIndexByID", questID)
    probe("C_QuestLog.IsQuestFlaggedCompleted", questID)
    probe("IsQuestFlaggedCompleted", questID)
    probe("C_QuestLog.GetTitleForQuestID", questID)
    probe("C_QuestLog.GetQuestInfo", questID)

    -- Fallback: Questlog manuell durchsuchen
    local found = false
    local okN, n = false, nil
    if C_QuestLog and type(C_QuestLog.GetNumQuestLogEntries) == "function" then
        okN, n = pcall(C_QuestLog.GetNumQuestLogEntries)
    elseif type(GetNumQuestLogEntries) == "function" then
        okN, n = pcall(GetNumQuestLogEntries)
    end
    if okN and type(n) == "number" then
        for i = 1, n do
            local id
            if C_QuestLog and type(C_QuestLog.GetInfo) == "function" then
                local okInfo, info = pcall(C_QuestLog.GetInfo, i)
                if okInfo and type(info) == "table" then id = info.questID end
            elseif type(GetQuestLogTitle) == "function" then
                local okT, r = pcall(function() return pack(GetQuestLogTitle(i)) end)
                if okT then id = r[8] end
            end
            if id == questID then found = true end
        end
        log(">> Fallback-Scan ueber " .. S(n) .. " Eintraege: gefunden=" .. S(found))
    else
        log(">> Fallback-Scan: keine Funktion fuer Questlog-Anzahl")
    end
end

local function listQuests()
    log("===== QUESTLOG =====")
    local n
    local useC = C_QuestLog and type(C_QuestLog.GetNumQuestLogEntries) == "function"
        and type(C_QuestLog.GetInfo) == "function"
    if useC then
        local ok, v = pcall(C_QuestLog.GetNumQuestLogEntries)
        n = ok and v or nil
    elseif type(GetNumQuestLogEntries) == "function" then
        local ok, v = pcall(GetNumQuestLogEntries)
        n = ok and v or nil
    end
    if type(n) ~= "number" then
        log("Keine Questlog-API gefunden")
        return
    end
    log("Methode: " .. (useC and "C_QuestLog.GetInfo" or "GetQuestLogTitle") .. ", Eintraege: " .. n)
    for i = 1, n do
        if useC then
            local ok, info = pcall(C_QuestLog.GetInfo, i)
            if ok and type(info) == "table" and not info.isHeader then
                log("  [" .. S(info.questID) .. "] " .. S(info.title) .. " (Stufe " .. S(info.level) .. ")")
            end
        elseif type(GetQuestLogTitle) == "function" then
            local ok, r = pcall(function() return pack(GetQuestLogTitle(i)) end)
            if ok and not r[4] then -- r[4] = isHeader
                log("  [" .. S(r[8]) .. "] " .. S(r[1]) .. " (Stufe " .. S(r[2]) .. ")")
            end
        end
    end
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------

local EVENTS = {
    "ADDON_LOADED",
    "PLAYER_ENTERING_WORLD",
    "ZONE_CHANGED",
    "ZONE_CHANGED_INDOORS",
    "ZONE_CHANGED_NEW_AREA",
    "ENCOUNTER_START",
    "ENCOUNTER_END",
    "BOSS_KILL",
    "COMBAT_LOG_EVENT_UNFILTERED",
    "NAME_PLATE_UNIT_ADDED",
    "QUEST_ACCEPTED",
    "QUEST_REMOVED",
    "QUEST_TURNED_IN",
}

local frame = CreateFrame("Frame")

local function onCombatLog()
    if type(CombatLogGetCurrentEventInfo) ~= "function" then return end
    local ok, r = pcall(function() return pack(CombatLogGetCurrentEventInfo()) end)
    if not ok then
        if (eventCounts["CLEU_ERR"] or 0) < 3 then
            log("CLEU: CombatLogGetCurrentEventInfo -> FEHLER: " .. S(r))
        end
        eventCounts["CLEU_ERR"] = (eventCounts["CLEU_ERR"] or 0) + 1
        return
    end
    local sub = r[2]
    local okCmp, isDeath = pcall(function() return sub == "UNIT_DIED" or sub == "PARTY_KILL" end)
    if not okCmp then
        eventCounts["CLEU_SECRET"] = (eventCounts["CLEU_SECRET"] or 0) + 1
        return
    end
    if isDeath then
        eventCounts["CLEU_" .. sub] = (eventCounts["CLEU_" .. sub] or 0) + 1
        local destGUID, destName = r[8], r[9]
        local okKey = pcall(function() return seenDeathGUID[destGUID] end)
        if okKey and destGUID and not seenDeathGUID[destGUID] and numSeenDeath < MAX_UNIQUE then
            seenDeathGUID[destGUID] = true
            numSeenDeath = numSeenDeath + 1
            local id = npcIDFromGUID(destGUID)
            log("CLEU " .. sub .. ": " .. S(destName) .. " NPC-ID=" .. S(id))
        end
    end
end

local function onNamePlate(unit)
    local okG, guid = pcall(UnitGUID, unit)
    local okN, name = pcall(UnitName, unit)
    local id = okG and npcIDFromGUID(guid) or nil
    local key = id or (okN and name) or "?"
    local okKey = pcall(function() return seenPlateNPC[key] end)
    if okKey and not seenPlateNPC[key] and numSeenPlate < MAX_UNIQUE then
        seenPlateNPC[key] = true
        numSeenPlate = numSeenPlate + 1
        log("Nameplate: " .. S(okN and name or nil) .. " NPC-ID=" .. S(id)
            .. (okG and "" or " (UnitGUID FEHLER)"))
    end
end

local handlerErrors = 0
local function dispatch(event, ...)
    eventCounts[event] = (eventCounts[event] or 0) + 1

    if event == "ADDON_LOADED" then
        local name = ...
        if name == ADDON_NAME then
            FDG_ProbeDB = FDG_ProbeDB or {}
            db = FDG_ProbeDB
            db.log = db.log or {}
            for _, line in ipairs(pendingLog) do db.log[#db.log + 1] = line end
            pendingLog = {}
            log("geladen. /fdgprobe help fuer Befehle.")
            for _, ev in ipairs(EVENTS) do
                if ev ~= "ADDON_LOADED" then
                    log("RegisterEvent " .. ev .. ": " .. eventReg[ev])
                end
            end
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        local okI, inInst = pcall(IsInInstance)
        if okI and inInst and C_Timer and C_Timer.After then
            C_Timer.After(3, function() snapshot("automatisch: Instanz betreten") end)
        end
    elseif event == "ZONE_CHANGED" or event == "ZONE_CHANGED_INDOORS" or event == "ZONE_CHANGED_NEW_AREA" then
        local okZ, z = pcall(GetZoneText)
        local okS, s = pcall(GetSubZoneText)
        local okM, m = pcall(GetMinimapZoneText)
        log(event .. ": Zone=" .. S(okZ and z or nil) .. " Sub=" .. S(okS and s or nil)
            .. " Minimap=" .. S(okM and m or nil))
    elseif event == "ENCOUNTER_START" or event == "ENCOUNTER_END" or event == "BOSS_KILL" then
        log(event .. ": " .. joinValues(pack(...)))
    elseif event == "COMBAT_LOG_EVENT_UNFILTERED" then
        onCombatLog()
    elseif event == "NAME_PLATE_UNIT_ADDED" then
        onNamePlate(...)
    elseif event == "QUEST_ACCEPTED" or event == "QUEST_REMOVED" or event == "QUEST_TURNED_IN" then
        log(event .. ": " .. joinValues(pack(...)))
    end
end

frame:SetScript("OnEvent", function(_, event, ...)
    local ok, err = pcall(dispatch, event, ...)
    if not ok then
        handlerErrors = handlerErrors + 1
        if handlerErrors <= 5 then
            log("Fehler im Event-Handler (" .. S(event) .. "): " .. S(err))
        end
    end
end)

for _, ev in ipairs(EVENTS) do
    local ok, err = pcall(frame.RegisterEvent, frame, ev)
    eventReg[ev] = ok and "ok" or ("FEHLER: " .. S(err))
end

local function eventReport()
    log("===== EVENTS =====")
    for _, ev in ipairs(EVENTS) do
        log(ev .. ": registriert=" .. eventReg[ev] .. ", gefeuert=" .. (eventCounts[ev] or 0))
    end
    for k, v in pairs(eventCounts) do
        if string.sub(k, 1, 5) == "CLEU_" then log(k .. ": " .. v) end
    end
    log("Eindeutige Nameplate-NPCs: " .. numSeenPlate .. ", eindeutige Tode: " .. numSeenDeath)
end

---------------------------------------------------------------------------
-- Kopier-Fenster
---------------------------------------------------------------------------

local copyFrame
local function showCopy()
    if not db or not db.log then return end
    if not copyFrame then
        local tmpl = BackdropTemplateMixin and "BackdropTemplate" or nil
        local f = CreateFrame("Frame", "FDG_ProbeCopyFrame", UIParent, tmpl)
        f:SetSize(620, 420)
        f:SetPoint("CENTER")
        f:SetFrameStrata("DIALOG")
        f:SetMovable(true)
        f:EnableMouse(true)
        f:RegisterForDrag("LeftButton")
        f:SetScript("OnDragStart", f.StartMoving)
        f:SetScript("OnDragStop", f.StopMovingOrSizing)
        if f.SetBackdrop then
            f:SetBackdrop({
                bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
                edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
                tile = true, tileSize = 32, edgeSize = 32,
                insets = { left = 8, right = 8, top = 8, bottom = 8 },
            })
        end
        local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        title:SetPoint("TOP", 0, -14)
        title:SetText("FDG-Probe Log - Strg+A, Strg+C zum Kopieren")

        local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
        close:SetPoint("TOPRIGHT", -4, -4)

        local scroll = CreateFrame("ScrollFrame", "FDG_ProbeCopyScroll", f, "UIPanelScrollFrameTemplate")
        scroll:SetPoint("TOPLEFT", 16, -36)
        scroll:SetPoint("BOTTOMRIGHT", -34, 16)

        local edit = CreateFrame("EditBox", nil, scroll)
        edit:SetMultiLine(true)
        edit:SetAutoFocus(false)
        edit:SetFontObject(ChatFontNormal)
        edit:SetWidth(560)
        edit:SetScript("OnEscapePressed", function() f:Hide() end)
        scroll:SetScrollChild(edit)
        f.edit = edit
        copyFrame = f
    end
    copyFrame.edit:SetText(table.concat(db.log, "\n"))
    copyFrame:Show()
    copyFrame.edit:SetFocus()
    copyFrame.edit:HighlightText()
end

---------------------------------------------------------------------------
-- Slash-Befehl
---------------------------------------------------------------------------

local function help()
    log("Befehle:")
    log("  /fdgprobe            - Snapshot (Zone, Instanz, Karte, Position, Blickrichtung, Ziel)")
    log("  /fdgprobe mark <Text> - Snapshot mit eigener Notiz (z.B. 'Treppe oben')")
    log("  /fdgprobe quest <ID> - Quest-APIs fuer eine Quest-ID testen")
    log("  /fdgprobe quests     - alle Quests im Log mit ID auflisten")
    log("  /fdgprobe events     - Event-Statistik (ENCOUNTER_END, Combat-Log, Nameplates ...)")
    log("  /fdgprobe copy       - Log in einem Kopierfenster anzeigen")
    log("  /fdgprobe clear      - Log leeren")
end

SLASH_FDGPROBE1 = "/fdgprobe"
SlashCmdList["FDGPROBE"] = function(msg)
    msg = msg or ""
    local cmd, rest = string.match(msg, "^%s*(%S*)%s*(.-)%s*$")
    cmd = string.lower(cmd or "")
    local ok, err = pcall(function()
        if cmd == "" then
            snapshot()
        elseif cmd == "mark" then
            snapshot(rest ~= "" and rest or "Markierung")
        elseif cmd == "quest" then
            local id = tonumber(rest)
            if id then questCheck(id) else log("Bitte Quest-ID angeben: /fdgprobe quest 1048") end
        elseif cmd == "quests" then
            listQuests()
        elseif cmd == "events" then
            eventReport()
        elseif cmd == "copy" then
            showCopy()
        elseif cmd == "clear" then
            if db then db.log = {} end
            log("Log geleert.")
        else
            help()
        end
    end)
    if not ok then log("Interner Fehler im Befehl: " .. S(err)) end
end
