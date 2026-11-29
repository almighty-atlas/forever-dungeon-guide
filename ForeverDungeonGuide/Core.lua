-- ForeverDungeonGuide - Kern: Daten, Fortschritt, Bearbeiten, Erkennung, Export.
-- Lua 5.1, keine externen Libraries. Alle Client-APIs defensiv (Existenzpruefung + pcall).

local ADDON_NAME, ns = ...
ns.Routes = ns.Routes or {}
ns.VERSION = "0.4.0"

local DB, CDB -- account-weit / pro Charakter (SavedVariables)
local SCHEMA -- aktuelle Schema-Nummer der SavedVariables (unten bei den Migrationen gesetzt)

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

function ns.Locale()
    return ns.Str(ns.Call("GetLocale") or "?")
end

-- Eigene Aenderungen liegen als Auflage ueber den Schritten der Routen-Datei,
-- verknuepft ueber die feste Schritt-ID. So kommen Verbesserungen der Routen-Dateien
-- weiter an, und Pruefungen/Aenderungen bleiben am richtigen Schritt haengen.
--   DB.overlay[routeId] = {
--     baseVersion, changed,
--     steps = { [schrittId] = { verified, seen = {[Sprache] = Bereich}, text, hint, type, questID,
--                               cleared = {feld = true}, deleted, edited, v = Routen-Version } },
--     added = { { id = "n...", after = schrittId oder 0, step = {...} }, ... },
--   }
local PATCH_FIELDS = { "type", "text", "hint", "questID", "verified", "optional", "boss", "faction" }
ns.PATCH_FIELDS = PATCH_FIELDS

local merged = {}

local function invalidate(route)
    if route then merged[route.id] = nil else merged = {} end
end
ns.InvalidateSteps = invalidate

local function overlayOf(route, create)
    local all = DB and DB.overlay
    if not all or not route then return nil end
    local o = all[route.id]
    if not o and create then
        o = { baseVersion = route.version or 1, steps = {}, added = {} }
        all[route.id] = o
    end
    if o and create then o.changed = now() end
    return o
end

local function applyPatch(base, p)
    local st = deepcopy(base)
    for k, v in pairs(p) do
        if k == "cleared" then
            for f in pairs(v) do st[f] = nil end
        elseif k ~= "deleted" and k ~= "v" then
            st[k] = deepcopy(v)
        end
    end
    return st
end

