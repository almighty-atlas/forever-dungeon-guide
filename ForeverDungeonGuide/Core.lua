-- ForeverDungeonGuide - Kern: Daten, Fortschritt, Bearbeiten, Erkennung, Export.
-- Lua 5.1, keine externen Libraries. Alle Client-APIs defensiv (Existenzpruefung + pcall).

local ADDON_NAME, ns = ...
ns.Routes = ns.Routes or {}
ns.VERSION = "0.1.0"

local DB, CDB -- account-weit / pro Charakter (SavedVariables)

---------------------------------------------------------------------------
-- Hilfsfunktionen
---------------------------------------------------------------------------

local function resolve(path)
    local cur = _G
    for part in string.gmatch(path, "[^%.]+") do
        if type(cur) ~= "table" then return nil end
        cur = cur[part]
    end
    return cur
end

local function packn(...)
    return { n = select("#", ...), ... }
end

-- Ruft eine Client-API sicher auf. Gibt nil zurueck, wenn sie fehlt oder fehlschlaegt.
function ns.Call(path, ...)
    local fn = resolve(path)
    if type(fn) ~= "function" then return nil end
    local res = packn(pcall(fn, ...))
    if not res[1] then return nil end
    return unpack(res, 2, res.n)
end

-- Wert sicher als Text (auch "secret values" neuerer Clients).
function ns.Str(v)
    if type(issecretvalue) == "function" then
        local ok, secret = pcall(issecretvalue, v)
        if ok and secret then return "<secret>" end
    end
    local ok, s = pcall(tostring, v)
    return ok and s or "?"
end

local function deepcopy(t)
    if type(t) ~= "table" then return t end
    local c = {}
    for k, v in pairs(t) do c[k] = deepcopy(v) end
    return c
end

local function now()
    local ok, d = pcall(date, "%Y-%m-%d %H:%M:%S")
    return ok and d or "?"
end

local function contains(list, value)
    if type(list) ~= "table" or value == nil then return false end
    for _, v in ipairs(list) do
        local ok, eq = pcall(function() return v == value end)
        if ok and eq then return true end
    end
    return false
end

---------------------------------------------------------------------------
-- Diagnose (ersetzt die Chat-Befehle der Probe: laeuft still mit)
---------------------------------------------------------------------------

local MAX_DIAG = 400

