-- ForeverDungeonGuide - Anlernen und Datensammlung.
--
-- Alles bleibt lokal in den SavedVariables (ForeverDungeonGuideDB.data) und verlässt
-- das Spiel nur über den Export-Text, den der Spieler selbst kopiert. Gespeichert
-- werden keine Charakter- oder Accountnamen.
--
--   learned[routeId] = { instanceIDs = {[id]=n}, zones = {[name]=n}, mapIDs = {[id]=n}, subzones = {[name]=n} }
--       -> verbessert die Dungeon-Erkennung (immer aktiv)
--   obs[routeId] = { v = Routen-Version, steps = { [schrittKey] = { n, secs, subzones, mapIDs, encounters } } }
--       -> wo und wie lange ein Schritt dauert, welcher Boss dazu gehört (abschaltbar)
--   runs = { { route, start, finish, reason, maxStep, locale } }   (abschaltbar)

local _, ns = ...
local D = {}
ns.Data = D

local MAX_RUNS = 100
local RUN_GAP = 20 * 60

local function db() return ForeverDungeonGuideDB and ForeverDungeonGuideDB.data end
local function collecting() return ns.Setting("collectData") ~= false end

-- Zaehler erhoehen; Schluessel koennen "secret values" sein -> abgesichert
local function inc(t, key, w)
    if key == nil or key == "" then return end
    pcall(function() t[key] = (t[key] or 0) + (w or 1) end)
end

local function sub(t, k)
    local v = t[k]
    if not v then v = {}; t[k] = v end
    return v
end

---------------------------------------------------------------------------
-- Anlernen (Erkennung)
---------------------------------------------------------------------------

function D.Learn(route, weight)
    local data = db()
    if not data or not route then return end
    local ctx = ns.Context()
    if not ctx.inInstance then return end
    local L = sub(data.learned, route.id)
    inc(sub(L, "instanceIDs"), ctx.instanceID, weight)
    inc(sub(L, "zones"), ctx.zone, weight)
    inc(sub(L, "mapIDs"), ctx.mapID, weight)
    inc(sub(L, "subzones"), ctx.sub, weight)
end

---------------------------------------------------------------------------
-- Beobachtungen pro Schritt
---------------------------------------------------------------------------

local function stepObs(route, step, index)
    local data = db()
    local o = sub(data.obs, route.id)
    o.v = route.version or 1
    local steps = sub(o, "steps")
    return sub(steps, step._key or ("i" .. index))
end

-- Wird bei jedem Schrittwechsel aufgerufen (ns.GoTo).
function D.OnStepLeave(route, old, new, reason)
    local data = db()
    if not data then return end
    local now = ns.Now()
    local entered = ns.stepEnteredAt
    ns.stepEnteredAt = now
    if reason ~= "weiter" or not collecting() then return end
    local ctx = ns.Context()
    if not ctx.inInstance then return end
    local step = ns.GetSteps(route)[old]
    if not step then return end

    local o = stepObs(route, step, old)
    o.n = (o.n or 0) + 1
    if entered and now - entered > 0 and now - entered < 3600 then
        o.secs = (o.secs or 0) + (now - entered)
    end
    inc(sub(o, "subzones"), ctx.sub)
    inc(sub(o, "mapIDs"), ctx.mapID)

    -- Boss-Schritt kurz nach einem Bosskill verlassen: Encounter gehoert zu diesem Schritt
    local enc = ns.lastEncounter
    if step.type == "boss" and enc and now - enc.at < 300 then
        inc(sub(o, "encounters"), ns.Str(enc.id) .. ":" .. ns.Str(enc.name))
        ns.lastEncounter = nil
    end

    -- Run-Fortschritt
    local run = ns.currentRun
    if run and run.route == route.id and new > (run.maxStep or 0) then run.maxStep = new end
end

---------------------------------------------------------------------------
-- Bosskills: Hinweis im Fenster + Daten
---------------------------------------------------------------------------

local function lower(s)
    local ok, v = pcall(string.lower, s or "")
    return ok and v or ""
end

-- Sucht den Boss-Schritt zum Encounter (Name oder angelernte Encounter-ID).
local function findBossStep(route, id, name)
    local steps = ns.GetSteps(route)
    local data = db()
    local o = data and data.obs[route.id] and data.obs[route.id].steps or {}
    local lname = lower(name)
    local cur = ns.GetIndex(route)
    local bestIdx, bestDist
    for i, st in ipairs(steps) do
        if st.type == "boss" then
            local match = false
            if lname ~= "" and (lower(st.boss) == lname or string.find(lower(st.text), lname, 1, true)) then
                match = true
            end
            local so = o[st._key or ("i" .. i)]
            if not match and so and so.encounters then
                for k in pairs(so.encounters) do
                    if string.match(k, "^([^:]*)") == ns.Str(id) then match = true end
                end
            end
            if match then
                local dist = math.abs(i - cur)
                if not bestDist or dist < bestDist then bestIdx, bestDist = i, dist end
            end
        end
    end
    return bestIdx