local function build(route)
    local o = overlayOf(route)
    local all = {}
    for _, base in ipairs(route.steps) do
        local p = o and o.steps and o.steps[base.id]
        local st = p and applyPatch(base, p) or deepcopy(base)
        if p and p.deleted then st._deleted = true end
        all[#all + 1] = st
    end
    for _, a in ipairs(o and o.added or {}) do
        local st = deepcopy(a.step)
        st.id, st.added = a.id, true
        local at
        if a.after == 0 then
            at = 0
        else
            for k, x in ipairs(all) do if x.id == a.after then at = k end end
        end
        table.insert(all, (at or #all) + 1, st)
    end
    local list = {}
    for _, st in ipairs(all) do if not st._deleted then list[#list + 1] = st end end
    return list
end

function ns.GetSteps(route)
    if not route then return {} end
    if not DB then return route.steps end
    local list = merged[route.id]
    if not list then
        list = build(route)
        merged[route.id] = list
    end
    return list
end

local function baseStep(route, id)
    for _, b in ipairs(route.steps) do if b.id == id then return b end end
    return nil
end

function ns.IsEdited(route)
    local o = overlayOf(route)
    return o ~= nil and (next(o.steps or {}) ~= nil or #(o.added or {}) > 0)
end

function ns.ResetEdits(route)
    if route and DB and DB.overlay then DB.overlay[route.id] = nil end
    invalidate(route)
    ns.SetIndex(route, 1)
end

-- Alle bekannten Bereichsnamen eines Schritts (Datei: Text oder {deDE=..., enUS=...};
-- beim Pruefen gesehen: seen[Sprache]).
function ns.AreaNames(step)
    local out = {}
    local function add(v) if type(v) == "string" and v ~= "" then out[#out + 1] = v end end
    if type(step.subzone) == "table" then for _, v in pairs(step.subzone) do add(v) end else add(step.subzone) end
    if type(step.seen) == "table" then for _, v in pairs(step.seen) do add(v) end end
    add(step.seenSubzone)
    return out
end

-- Bereichsnamen nur aus der Routen-Datei (fuer das Mitlaufen). "seen" bleibt dafuer aussen vor:
-- dort steht der Bereich, in dem "Stimmt" gedrueckt wurde, und das ist oft schon der naechste.
function ns.FileAreaNames(step)
    local out = {}
    if type(step.subzone) == "table" then
        for _, v in pairs(step.subzone) do if type(v) == "string" then out[#out + 1] = v end end
    elseif type(step.subzone) == "string" then
        out[1] = step.subzone
    end
    return out
end

-- Allgemeiner Bereich: Minimap zeigt nur den Dungeon-Namen (z. B. "Das Scharlachrote Kloster"
-- zwischen den benannten Raeumen, in allen Fluegeln gleich). Taugt weder zum Erkennen noch
-- zum Mitlaufen.
function ns.IsGenericArea(sub, ctx)
    if sub == nil or sub == "" or ns.IsSecret(sub) then return true end
    ctx = ctx or ns.Context()
    if ns.Eq(sub, ctx.zone) or ns.Eq(sub, ctx.name) then return true end
    return false
end

-- Bereichsname fuer die Anzeige, moeglichst in der Sprache des Clients
-- Reihenfolge: gepflegter Name aus der Datei in der eigenen Sprache, dann der beim Pruefen
-- gesehene, dann irgendein Datei-Name (meist englisch aus den Quellen).
function ns.AreaName(step)
    local loc = ns.Locale()
    if type(step.subzone) == "table" and step.subzone[loc] then return step.subzone[loc] end
    if type(step.seen) == "table" and step.seen[loc] then return step.seen[loc] end
    if type(step.subzone) == "table" then
        local v = step.subzone.enUS or select(2, next(step.subzone))
        if v then return v end
    elseif type(step.subzone) == "string" then
        return step.subzone
    end
    if step.seenSubzone then return step.seenSubzone end
    -- sonst irgendein gesehener Name (andere Sprache) statt gar keiner
    return ns.AreaNames(step)[1]
end

-- Alte Vollkopie (SavedVariables bis 0.2.x, Export-Format 2) in eine Auflage umrechnen.
-- Bis 0.2.x war _key = Position in der Routen-Datei = heutige Schritt-ID.
function ns.EditsToOverlay(route, e, locale)
    local o = { baseVersion = e.baseVersion or 1, changed = e.changed, steps = {}, added = {}, migrated = true }
    local seenIds, prevId = {}, 0
    for _, st in ipairs(e.steps or {}) do
        local key = st._key
        local base = type(key) == "number" and baseStep(route, key) or nil
        if base and not seenIds[key] then
            seenIds[key] = true
            local p = {}
            for _, f in ipairs(PATCH_FIELDS) do
                if st[f] ~= base[f] then
                    if st[f] == nil then
                        p.cleared = p.cleared or {}
                        p.cleared[f] = true
                    else
                        p[f] = st[f]
                    end
                end
            end
            if st.seenSubzone then p.seen = { [locale] = st.seenSubzone } end
            if st.edited then p.edited = true end
            if next(p) then
                p.v = o.baseVersion
                o.steps[key] = p
            end
            prevId = key
        elseif type(key) == "number" then
            -- Schritt gibt es in der Routen-Datei nicht mehr (per Update entfernt): weglassen
        else
            local id = type(key) == "string" and key or ("m" .. (#o.added + 1))
            local copy = {}
            for k, v in pairs(st) do
                if k ~= "_key" and k ~= "seenSubzone" and k ~= "id" then copy[k] = deepcopy(v) end
            end
            if st.seenSubzone then copy.seen = { [locale] = st.seenSubzone } end
            o.added[#o.added + 1] = { id = id, after = prevId, step = copy }
            prevId = id
        end
    end
    for _, b in ipairs(route.steps) do
        if not seenIds[b.id] then
            o.steps[b.id] = o.steps[b.id] or {}
            o.steps[b.id].deleted = true
        end
    end
    return o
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

-- Fortschritt wird ueber die Schritt-ID gemerkt (die Position ist nur ein Rueckfall),
-- damit er nach Routen-Updates oder eigenen Einfuegungen beim richtigen Schritt bleibt.
function ns.GetIndex(route)
    if not route or not CDB then return 1 end
    local steps = ns.GetSteps(route)
    local id = CDB.progressId and CDB.progressId[route.id]
    if id ~= nil then
        for k, st in ipairs(steps) do
            if st.id == id then
                CDB.progress[route.id] = k
                return k
            end
        end
    end
    local i = CDB.progress[route.id] or 1
    if i < 1 then i = 1 end
    if i > #steps then i = #steps end
    return i
end

function ns.SetIndex(route, i)
    if route and CDB then
        CDB.progress[route.id] = i
        CDB.progressId = CDB.progressId or {}
        local st = ns.GetSteps(route)[i]
        CDB.progressId[route.id] = st and st.id or nil
    end
end

-- Zentraler Schrittwechsel: sammelt Daten zum verlassenen Schritt.
function ns.GoTo(route, i, reason)
    local old = ns.GetIndex(route)
    if i == old then return i end
    ns.ConfirmPick(route)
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

-- Steht man auf dem letzten sichtbaren Schritt, ist die Route durch.
function ns.IsDone(route)
    local list = ns.VisibleList(route)
    return #list > 1 and ns.GetIndex(route) == list[#list]
end

-- Fortschritt auf den ersten sichtbaren Schritt (neuer Durchgang), ohne Run-Logik
function ns.FreshStart(route)
    local list = ns.VisibleList(route)
    if list[1] then ns.SetIndex(route, list[1]) end
    ns.bossHint = nil
end

-- Mitlaufen: Bereich betreten -> zum ersten spaeteren Schritt in diesem Bereich.
-- Nur vorwaerts: auf dem Rueckweg nach dem Endboss passiert nichts. Einen neuen Durchgang
-- beginnt erst das naechste Betreten (onEnterArea).
function ns.AutoArea(route, sub)
    if not route or ns.Setting("autoFollow") == false or ns.IsGenericArea(sub) then return false end
    local steps = ns.GetSteps(route)
    local cur = ns.GetIndex(route)
    local function inArea(st)
        for _, name in ipairs(ns.FileAreaNames(st)) do if name == sub then return true end end
        return false
    end
    if steps[cur] and inArea(steps[cur]) then return false end
    for k = cur + 1, #steps do
        if ns.IsVisible(steps[k]) and inArea(steps[k]) then
            if k ~= cur then
                ns.GoTo(route, k, "auto")
                ns.autoNote = { text = "Automatisch weiter: " .. sub, at = ns.Now() }
                ns.Diag("mitgelaufen " .. route.id .. " -> #" .. ns.Str(steps[k].id) .. " (Bereich " .. sub .. ")")
                return true
            end
            return false
        end
    end
    return false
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

-- Tabelle, in die Aenderungen an diesem Schritt geschrieben werden:
-- fuer Schritte aus der Datei die Auflage, fuer selbst eingefuegte der Schritt selbst.
local function patchFor(route, st)
    local o = overlayOf(route, true)
    if st.added then
        for _, a in ipairs(o.added) do if a.id == st.id then return a.step end end
        return nil
    end
    local p = o.steps[st.id]
    if not p then
        p = {}
        o.steps[st.id] = p
    end
    p.v = route.version or 1
    return p
end

function ns.MarkVerified(route, i)
    local st = ns.GetSteps(route)[i]
    if not st then return end
    local p = patchFor(route, st)
    if not p then return end
    p.verified = true
    local sub = minimapZone()
    if not ns.IsGenericArea(sub) then
        p.seen = p.seen or {}
        p.seen[ns.Locale()] = sub
    end
    invalidate(route)
    if ns.pendingPick and ns.pendingPick.route == route.id then
        ns.ConfirmPick(route)
    elseif ns.Data then
        ns.Safe("Anlernen", ns.Data.Learn, route, 1)
    end
    ns.Diag("geprueft " .. route.id .. " #" .. ns.Str(st.id) .. " sub=" .. ns.Str(sub))
end

-- fields: type, text, hint, questID, verified ("" = Feld leeren)
function ns.UpdateStep(route, i, fields)
    local st = ns.GetSteps(route)[i]
    if not st then return end
    local p = patchFor(route, st)
    if not p then return end
    local base = (not st.added) and baseStep(route, st.id) or nil
    local function set(k, v)
        if st.added then
            p[k] = v
        elseif v == nil then
            p[k] = nil
            if base and base[k] ~= nil then
                p.cleared = p.cleared or {}
                p.cleared[k] = true
            end
        else
            if p.cleared then p.cleared[k] = nil end
            if base and base[k] == v then p[k] = nil else p[k] = v end
        end
    end
    for k, v in pairs(fields) do
        if v == "" then v = nil end
        set(k, v)
    end
    local newType = fields.type or st.type
    if newType ~= "quest" then set("questID", nil) end
    if p.cleared and next(p.cleared) == nil then p.cleared = nil end
    p.edited = true
    invalidate(route)
    ns.Diag("geaendert " .. route.id .. " #" .. ns.Str(st.id))
end

local insertCounter = 0
function ns.InsertStep(route, after, fields)
    local steps = ns.GetSteps(route)
    local o = overlayOf(route, true)
    insertCounter = insertCounter + 1
    local id = "n" .. ns.Now() .. "_" .. insertCounter
    local st = { type = "move", text = "", verified = false, edited = true }
    for k, v in pairs(fields) do
        if v ~= "" then st[k] = v end
    end
    if st.type ~= "quest" then st.questID = nil end
    local sub = minimapZone()
    if not ns.IsGenericArea(sub) then st.seen = { [ns.Locale()] = sub } end
    local anchor = steps[after] and steps[after].id or 0
    o.added[#o.added + 1] = { id = id, after = anchor, step = st }
    invalidate(route)
    local pos = 1
    for k, x in ipairs(ns.GetSteps(route)) do if x.id == id then pos = k end end
    ns.SetIndex(route, pos)
    ns.Diag("eingefuegt " .. route.id .. " " .. id .. " nach #" .. ns.Str(anchor) .. " sub=" .. ns.Str(sub))
    return pos
end

function ns.DeleteStep(route, i)
    local steps = ns.GetSteps(route)
    local st = steps[i]
    if #steps <= 1 or not st then return end
    local o = overlayOf(route, true)
    if st.added then
        for k, a in ipairs(o.added) do
            if a.id == st.id then
                table.remove(o.added, k)
                for _, b in ipairs(o.added) do if b.after == a.id then b.after = a.after end end
                break
            end
        end
    else
        patchFor(route, st).deleted = true
    end
    invalidate(route)
    local n = #ns.GetSteps(route)
    if (CDB and CDB.progress[route.id] or 1) > n then ns.SetIndex(route, n) end
    ns.Diag("geloescht " .. route.id .. " #" .. ns.Str(st.id))
end

---------------------------------------------------------------------------
-- Dungeon-Erkennung
---------------------------------------------------------------------------

local function routeHasSubzone(route, sub)
    if not sub or sub == "" then return false end
    for _, st in ipairs(ns.GetSteps(route)) do
        for _, name in ipairs(ns.AreaNames(st)) do
            if name == sub then return true end
        end
    end
    return false
end

-- Zaehler aus den angelernten Daten (0, wenn unbekannt oder nicht lesbar)
local function learnedCount(L, cat, key)
    local t = L and L[cat]
    if type(t) ~= "table" or key == nil or ns.IsSecret(key) then return 0 end
    local ok, v = pcall(function() return t[key] end)
    return ok and tonumber(v) or 0
end

-- Gibt (route, mehrdeutig) zurueck oder nil.
-- Kandidaten: statische match-Daten ODER angelernte Daten. Danach Punkte nach Mehrheit:
-- Karten-ID: meiste Stimmen +10, sonst +2; Bereich: meiste Stimmen +4, sonst +1;
-- bekannter Bereich aus den Schritten +4; zuletzt gewaehlt +1.
-- So setzt sich bei einem Fehlklick die richtige Route mit der Zeit durch.
function ns.Detect(ctx)
    ctx = ctx or ns.Context()
    if not ctx.inInstance then return nil end
    local learned = DB and DB.data.learned or {}

    local cands = {}
    for _, r in ipairs(ns.Routes) do
        local m = r.match or {}
        local L = learned[r.id]
        local isCandidate = (m.instanceID and ns.Eq(m.instanceID, ctx.instanceID))
            or contains(m.zoneNames, ctx.zone) or contains(m.zoneNames, ctx.name)
            or learnedCount(L, "instanceIDs", ctx.instanceID) > 0
            or learnedCount(L, "zones", ctx.zone) > 0
        if isCandidate then
            local mapN = learnedCount(L, "mapIDs", ctx.mapID)
            if ctx.mapID and contains(m.mapIDs, ctx.mapID) then mapN = mapN + 5 end
            local subN = ns.IsGenericArea(ctx.sub, ctx) and 0 or learnedCount(L, "subzones", ctx.sub)
            cands[#cands + 1] = { r = r, map = mapN, sub = subN }
        end
    end
    if #cands == 0 then return nil end
    local maxMap, maxSub = 0, 0
    for _, c in ipairs(cands) do
        if c.map > maxMap then maxMap = c.map end
        if c.sub > maxSub then maxSub = c.sub end
    end

    local best, bestScore, tie = nil, -1, false
    for _, c in ipairs(cands) do
        local score = 0
        if c.map > 0 then score = score + (c.map == maxMap and 10 or 2) end
        if c.sub > 0 then
            score = score + (c.sub == maxSub and 4 or 1)
        elseif not ns.IsGenericArea(ctx.sub, ctx) and routeHasSubzone(c.r, ctx.sub) then
            score = score + 4
        end
        if CDB and CDB.selected == c.r.id then score = score + 1 end
        if score > bestScore then
            best, bestScore, tie = c.r, score, false
        elseif score == bestScore then
            tie = true
        end
    end
    local ambiguous = #cands > 1 and (tie or bestScore < 4)
    local list = {}
    for _, c in ipairs(cands) do list[#list + 1] = c.r end
    return best, ambiguous, list
end

-- manual = true: vom Spieler aus der Liste gewaehlt. Gelernt wird erst, wenn man in
-- dieser Route wirklich weiterschaltet oder "Stimmt" drueckt (ns.ConfirmPick) - blosses
-- Nachlesen einer anderen Route lernt also nichts. War die Erkennung eindeutig fuer
-- einen anderen Dungeon, wird gar nicht gelernt.
function ns.Select(id, manual)
    local r = ns.GetRoute(id)
    if r and manual and ns.Call("IsInInstance") then
        local det, amb = ns.Detect()
        local weight = 0
        if not det or amb then
            weight = 3
        elseif det.id == id then
            weight = 1
        end
        if weight > 0 then
            ns.pendingPick = { route = id, weight = weight, key = ns.InstanceKey() }
        else
            ns.pendingPick = nil
            ns.Diag("nur angesehen: " .. id .. " (erkannt: " .. det.id .. ")")
        end
        ns.manualPick = true
        ns.ambiguous = false
    end
    if CDB then CDB.selected = id end
    if r then ns.FixIndex(r) end
    return r
end

-- Wird beim Benutzen einer Route aufgerufen: offene Auswahl jetzt anlernen.
function ns.ConfirmPick(route)
    local pick = ns.pendingPick
    if not pick or not route or pick.route ~= route.id or pick.key ~= ns.InstanceKey() then return end
    ns.pendingPick = nil
    if ns.Data then
        ns.Safe("Anlernen", ns.Data.Learn, route, pick.weight)
        ns.Safe("Run", ns.Data.RunStart, route, "gewaehlt")
    end
    ns.Diag("angelernt: " .. route.id .. " (Gewicht " .. pick.weight .. ")")
end

function ns.Current()
    return CDB and ns.GetRoute(CDB.selected) or ns.Routes[1]
end

---------------------------------------------------------------------------
-- Export (kopierbarer Text: Lua-Datensatz, wird mit tools/scripts/merge_exports.lua ausgewertet)
---------------------------------------------------------------------------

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
    out[#out + 1] = "  format = 3, addon = " .. D.Literal(ns.VERSION) .. ", build = " .. D.Literal(ns.Str(build))
        .. ", interface = " .. D.Literal(tonumber(iface) or ns.Str(iface))
        .. ", locale = " .. D.Literal(ns.Str(ns.Call("GetLocale"))) .. ", created = " .. D.Literal(now()) .. ","
    local versions = {}
    for _, r in ipairs(ns.Routes) do versions[r.id] = r.version or 1 end
    out[#out + 1] = "  routes = " .. D.Literal(versions, "  ") .. ","
    out[#out + 1] = "  overlay = " .. D.Literal(DB.overlay or {}, "  ") .. ","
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

---------------------------------------------------------------------------
-- Migration der SavedVariables (Schema-Nummer in DB.schema)
---------------------------------------------------------------------------

SCHEMA = 2

-- Jede Stufe hebt genau eine Schema-Nummer an und laesst alte Daten als Sicherung liegen.
local MIGRATIONS = {
    -- 1 -> 2: Vollkopien (DB.edits) werden zur Auflage pro Schritt-ID (DB.overlay).
    [1] = function()
        local loc = ns.Locale()
        local n = 0
        for rid, e in pairs(DB.edits or {}) do
            local r = ns.GetRoute(rid)
            if r and type(e) == "table" and type(e.steps) == "table" then
                DB.overlay[rid] = ns.EditsToOverlay(r, e, loc)
                n = n + 1
            end
        end
        if DB.edits and next(DB.edits) then DB.legacyEdits = DB.edits end
        DB.edits = nil
        ns.Diag("Migration 1->2: " .. n .. " geaenderte Route(n) in Auflagen umgerechnet")
    end,
}

function ns.Migrate()
    DB.schema = DB.schema or 1
    while DB.schema < SCHEMA do
        local step = MIGRATIONS[DB.schema]
        if step then
            local ok, err = pcall(step)
            if not ok then
                ns.Error("Migration " .. DB.schema, err)
                return
            end
        end
        DB.schema = DB.schema + 1
    end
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
        ns.pendingPick = nil
        -- Tod/Ruhestein: Run nur unterbrechen; geht es bald weiter, bleibt es derselbe Run
        if ns.Data then ns.Safe("Run", ns.Data.RunPause) end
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
        -- RunStart setzt einen unterbrochenen Run desselben Dungeons fort
        if ns.IsDone(route) then
            ns.FreshStart(route)   -- Route war durch: neuer Durchgang, keine Frage noetig
        end
        if ns.Data then ns.Safe("Run", ns.Data.RunStart, route, "betreten") end
        if fresh and ns.GetIndex(route) > 1 and ns.UI then ns.UI.AskResume(route) end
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
    local fresh = ForeverDungeonGuideDB == nil
    ForeverDungeonGuideDB = defaults(ForeverDungeonGuideDB or {}, {
        settings = { showAllQuests = false, checkMode = true },
        overlay = {},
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
        autoFollow = true,
        theme = "standard", minimapHide = false, minimapAngle = 225,
        collectData = true, compactCombat = true, locked = false, scale = 1.0, alpha = 1.0,
    })
    defaults(DB, { data = {} })
    defaults(DB.data, { learned = {}, obs = {}, runs = {} })
    defaults(CDB, { lastVisit = {}, progressId = {} })
    defaults(DB, { overlay = {} })
    -- feste Schritt-IDs stehen in den Routen-Dateien; fehlt eine, Position als Notloesung
    for _, r in ipairs(ns.Routes) do
        for i, st in ipairs(r.steps) do
            if st.id == nil then
                st.id = i
                ns.Diag("Route " .. r.id .. ": Schritt " .. i .. " ohne id")
            end
        end
    end
    -- SavedVariables-Schema: 1 = bis 0.2.x (Vollkopie in DB.edits), 2 = Auflage pro Schritt-ID
    if fresh then DB.schema = SCHEMA end
    ns.Migrate()
    invalidate()
    -- Fortschritt aus alten Daten (nur Position) einmalig an die Schritt-ID binden
    for _, r in ipairs(ns.Routes) do
        if CDB.progress[r.id] and CDB.progressId[r.id] == nil then ns.SetIndex(r, ns.GetIndex(r)) end
    end
    if ns.Data then ns.Safe("Run", ns.Data.RestoreRun) end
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
            if ns.ambiguous and not ns.manualPick and not ns.IsGenericArea(sub) then
                local route, ambiguous = ns.Detect()
                if route then
                    if route ~= r then
                        ns.Diag("Erkennung wechselt zu " .. route.id .. " (Bereich " .. ns.Str(sub) .. ")")
                        ns.Select(route.id)
                        local fresh = ns.Now() - (CDB.lastVisit[route.id] or 0) > RESUME_GAP
                        if fresh or ns.IsDone(route) then ns.FreshStart(route) end
                        CDB.lastVisit[route.id] = ns.Now()
                        if ns.Data then ns.Safe("Run", ns.Data.RunStart, route, "erkannt") end
                        r = route
                    end
                    ns.ambiguous = ambiguous
                end
            end
            ns.Safe("Mitlaufen", ns.AutoArea, r, sub)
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
