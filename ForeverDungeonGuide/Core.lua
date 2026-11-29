-- ForeverDungeonGuide - Kern: Daten, Fortschritt, Bearbeiten, Erkennung, Export.
-- Lua 5.1, keine externen Libraries. Alle Client-APIs defensiv (Existenzpruefung + pcall).

local ADDON_NAME, ns = ...
ns.Routes = ns.Routes or {}
ns.VERSION = "0.2.2"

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
-- Der erste Fehler pro API landet im Diagnose-Log (sonst verschwindet er spurlos).
local apiFailed = {}
function ns.Call(path, ...)
    local fn = resolve(path)
    if type(fn) ~= "function" then return nil end
    local res = packn(pcall(fn, ...))
    if not res[1] then
        if not apiFailed[path] then
            apiFailed[path] = true
            if ns.Diag then ns.Diag("API-Fehler " .. path .. ": " .. ns.Str(res[2])) end
        end
        return nil
    end
    return unpack(res, 2, res.n)
end

-- "secret value" neuerer Clients? Solche Werte darf Addon-Code weder vergleichen
-- noch als Tabellenschluessel nutzen (Lua-Fehler).
function ns.IsSecret(v)
    if type(issecretvalue) ~= "function" then return false end
    local ok, secret = pcall(issecretvalue, v)
    return ok and secret == true
end

-- Vergleich, der bei geheimen Werten nicht abbricht (dann: ungleich).
function ns.Eq(a, b)
    local ok, eq = pcall(function() return a == b end)
    return ok and eq == true
end

-- Wert sicher als Text (auch "secret values" neuerer Clients).
function ns.Str(v)
    if ns.IsSecret(v) then return "<secret>" end
    local ok, s = pcall(tostring, v)
    return ok and s or "?"
end

-- Kuerzt auf maxBytes, ohne ein UTF-8-Zeichen (Umlaut) zu zerschneiden.
function ns.Utf8Trunc(s, maxBytes)
    s = s or ""
    if #s <= maxBytes then return s end
    local cut = maxBytes - 3
    while cut > 0 do
        local b = string.byte(s, cut + 1)
        if not b or b < 0x80 or b >= 0xC0 then break end
        cut = cut - 1
    end
    return string.sub(s, 1, cut) .. "..."
end

---------------------------------------------------------------------------
-- Fehlerbehandlung: Fehler landen im Diagnose-Log UND einmal im Chat
---------------------------------------------------------------------------

local shownErrors, shownCount = {}, 0
local MAX_SHOWN = 8

function ns.Error(where, err)
    local msg = ns.Str(err)
    if ns.Diag then ns.Diag("FEHLER " .. where .. ": " .. msg) end
    local key = where .. "|" .. msg
    if shownErrors[key] or shownCount >= MAX_SHOWN then return end
    shownErrors[key] = true
    shownCount = shownCount + 1
    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage("|cffff5555ForeverDungeonGuide Fehler (" .. where .. "):|r " .. msg)
        if shownCount == MAX_SHOWN then
            DEFAULT_CHAT_FRAME:AddMessage("|cffff5555ForeverDungeonGuide:|r weitere Fehler stehen nur noch im Export.")
        end
    end
end

-- Fuehrt fn geschuetzt aus; Fehler werden gemeldet, der Aufrufer laeuft weiter.
function ns.Safe(where, fn, ...)
    if type(fn) ~= "function" then return nil end
    local res = packn(pcall(fn, ...))
    if not res[1] then
        ns.Error(where, res[2])
        return nil
    end
    return unpack(res, 2, res.n)
end

function ns.Now() return ns.Call("time") or 0 end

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

ns.deepcopy = deepcopy
ns.NowText = function() return now() end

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

-- Aktueller Ort (fuer Erkennung, Anlernen und Datensammlung)
function ns.Context()
    local name, _, _, _, _, _, _, instID = ns.Call("GetInstanceInfo")
    return {
        inInstance = ns.Call("IsInInstance") and true or false,
        name = name,
        instanceID = instID,
        zone = ns.Call("GetRealZoneText") or ns.Call("GetZoneText"),
        mapID = ns.Call("C_Map.GetBestMapForUnit", "player"),
        sub = minimapZone(),
    }
end