end

function D.OnEncounter(id, name, success)
    if not (success == 1 or success == true) then return end
    local route = ns.Current()
    ns.lastEncounter = { id = id, name = name, at = ns.Now() }
    if not route then return end
    local idx = findBossStep(route, id, name)
    ns.bossHint = { name = ns.Str(name), idx = idx, at = ns.Now() }
    -- steht man gerade auf diesem Boss-Schritt, direkt zuordnen
    if idx and idx == ns.GetIndex(route) and collecting() then
        local step = ns.GetSteps(route)[idx]
        inc(sub(stepObs(route, step, idx), "encounters"), ns.Str(id) .. ":" .. ns.Str(name))
    end
end

---------------------------------------------------------------------------
-- Runs
---------------------------------------------------------------------------

function D.RunStart(route, reason)
    local data = db()
    if not data or not route or not collecting() then return end
    local now = ns.Now()
    local run = ns.currentRun
    if run and run.route == route.id and not run.finish and now - run.start < RUN_GAP and reason ~= "neu" then
        return
    end
    -- Flügel kurz nach dem Betreten von Hand korrigiert: denselben Run umschreiben
    if run and not run.finish and reason == "gewaehlt" and run.reason == "betreten" and now - run.start < 600 then
        run.route = route.id
        run.maxStep = ns.GetIndex(route)
        return
    end
    if run and not run.finish then run.finish = now end
    run = { route = route.id, start = now, reason = reason, maxStep = ns.GetIndex(route),
        locale = ns.Str(ns.Call("GetLocale")) }
    data.runs[#data.runs + 1] = run
    while #data.runs > MAX_RUNS do table.remove(data.runs, 1) end
    ns.currentRun = run
    ns.stepEnteredAt = now
end

function D.RunEnd()
    local run = ns.currentRun
    if run and not run.finish then run.finish = ns.Now() end
    ns.currentRun = nil
end

---------------------------------------------------------------------------
-- Serialisierung als Lua-Literal (sortiert, damit Exporte vergleichbar sind)
---------------------------------------------------------------------------

local KEYWORDS = { ["and"] = 1, ["break"] = 1, ["do"] = 1, ["else"] = 1, ["elseif"] = 1, ["end"] = 1,
    ["false"] = 1, ["for"] = 1, ["function"] = 1, ["if"] = 1, ["in"] = 1, ["local"] = 1, ["nil"] = 1,
    ["not"] = 1, ["or"] = 1, ["repeat"] = 1, ["return"] = 1, ["then"] = 1, ["true"] = 1,
    ["until"] = 1, ["while"] = 1 }

local function keyLiteral(k)
    if type(k) == "string" and string.match(k, "^[%a_][%w_]*$") and not KEYWORDS[k] then return k end
    if type(k) == "number" then return "[" .. tostring(k) .. "]" end
    return "[" .. string.format("%q", ns.Str(k)) .. "]"
end

local function sortedKeys(t)
    local keys = {}
    for k in pairs(t) do
        if type(k) == "string" or type(k) == "number" then keys[#keys + 1] = k end
    end
    table.sort(keys, function(a, b)
        if type(a) ~= type(b) then return type(a) == "number" end
        return a < b
    end)
    return keys
end

local function isArray(t)
    local n = 0
    for _ in pairs(t) do n = n + 1 end
    for i = 1, n do if t[i] == nil then return false end end
    return n > 0
end

function D.Literal(v, indent, depth)
    indent = indent or ""
    depth = depth or 0
    local tv = type(v)
    if tv == "string" then
        local s = string.format("%q", v)
        return (string.gsub(s, "\\\n", "\\n"))
    elseif tv == "number" then
        if v == math.floor(v) then return string.format("%d", v) end
        return string.format("%.3f", v)
    elseif tv == "boolean" then
        return v and "true" or "false"
    elseif tv == "table" then
        if depth > 8 then return "{}" end
        local inner = indent .. "  "
        local parts = {}
        if isArray(v) then
            for _, item in ipairs(v) do parts[#parts + 1] = inner .. D.Literal(item, inner, depth + 1) end
        else
            for _, k in ipairs(sortedKeys(v)) do
                parts[#parts + 1] = inner .. keyLiteral(k) .. " = " .. D.Literal(v[k], inner, depth + 1)
            end
        end
        if #parts == 0 then return "{}" end
        return "{\n" .. table.concat(parts, ",\n") .. ",\n" .. indent .. "}"
    end
    return "nil"
end