function ns.Diag(msg)
    if not DB then return end
    local d = DB.diag
    d[#d + 1] = now() .. " " .. msg
    while #d > MAX_DIAG do table.remove(d, 1) end
end

local function minimapZone()
    return ns.Call("GetMinimapZoneText") or ns.Call("GetSubZoneText") or ""
end
ns.MinimapZone = minimapZone

local function contextLine()
    local name, itype, diff, _, _, _, _, instID = ns.Call("GetInstanceInfo")
    local mapID = ns.Call("C_Map.GetBestMapForUnit", "player")
    local _, _, _, iface = ns.Call("GetBuildInfo")
    return "interface=" .. ns.Str(iface)
        .. " instanz=" .. ns.Str(name) .. " typ=" .. ns.Str(itype)
        .. " difficulty=" .. ns.Str(diff) .. " instanceID=" .. ns.Str(instID)
        .. " mapID=" .. ns.Str(mapID)
        .. " zone=" .. ns.Str(ns.Call("GetRealZoneText") or ns.Call("GetZoneText"))
        .. " sub=" .. ns.Str(minimapZone())
end

---------------------------------------------------------------------------
-- Routen und Schritte
---------------------------------------------------------------------------

function ns.GetRoute(id)
    for _, r in ipairs(ns.Routes) do
        if r.id == id then return r end
    end
    return nil
end

function ns.GetSteps(route)
    if not route then return {} end
    local e = DB and DB.edits[route.id]
    if e and e.steps then return e.steps end
    return route.steps
end

function ns.IsEdited(route)
    return route and DB and DB.edits[route.id] ~= nil or false
end

-- Vor der ersten Aenderung: Kopie der Schritte in die SavedVariables legen.
local function editable(route)
    local e = DB.edits[route.id]
    if not e then
        e = { steps = deepcopy(route.steps), baseVersion = route.version or 1 }
        DB.edits[route.id] = e
    end
    e.changed = now()
    return e.steps
end

function ns.ResetEdits(route)
    if route and DB then DB.edits[route.id] = nil end
    ns.SetIndex(route, 1)
end

---------------------------------------------------------------------------
-- Quests
---------------------------------------------------------------------------

function ns.IsOnQuest(questID)
    if type(questID) ~= "number" then return false end
    local on = ns.Call("C_QuestLog.IsOnQuest", questID)
    if on ~= nil then return on and true or false end
    local idx = ns.Call("C_QuestLog.GetLogIndexForQuestID", questID)
    if idx ~= nil then return idx > 0 end
    idx = ns.Call("GetQuestLogIndexByID", questID)
    if idx ~= nil then return idx > 0 end
    -- Fallback: Questlog durchsuchen (Classic-Signatur: 8. Wert = questID)
    local n = ns.Call("GetNumQuestLogEntries")
    if type(n) == "number" then
        for i = 1, n do
            local r = { ns.Call("GetQuestLogTitle", i) }
            if r[8] == questID then return true end
        end
    end
    return false
end

function ns.IsVisible(step)
    if step.type ~= "quest" then return true end
    if DB and DB.settings.showAllQuests then return true end
    return ns.IsOnQuest(step.questID)
end

-- Liste der sichtbaren Schritt-Indizes
function ns.VisibleList(route)
    local list = {}
    for i, s in ipairs(ns.GetSteps(route)) do
        if ns.IsVisible(s) then list[#list + 1] = i end
    end
    return list
end

---------------------------------------------------------------------------
-- Fortschritt (pro Charakter)
---------------------------------------------------------------------------

function ns.GetIndex(route)
    if not route or not CDB then return 1 end
    local steps = ns.GetSteps(route)
    local i = CDB.progress[route.id] or 1
    if i < 1 then i = 1 end
    if i > #steps then i = #steps end
    return i
end

function ns.SetIndex(route, i)
    if route and CDB then CDB.progress[route.id] = i end
end

-- Liefert den naechsten/vorherigen sichtbaren Index (oder den aktuellen).
function ns.Step(route, dir)
    local steps = ns.GetSteps(route)
    local i = ns.GetIndex(route) + dir
    while i >= 1 and i <= #steps do
        if ns.IsVisible(steps[i]) then
            ns.SetIndex(route, i)
            return i
        end
        i = i + dir
    end
    return ns.GetIndex(route)
end

-- Falls der aktuelle Schritt ausgeblendet ist: zum naechsten sichtbaren springen.
function ns.FixIndex(route)
    local steps = ns.GetSteps(route)
    local i = ns.GetIndex(route)
    if steps[i] and ns.IsVisible(steps[i]) then return i end
    for j = i, #steps do
        if ns.IsVisible(steps[j]) then ns.SetIndex(route, j); return j end
    end
    for j = i, 1, -1 do
        if ns.IsVisible(steps[j]) then ns.SetIndex(route, j); return j end
    end
    return i
end

---------------------------------------------------------------------------
-- Bearbeiten
---------------------------------------------------------------------------

function ns.MarkVerified(route, i)
    local steps = editable(route)
    local s = steps[i]
    if not s then return end
    s.verified = true
    local sub = minimapZone()
    if sub ~= "" then s.seenSubzone = sub end
    ns.Diag("geprueft " .. route.id .. " #" .. i .. " sub=" .. ns.Str(sub))
end

-- fields: type, text, hint, questID, verified
function ns.UpdateStep(route, i, fields)
    local steps = editable(route)
    local s = steps[i]
    if not s then return end
    for k, v in pairs(fields) do
        if v == "" then v = nil end
        s[k] = v
    end
    if s.type ~= "quest" then s.questID = nil end
    if s.verified == nil then s.verified = false end
    s.edited = true
    ns.Diag("geaendert " .. route.id .. " #" .. i)
end

function ns.InsertStep(route, after, fields)
    local steps = editable(route)
    local s = { type = "move", text = "", verified = false, edited = true }
    for k, v in pairs(fields) do
        if v ~= "" then s[k] = v end
    end
    if s.type ~= "quest" then s.questID = nil end
    local pos = math.min(after + 1, #steps + 1)
    table.insert(steps, pos, s)
    ns.SetIndex(route, pos)
    ns.Diag("eingefuegt " .. route.id .. " #" .. pos .. " sub=" .. ns.Str(minimapZone()))
    return pos
end

function ns.DeleteStep(route, i)
    local steps = editable(route)
    if #steps <= 1 or not steps[i] then return end
    table.remove(steps, i)
    if ns.GetIndex(route) > #steps then ns.SetIndex(route, #steps) end
    ns.Diag("geloescht " .. route.id .. " #" .. i)
end

---------------------------------------------------------------------------
-- Dungeon-Erkennung
---------------------------------------------------------------------------

-- Gibt (route, mehrdeutig) zurueck oder nil.
function ns.Detect()
    local inInstance = ns.Call("IsInInstance")
    if not inInstance then return nil end
    local name, _, _, _, _, _, _, instID = ns.Call("GetInstanceInfo")
    local zone = ns.Call("GetRealZoneText") or ns.Call("GetZoneText")
    local mapID = ns.Call("C_Map.GetBestMapForUnit", "player")

    local candidates = {}
    for _, r in ipairs(ns.Routes) do
        local m = r.match or {}
        if (m.instanceID and m.instanceID == instID)
            or contains(m.zoneNames, zone) or contains(m.zoneNames, name) then
            candidates[#candidates + 1] = r
        end
    end
    if #candidates == 0 then return nil end

    -- Genauer per Karten-ID, falls bekannt
    local byMap = {}
    for _, r in ipairs(candidates) do
        if contains(r.match.mapIDs, mapID) then byMap[#byMap + 1] = r end
    end
    if #byMap == 1 then return byMap[1], false end
    if #byMap > 1 then candidates = byMap end
    if #candidates == 1 then return candidates[1], false end

    -- Mehrdeutig (z. B. SM-Fluegel): zuletzt gewaehlte Route behalten
    local current = CDB and ns.GetRoute(CDB.selected)
    for _, r in ipairs(candidates) do
        if r == current then return r, true end
    end
    return candidates[1], true
end

function ns.Select(id)
    if CDB then CDB.selected = id end
    local r = ns.GetRoute(id)
    if r then ns.FixIndex(r) end
    return r
end

function ns.Current()
    return CDB and ns.GetRoute(CDB.selected) or ns.Routes[1]
end

---------------------------------------------------------------------------
-- Export (kopierbarer Text fuer das Repo)
---------------------------------------------------------------------------

local FIELD_ORDER = { "type", "questID", "faction", "text", "hint", "subzone", "seenSubzone",
    "boss", "optional", "uncertain", "verified" }

local function serializeStep(s)
    local parts = {}
    for _, k in ipairs(FIELD_ORDER) do
        local v = s[k]
        if v ~= nil then
            local val
            if type(v) == "string" then
                val = string.format("%q", v)
            else
                val = tostring(v)
            end
            parts[#parts + 1] = k .. " = " .. val
        end
    end
    return "        { " .. table.concat(parts, ", ") .. " },"
end

function ns.BuildExport()
    local out = {}
    out[#out + 1] = "-- ForeverDungeonGuide Export " .. now() .. " (Addon " .. ns.VERSION .. ")"
    local any = false
    for _, r in ipairs(ns.Routes) do
        local e = DB.edits[r.id]
        if e then
            any = true
            out[#out + 1] = ""
            out[#out + 1] = "-- Route " .. r.id .. " (Basis-Version " .. ns.Str(e.baseVersion)
                .. ", geaendert " .. ns.Str(e.changed) .. ")"
            out[#out + 1] = "    steps = {"
            for _, s in ipairs(e.steps) do out[#out + 1] = serializeStep(s) end
            out[#out + 1] = "    },"
        end
    end
    if not any then out[#out + 1] = "-- (noch keine Aenderungen)" end
    out[#out + 1] = ""
    out[#out + 1] = "--[[ Diagnose"
    for _, line in ipairs(DB.diag) do out[#out + 1] = line end
    out[#out + 1] = "--]]"
    return table.concat(out, "\n")
end

---------------------------------------------------------------------------
-- Einstellungen
---------------------------------------------------------------------------

function ns.Setting(key, value)
    if not DB then return nil end
    if value ~= nil then DB.settings[key] = value end
    return DB.settings[key]
end

function ns.CharSetting(key, value)
    if not CDB then return nil end
    if value ~= nil then CDB[key] = value end
    return CDB[key]
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------

local function defaults(t, d)
    for k, v in pairs(d) do
        if t[k] == nil then t[k] = deepcopy(v) end
    end
    return t
end

local frame = CreateFrame("Frame")
local lastContext

local function onEnterArea()
    local ctx = contextLine()
    if ctx ~= lastContext then
        lastContext = ctx
        ns.Diag("ort " .. ctx)
    end
    local route, ambiguous = ns.Detect()
    if route then
        ns.Select(route.id)
        ns.ambiguous = ambiguous
        if ns.UI then ns.UI.Show() end
    else
        ns.ambiguous = false
    end
    if ns.UI then ns.UI.Refresh() end
end

local handlers = {}

function handlers.ADDON_LOADED(name)
    if name ~= ADDON_NAME then return end
    ForeverDungeonGuideDB = defaults(ForeverDungeonGuideDB or {}, {
        settings = { showAllQuests = false, checkMode = true },
        edits = {},
        diag = {},
    })
    ForeverDungeonGuideCharDB = defaults(ForeverDungeonGuideCharDB or {}, {
        progress = {},
        selected = nil,
        pos = nil,
    })
    DB, CDB = ForeverDungeonGuideDB, ForeverDungeonGuideCharDB
    -- neue Einstellungen auch in bestehenden SavedVariables ergaenzen
    defaults(DB.settings, {
        showAllQuests = false, checkMode = true,
        theme = "standard", minimapHide = false, minimapAngle = 225,
    })
    ns.activeTheme = DB.settings.theme -- Design gilt fuer die ganze Sitzung
    if not ns.GetRoute(CDB.selected) and ns.Routes[1] then CDB.selected = ns.Routes[1].id end
    ns.Diag("geladen " .. ns.VERSION)
    if ns.UI then ns.UI.Init() end
end

function handlers.PLAYER_ENTERING_WORLD()
    if C_Timer and C_Timer.After then
        C_Timer.After(2, onEnterArea)
    else
        onEnterArea()
    end
end

handlers.ZONE_CHANGED_NEW_AREA = handlers.PLAYER_ENTERING_WORLD

local lastSub
local function onSubzone()
    local sub = minimapZone()
    if sub ~= lastSub then
        lastSub = sub
        local r = ns.Current()
        if ns.Call("IsInInstance") and r then
            ns.Diag("subzone " .. ns.Str(sub) .. " (bei " .. r.id .. " #" .. ns.GetIndex(r) .. ")")
        end
    end
    if ns.UI then ns.UI.Refresh() end
end
handlers.ZONE_CHANGED = onSubzone
handlers.ZONE_CHANGED_INDOORS = onSubzone

function handlers.ENCOUNTER_END(encounterID, encounterName, _, _, success)
    ns.Diag("encounter_end id=" .. ns.Str(encounterID) .. " name=" .. ns.Str(encounterName)
        .. " erfolg=" .. ns.Str(success))
end

local function onQuestChange()
    if ns.UI then ns.UI.Refresh() end
end
handlers.QUEST_ACCEPTED = onQuestChange
handlers.QUEST_REMOVED = onQuestChange
handlers.QUEST_TURNED_IN = onQuestChange

frame:SetScript("OnEvent", function(_, event, ...)
    local fn = handlers[event]
    if fn then
        local ok, err = pcall(fn, ...)
        if not ok then
            ns.Diag("FEHLER in " .. event .. ": " .. ns.Str(err))
            if DEFAULT_CHAT_FRAME then
                DEFAULT_CHAT_FRAME:AddMessage("|cffff5555ForeverDungeonGuide Fehler:|r " .. ns.Str(err))
            end
        end
    end
end)

for event in pairs(handlers) do
    local ok = pcall(frame.RegisterEvent, frame, event)
    if not ok then ns.Diag("Event nicht verfuegbar: " .. event) end
end

---------------------------------------------------------------------------
-- Aufruf: /fdg und Addon-Knopf an der Minimap (falls der Client ihn hat)
---------------------------------------------------------------------------

SLASH_FOREVERDUNGEONGUIDE1 = "/fdg"
SlashCmdList["FOREVERDUNGEONGUIDE"] = function()
    if ns.UI then ns.UI.Toggle() end
end

function ForeverDungeonGuide_OnCompartmentClick()
    if ns.UI then ns.UI.Toggle() end
end