-- Kennung der aktuellen Instanz (fuer "Fenster hier geschlossen")
function ns.InstanceKey(ctx)
    ctx = ctx or ns.Context()
    if not ctx.inInstance then return nil end
    return ns.Str(ctx.instanceID) .. ":" .. ns.Str(ctx.name)
end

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

-- Alle Quests im Log als { {id=, title=}, ... }
function ns.GetQuestLog()
    local out = {}
    local n = ns.Call("C_QuestLog.GetNumQuestLogEntries")
    if type(n) == "number" and C_QuestLog and type(C_QuestLog.GetInfo) == "function" then
        for i = 1, n do
            local info = ns.Call("C_QuestLog.GetInfo", i)
            if type(info) == "table" and not info.isHeader and info.questID then
                out[#out + 1] = { id = info.questID, title = info.title or "?" }
            end
        end
        return out
    end
    n = ns.Call("GetNumQuestLogEntries")
    if type(n) == "number" then
        for i = 1, n do
            local r = { ns.Call("GetQuestLogTitle", i) }
            if r[1] and not r[4] and r[8] then out[#out + 1] = { id = r[8], title = r[1] } end
        end
    end
    return out
end

-- "Horde" / "Alliance" oder nil, wenn unbekannt
function ns.PlayerFaction()
    local f = ns.Call("UnitFactionGroup", "player")
    if f == "Horde" or f == "Alliance" then return f end
    return nil
end

-- Warum ein Schritt ausgeblendet ist (nil = sichtbar)
function ns.HiddenReason(step)
    local S = DB and DB.settings or {}
    if step.faction and not S.showOtherFaction then
        local f = ns.PlayerFaction()
        if f and step.faction ~= f then return "andere Fraktion" end
    end
    if step.optional and S.hideOptional then return "optional ausgeblendet" end
    if step.type == "quest" and not S.showAllQuests and not ns.IsOnQuest(step.questID) then
        return "Quest nicht im Log"
    end
    return nil
end

function ns.IsVisible(step)
    return ns.HiddenReason(step) == nil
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

-- Zentraler Schrittwechsel: sammelt Daten zum verlassenen Schritt.
function ns.GoTo(route, i, reason)
    local old = ns.GetIndex(route)
    if i == old then return i end
    -- Datensammlung darf das Weiterschalten nie blockieren
    if ns.Data then ns.Safe("Datensammlung", ns.Data.OnStepLeave, route, old, i, reason) end
    ns.SetIndex(route, i)
    ns.bossHint = nil
    if CDB then CDB.lastVisit[route.id] = ns.Now() end
    return i
end

-- Liefert den naechsten/vorherigen sichtbaren Index (oder den aktuellen).
function ns.Step(route, dir)
    local steps = ns.GetSteps(route)
    local i = ns.GetIndex(route) + dir
    while i >= 1 and i <= #steps do
        if ns.IsVisible(steps[i]) then
            return ns.GoTo(route, i, dir > 0 and "weiter" or "zurueck")
        end
        i = i + dir
    end
    return ns.GetIndex(route)
end

-- Erster sichtbarer Schritt
function ns.Restart(route)
    local steps = ns.GetSteps(route)
    for i = 1, #steps do
        if ns.IsVisible(steps[i]) then ns.SetIndex(route, i); break end
    end
    ns.bossHint = nil
    if ns.Data then ns.Safe("Run", ns.Data.RunStart, route, "neu") end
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
    if ns.Data then ns.Safe("Anlernen", ns.Data.Learn, route, 1) end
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
    local s = { type = "move", text = "", verified = false, edited = true, _key = "n" .. ns.Now() }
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

local function routeHasSubzone(route, sub)
    if not sub or sub == "" then return false end
    for _, st in ipairs(ns.GetSteps(route)) do
        if st.subzone == sub or st.seenSubzone == sub then return true end
    end
    return false
end

-- Gibt (route, mehrdeutig) zurueck oder nil.
-- Kandidaten: statische match-Daten ODER angelernte Daten. Danach Punkte:
-- Karten-ID +10, bekannter Bereich (Subzone) +4, zuletzt gewaehlt +1.
function ns.Detect(ctx)
    ctx = ctx or ns.Context()
    if not ctx.inInstance then return nil end
    local learned = DB and DB.data.learned or {}

    local best, bestScore, tie = nil, -1, false
    local count = 0
    for _, r in ipairs(ns.Routes) do
        local m = r.match or {}
        local L = learned[r.id] or {}
        local isCandidate = (m.instanceID and m.instanceID == ctx.instanceID)
            or contains(m.zoneNames, ctx.zone) or contains(m.zoneNames, ctx.name)
            or (L.instanceIDs and ctx.instanceID and L.instanceIDs[ctx.instanceID])
            or (L.zones and ctx.zone and L.zones[ctx.zone])
        if isCandidate then
            count = count + 1
            local score = 0
            if ctx.mapID and (contains(m.mapIDs, ctx.mapID) or (L.mapIDs and L.mapIDs[ctx.mapID])) then
                score = score + 10
            end
            if ctx.sub ~= "" and ((L.subzones and L.subzones[ctx.sub]) or routeHasSubzone(r, ctx.sub)) then
                score = score + 4
            end
            if CDB and CDB.selected == r.id then score = score + 1 end
            if score > bestScore then
                best, bestScore, tie = r, score, false
            elseif score == bestScore then
                tie = true
            end
        end
    end
    if not best then return nil end
    local ambiguous = count > 1 and (tie or bestScore < 4)
    return best, ambiguous
end

-- manual = true: vom Spieler gewaehlt -> im Dungeon anlernen
function ns.Select(id, manual)
    if CDB then CDB.selected = id end
    local r = ns.GetRoute(id)
    if r then ns.FixIndex(r) end
    if r and manual and ns.Call("IsInInstance") then
        ns.manualPick = true
        ns.ambiguous = false
        if ns.Data then
            ns.Safe("Anlernen", ns.Data.Learn, r, 3)
            ns.Safe("Run", ns.Data.RunStart, r, "gewaehlt")
        end
    end
    return r
end

function ns.Current()
    return CDB and ns.GetRoute(CDB.selected) or ns.Routes[1]
end

---------------------------------------------------------------------------
-- Export (kopierbarer Text: Lua-Datensatz, wird mit tools/scripts/merge_exports.lua ausgewertet)
---------------------------------------------------------------------------

local FIELD_ORDER = { "type", "questID", "faction", "text", "hint", "subzone", "seenSubzone",
    "boss", "optional", "uncertain", "verified", "edited", "_key" }

local function serializeStep(s, indent)
    local parts = {}
    for _, k in ipairs(FIELD_ORDER) do
        local v = s[k]
        if v ~= nil then
            parts[#parts + 1] = k .. " = " .. ns.Data.Literal(v)
        end
    end
    return indent .. "{ " .. table.concat(parts, ", ") .. " },"
end

function ns.BuildExport()
    local D = ns.Data
    -- Faehigkeiten und Dungeon-Journal direkt vor dem Export frisch erfassen
    if ns.Caps then
        ns.Safe("Faehigkeiten", ns.Caps.Snapshot)
        ns.Safe("Journal", ns.Caps.Journal)
    end
    local _, build, _, iface = ns.Call("GetBuildInfo")
    local out = {}
    out[#out + 1] = "-- ForeverDungeonGuide Export " .. now() .. " (Addon " .. ns.VERSION .. ")"
    out[#out + 1] = "-- Bitte unverändert weitergeben. Enthält keine Namen von Charakteren oder Accounts."
    out[#out + 1] = "return {"
    out[#out + 1] = "  format = 2, addon = " .. D.Literal(ns.VERSION) .. ", build = " .. D.Literal(ns.Str(build))
        .. ", interface = " .. D.Literal(tonumber(iface) or ns.Str(iface))
        .. ", locale = " .. D.Literal(ns.Str(ns.Call("GetLocale"))) .. ", created = " .. D.Literal(now()) .. ","
    out[#out + 1] = "  edits = {"
    for _, r in ipairs(ns.Routes) do
        local e = DB.edits[r.id]
        if e then
            out[#out + 1] = "    " .. r.id .. " = { baseVersion = " .. D.Literal(e.baseVersion or 1)
                .. ", changed = " .. D.Literal(e.changed or "?") .. ", steps = {"
            for _, st in ipairs(e.steps) do out[#out + 1] = serializeStep(st, "      ") end
            out[#out + 1] = "    } },"
        end
    end
    out[#out + 1] = "  },"
    out[#out + 1] = "  learned = " .. D.Literal(DB.data.learned, "  ") .. ","
    out[#out + 1] = "  obs = " .. D.Literal(DB.data.obs, "  ") .. ","
    out[#out + 1] = "  runs = " .. D.Literal(DB.data.runs, "  ") .. ","
    out[#out + 1] = "  caps = " .. D.Literal(DB.caps or {}, "  ") .. ","
    out[#out + 1] = "}"
    out[#out + 1] = ""
    out[#out + 1] = "--[[ Diagnose"
    for _, line in ipairs(DB.diag) do out[#out + 1] = (string.gsub(line, "%]%]", "] ]")) end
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

local RESUME_GAP = 20 * 60 -- laenger weg als 20 Minuten: fragen, ob von vorn

local function onEnterArea()
    local line = contextLine()
    if line ~= lastContext then
        lastContext = line
        ns.Diag("ort " .. line)
    end
    local ctx = ns.Context()
    if not ctx.inInstance then
        CDB.closedIn = nil
        ns.manualPick = false
        ns.ambiguous = false
        if ns.Data then ns.Safe("Run", ns.Data.RunEnd) end
        if ns.Caps then ns.Safe("Faehigkeiten", ns.Caps.Snapshot, true) end
        if ns.UI then ns.UI.Refresh() end
        return
    end
    local route, ambiguous = ns.Detect(ctx)
    if route then
        ns.Select(route.id)
        ns.ambiguous = ambiguous
        local last = CDB.lastVisit[route.id] or 0
        local fresh = (ns.Now() - last) > RESUME_GAP
        CDB.lastVisit[route.id] = ns.Now()
        if fresh then
            if ns.Data then ns.Safe("Run", ns.Data.RunStart, route, "betreten") end
            if ns.GetIndex(route) > 1 and ns.UI then ns.UI.AskResume(route) end
        end
        -- selbst geschlossen? Dann in dieser Instanz nicht wieder aufdraengen
        if ns.UI and CDB.closedIn ~= ns.InstanceKey(ctx) then ns.UI.Show() end
    else
        ns.ambiguous = false
        if ns.Data then ns.Safe("Run", ns.Data.RunEnd) end -- unbekannte Instanz: alten Run abschliessen
    end
    if ns.Caps then ns.Safe("Faehigkeiten", ns.Caps.Snapshot, true) end
    if ns.UI then ns.UI.Refresh() end
end
ns.OnEnterArea = onEnterArea

local handlers = {}

function handlers.ADDON_LOADED(name)
    if name ~= ADDON_NAME then return end
    ForeverDungeonGuideDB = defaults(ForeverDungeonGuideDB or {}, {
        settings = { showAllQuests = false, checkMode = true },
        edits = {},
        diag = {},
        data = {},
    })
    ForeverDungeonGuideCharDB = defaults(ForeverDungeonGuideCharDB or {}, {
        progress = {},
        selected = nil,
        pos = nil,
        lastVisit = {},
    })
    DB, CDB = ForeverDungeonGuideDB, ForeverDungeonGuideCharDB
    -- neue Einstellungen auch in bestehenden SavedVariables ergaenzen
    defaults(DB.settings, {
        showAllQuests = false, checkMode = true, showOtherFaction = false, hideOptional = false,
        theme = "standard", minimapHide = false, minimapAngle = 225,
        collectData = true, compactCombat = true, locked = false, scale = 1.0, alpha = 1.0,
    })
    defaults(DB, { data = {} })
    defaults(DB.data, { learned = {}, obs = {}, runs = {} })
    defaults(CDB, { lastVisit = {} })
    -- stabile Schritt-Kennungen: Position in der Routen-Datei (fuer die Datensammlung)
    for _, r in ipairs(ns.Routes) do
        for i, st in ipairs(r.steps) do st._key = st._key or i end
        local e = DB.edits[r.id]
        if e and e.steps then
            for i, st in ipairs(e.steps) do st._key = st._key or ("e" .. i) end
        end
    end
    ns.activeTheme = DB.settings.theme -- Design gilt fuer die ganze Sitzung
    -- nach /reload mitten im Kampf stimmt der Kampfstatus sonst bis zum naechsten Event nicht
    ns.inCombat = (ns.Call("InCombatLockdown") or ns.Call("UnitAffectingCombat", "player")) and true or false
    if not ns.GetRoute(CDB.selected) and ns.Routes[1] then CDB.selected = ns.Routes[1].id end
    ns.Diag("geladen " .. ns.VERSION)
    if ns.UI then ns.UI.Init() end
end

-- Der Timer-Aufruf laeuft ausserhalb des Event-Handlers -> eigens absichern.
local function onEnterAreaSafe() ns.Safe("Betreten", onEnterArea) end

function handlers.PLAYER_ENTERING_WORLD()
    if C_Timer and C_Timer.After then
        C_Timer.After(2, onEnterAreaSafe)
    else
        onEnterAreaSafe()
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
            -- unklarer Fluegel? mit dem neuen Bereich nochmal bewerten
            if ns.ambiguous and not ns.manualPick then
                local route, ambiguous = ns.Detect()
                if route then
                    if route ~= r then ns.Diag("Erkennung wechselt zu " .. route.id .. " (Bereich " .. ns.Str(sub) .. ")") end
                    ns.Select(route.id)
                    ns.ambiguous = ambiguous
                end
            end
        end
    end
    if ns.UI then ns.UI.Refresh() end
end
handlers.ZONE_CHANGED = onSubzone
handlers.ZONE_CHANGED_INDOORS = onSubzone

-- Bosskaempfe. Werte koennen in neueren Clients "secret" sein -> nur ueber ns.Str/ns.Eq anfassen.
function handlers.ENCOUNTER_START(encounterID, encounterName)
    if ns.Caps then ns.Caps.Count("ENCOUNTER_START") end
    ns.encounterActive = true
    ns.Diag("encounter_start id=" .. ns.Str(encounterID) .. " name=" .. ns.Str(encounterName))
end

function handlers.ENCOUNTER_END(encounterID, encounterName, _, _, success)
    if ns.Caps then ns.Caps.Count("ENCOUNTER_END") end
    ns.encounterActive = false
    ns.Diag("encounter_end id=" .. ns.Str(encounterID) .. " name=" .. ns.Str(encounterName)
        .. " erfolg=" .. ns.Str(success))
    if ns.Data then ns.Safe("Bosskill", ns.Data.OnEncounter, encounterID, encounterName, success) end
    if ns.UI then ns.UI.Refresh() end
end

-- Reserve, falls ENCOUNTER_END fehlt; doppelte Meldungen filtert Data.OnEncounter.
function handlers.BOSS_KILL(encounterID, encounterName)
    if ns.Caps then ns.Caps.Count("BOSS_KILL") end
    ns.Diag("boss_kill id=" .. ns.Str(encounterID) .. " name=" .. ns.Str(encounterName))
    if ns.Data then ns.Safe("Bosskill", ns.Data.OnEncounter, encounterID, encounterName, true) end
    if ns.UI then ns.UI.Refresh() end
end

local function onCombat(inCombat)
    return function()
        ns.inCombat = inCombat
        if ns.UI then ns.UI.Refresh() end
    end
end
handlers.PLAYER_REGEN_DISABLED = onCombat(true)
handlers.PLAYER_REGEN_ENABLED = onCombat(false)

local function onQuestChange()
    if ns.UI then ns.UI.Refresh() end
end
handlers.QUEST_ACCEPTED = onQuestChange
handlers.QUEST_REMOVED = onQuestChange
handlers.QUEST_TURNED_IN = onQuestChange

frame:SetScript("OnEvent", function(_, event, ...)
    local fn = handlers[event]
    if fn then ns.Safe(event, fn, ...) end
end)

for event in pairs(handlers) do
    local ok = pcall(frame.RegisterEvent, frame, event)
    if not ok then ns.Diag("Event nicht verfuegbar: " .. event) end
end

---------------------------------------------------------------------------
-- Aufruf: /fdg und Addon-Knopf an der Minimap (falls der Client ihn hat)
---------------------------------------------------------------------------

local function chat(msg)
    if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage("|cff33ccff[Guide]|r " .. msg) end
end
ns.Chat = chat

local function slash(msg)
    local cmd = string.lower(string.match(msg or "", "^%s*(%S*)") or "")
    if not ns.UI then return end
    if cmd == "" then
        ns.UI.Toggle()
    elseif cmd == "export" then
        ns.UI.ShowExport()
    elseif cmd == "optionen" or cmd == "options" then
        ns.UI.ShowOptions()
    elseif cmd == "liste" or cmd == "uebersicht" then
        ns.UI.ToggleOverview()
    else
        chat("/fdg = Fenster ein/aus, /fdg liste = Schrittübersicht, /fdg optionen, /fdg export")
    end
end

SLASH_FOREVERDUNGEONGUIDE1 = "/fdg"
SlashCmdList["FOREVERDUNGEONGUIDE"] = function(msg) ns.Safe("Befehl", slash, msg) end

function ForeverDungeonGuide_OnCompartmentClick()
    ns.Safe("Addon-Knopf", function() if ns.UI then ns.UI.Toggle() end end)
end

-- Tastenbelegung (Bindings.xml)
BINDING_HEADER_FOREVERDUNGEONGUIDE = "Forever Dungeon Guide"
BINDING_NAME_FOREVERDUNGEONGUIDE_NEXT = "Nächster Schritt"
BINDING_NAME_FOREVERDUNGEONGUIDE_PREV = "Vorheriger Schritt"
BINDING_NAME_FOREVERDUNGEONGUIDE_TOGGLE = "Fenster ein/aus"
BINDING_NAME_FOREVERDUNGEONGUIDE_OVERVIEW = "Schrittübersicht ein/aus"
BINDING_NAME_FOREVERDUNGEONGUIDE_POST = "Schritt in den Gruppenchat"

local function safe(fn)
    return function() ns.Safe("Taste", fn) end
end
ForeverDungeonGuide_Next = safe(function() ns.Step(ns.Current(), 1); if ns.UI then ns.UI.Refresh() end end)
ForeverDungeonGuide_Prev = safe(function() ns.Step(ns.Current(), -1); if ns.UI then ns.UI.Refresh() end end)
ForeverDungeonGuide_Toggle = safe(function() if ns.UI then ns.UI.Toggle() end end)
ForeverDungeonGuide_Overview = safe(function() if ns.UI then ns.UI.ToggleOverview() end end)
ForeverDungeonGuide_Post = safe(function() ns.PostStep() end)

-- Warum Addons gerade nicht in den Chat schreiben duerfen (nil = erlaubt).
-- Neuere Clients sperren addon-gesendete Chatnachrichten z. B. im Bosskampf; ein Versuch
-- loest dann das Blizzard-Fehlerfenster aus, das pcall NICHT abfaengt. Deshalb vorher fragen.
function ns.ChatBlockReason()
    if ns.Call("C_ChatInfo.InChatMessagingLockdown") == true then return "Chat-Sperre" end
    local E = type(Enum) == "table" and Enum.AddOnRestrictionType
    if type(E) == "table" then
        local labels = { Chat = "Chat-Sperre", Encounter = "Bosskampf", ChallengeMode = "Herausforderung" }
        for _, k in ipairs({ "Chat", "Encounter", "ChallengeMode" }) do
            if E[k] ~= nil and ns.Call("C_RestrictedActions.IsAddOnRestrictionActive", E[k]) == true then
                return labels[k]
            end
        end
    end
    return nil
end

-- Aktuellen Schritt in den Gruppen-/Instanzchat schreiben
function ns.PostStep()
    local r = ns.Current()
    local st = r and ns.GetSteps(r)[ns.GetIndex(r)]
    if not st then return end
    local text = st.text or ""
    local msg = ns.Utf8Trunc("[Guide] " .. text, 250)
    local channel
    if ns.Call("IsInGroup", LE_PARTY_CATEGORY_INSTANCE) then
        channel = "INSTANCE_CHAT"
    elseif ns.Call("IsInGroup") then
        channel = "PARTY"
    end
    if not channel then
        chat("Nicht in einer Gruppe: " .. text)
        return
    end
    local why = ns.ChatBlockReason()
    if why then
        chat("Gruppenchat gerade gesperrt (" .. why .. "), nur für dich: " .. text)
        ns.Diag("Chat gesperrt (" .. why .. "), nicht gesendet")
        return
    end
    local sent = false
    if C_ChatInfo and type(C_ChatInfo.SendChatMessage) == "function" then
        sent = pcall(C_ChatInfo.SendChatMessage, msg, channel)
    end
    if not sent and type(SendChatMessage) == "function" then
        sent = pcall(SendChatMessage, msg, channel)
    end
    if not sent then ns.Diag("Chat senden nicht möglich (" .. channel .. ")") end
end
