-- Führt Exporte aus dem Spiel (eigene und von Freunden) zusammen und erstellt einen
-- Bericht mit Vorschlägen für die Routen-Dateien.
--
-- Aufruf aus dem Repo-Root:
--   lua5.1 tools/scripts/merge_exports.lua exports/*.txt > bericht.md
--
-- Sicherheit: Die Exporte werden NICHT als Lua ausgeführt, sondern mit einem kleinen
-- Parser gelesen, der nur Daten-Literale versteht (Tabellen, Texte, Zahlen, true/false).

local MAX_SIZE = 5 * 1024 * 1024
local MAX_DEPTH = 20

---------------------------------------------------------------------------
-- Sicherer Parser für Lua-Daten-Literale
---------------------------------------------------------------------------

local function parse(src)
    local pos, len = 1, #src

    local function fail(msg) error(msg .. " (Zeichen " .. pos .. ")", 0) end

    local function skip()
        while pos <= len do
            local c = src:sub(pos, pos)
            if c:match("%s") then
                pos = pos + 1
            elseif src:sub(pos, pos + 1) == "--" then
                local eq = src:match("^%-%-%[(=*)%[", pos)
                if eq then
                    local close = "]" .. eq .. "]"
                    local e = src:find(close, pos, true)
                    pos = e and (e + #close) or (len + 1)
                else
                    local e = src:find("\n", pos, true)
                    pos = e and (e + 1) or (len + 1)
                end
            else
                return
            end
        end
    end

    local ESC = { n = "\n", t = "\t", r = "\r", a = "\a", b = "\b", f = "\f", v = "\v",
        ["\\"] = "\\", ['"'] = '"', ["'"] = "'", ["\n"] = "\n" }

    local function readString()
        local q = src:sub(pos, pos)
        pos = pos + 1
        local buf = {}
        while true do
            if pos > len then fail("Text nicht beendet") end
            local c = src:sub(pos, pos)
            if c == q then pos = pos + 1; break end
            if c == "\n" then fail("Zeilenumbruch im Text") end
            if c == "\\" then
                local n = src:sub(pos + 1, pos + 1)
                if ESC[n] then
                    buf[#buf + 1] = ESC[n]; pos = pos + 2
                elseif n:match("%d") then
                    local digits = src:match("^%d%d?%d?", pos + 1)
                    local code = tonumber(digits)
                    if code > 255 then fail("ungültiges Zeichen") end
                    buf[#buf + 1] = string.char(code); pos = pos + 1 + #digits
                else
                    fail("unbekannte Escape-Sequenz")
                end
            else
                buf[#buf + 1] = c; pos = pos + 1
            end
        end
        return table.concat(buf)
    end

    local value

    local function readTable(depth)
        if depth > MAX_DEPTH then fail("zu tief verschachtelt") end
        pos = pos + 1 -- {
        local t, n = {}, 0
        while true do
            skip()
            local c = src:sub(pos, pos)
            if c == "}" then pos = pos + 1; return t end
            if c == "[" then
                pos = pos + 1
                skip()
                local k = value(depth + 1)
                skip()
                if src:sub(pos, pos) ~= "]" then fail("] erwartet") end
                pos = pos + 1
                skip()
                if src:sub(pos, pos) ~= "=" then fail("= erwartet") end
                pos = pos + 1
                skip()
                t[k] = value(depth + 1)
            else
                local name = src:match("^[%a_][%w_]*", pos)
                local after = name and src:match("^%s*=", pos + #name)
                if name and after and not src:match("^%s*==", pos + #name)
                    and name ~= "true" and name ~= "false" and name ~= "nil" then
                    pos = pos + #name
                    skip()
                    pos = pos + 1 -- =
                    skip()
                    t[name] = value(depth + 1)
                else
                    n = n + 1
                    t[n] = value(depth + 1)
                end
            end
            skip()
            local sep = src:sub(pos, pos)
            if sep == "," or sep == ";" then
                pos = pos + 1
            elseif sep ~= "}" then
                fail(", oder } erwartet")
            end
        end
    end

    value = function(depth)
        skip()
        local c = src:sub(pos, pos)
        if c == "{" then return readTable(depth) end
        if c == '"' or c == "'" then return readString() end
        local num = src:match("^%-?%d+%.?%d*", pos)
        if num then pos = pos + #num; return tonumber(num) end
        local name = src:match("^[%a_][%w_]*", pos)
        if name == "true" then pos = pos + 4; return true end
        if name == "false" then pos = pos + 5; return false end
        if name == "nil" then pos = pos + 3; return nil end
        fail("unerwartetes Zeichen '" .. c .. "'")
    end

    skip()
    if src:match("^return[^%w_]", pos) then pos = pos + 6 end
    local v = value(0)
    skip()
    if pos <= len then fail("unerwarteter Text nach dem Datensatz") end
    return v
end

---------------------------------------------------------------------------
-- Aktuelle Routen laden (eigene Dateien aus dem Repo)
---------------------------------------------------------------------------

local function loadRoutes()
    local routes = {}
    local p = io.popen('ls ForeverDungeonGuide/Routes/*.lua 2>/dev/null')
    for f in p:lines() do
        local ns = {}
        local chunk = assert(loadfile(f))
        chunk("ForeverDungeonGuide", ns)
        for _, r in ipairs(ns.Routes or {}) do routes[r.id] = r end
    end
    p:close()
    return routes
end

---------------------------------------------------------------------------
-- Zusammenführen
---------------------------------------------------------------------------

local function addCounts(dst, src)
    if type(src) ~= "table" then return end
    for k, v in pairs(src) do
        if type(v) == "number" then dst[k] = (dst[k] or 0) + v end
    end
end

local function top(t, n)
    local list = {}
    for k, v in pairs(t or {}) do list[#list + 1] = { k = k, v = v } end
    table.sort(list, function(a, b) if a.v ~= b.v then return a.v > b.v end return tostring(a.k) < tostring(b.k) end)
    local out = {}
    for i = 1, math.min(n or #list, #list) do out[i] = tostring(list[i].k) .. " (" .. list[i].v .. ")" end
    return table.concat(out, ", ")
end

local files = { ... }
if #files == 0 then
    io.stderr:write("Aufruf: lua5.1 tools/scripts/merge_exports.lua exports/*.txt\n")
    os.exit(1)
end

local routes = loadRoutes()
local learned, obs, runs, edits = {}, {}, {}, {}
local meta = {}

for _, file in ipairs(files) do
    local fh = io.open(file, "rb")
    if not fh then
        io.stderr:write("Nicht lesbar: " .. file .. "\n")
    else
        local src = fh:read("*a")
        fh:close()
        if #src > MAX_SIZE then
            io.stderr:write("Zu groß, übersprungen: " .. file .. "\n")
        else
            local ok, data = pcall(parse, src)
            if not ok or type(data) ~= "table" then
                io.stderr:write("Kein gültiger Export (" .. tostring(data) .. "): " .. file .. "\n")
            else
                meta[#meta + 1] = { file = file, addon = data.addon, locale = data.locale,
                    interface = data.interface, created = data.created,
                    caps = type(data.caps) == "table" and data.caps or nil }
                for rid, L in pairs(data.learned or {}) do
                    local dst = learned[rid] or { instanceIDs = {}, zones = {}, mapIDs = {}, subzones = {}, exporters = 0 }
                    learned[rid] = dst
                    dst.exporters = dst.exporters + 1
                    for _, cat in ipairs({ "instanceIDs", "zones", "mapIDs", "subzones" }) do addCounts(dst[cat], L[cat]) end
                end
                for rid, O in pairs(data.obs or {}) do
                    local dr = obs[rid] or {}
                    obs[rid] = dr
                    for key, so in pairs(O.steps or {}) do
                        local d = dr[key] or { n = 0, secs = 0, subzones = {}, mapIDs = {}, encounters = {} }
                        dr[key] = d
                        d.n = d.n + (tonumber(so.n) or 0)
                        d.secs = d.secs + (tonumber(so.secs) or 0)
                        addCounts(d.subzones, so.subzones)
                        addCounts(d.mapIDs, so.mapIDs)
                        addCounts(d.encounters, so.encounters)
                    end
                end
                for _, run in ipairs(data.runs or {}) do
                    if type(run) == "table" and run.route then
                        local d = runs[run.route] or { n = 0, secs = 0, timed = 0, maxStep = 0 }
                        runs[run.route] = d
                        d.n = d.n + 1
                        if tonumber(run.finish) and tonumber(run.start) then
                            d.secs = d.secs + (run.finish - run.start); d.timed = d.timed + 1
                        end
                        d.maxStep = math.max(d.maxStep, tonumber(run.maxStep) or 0)
                    end
                end
                for rid, e in pairs(data.edits or {}) do
                    edits[rid] = edits[rid] or {}
                    table.insert(edits[rid], { file = file, steps = e.steps or {}, base = e.baseVersion })
                end
            end
        end
    end
end

---------------------------------------------------------------------------
-- Bericht
---------------------------------------------------------------------------

local out = {}
local function w(s) out[#out + 1] = s or "" end

w("# Auswertung der Exporte")
w()
w("| Datei | Addon | Sprache | Interface | Erstellt |")
w("|---|---|---|---|---|")
for _, m in ipairs(meta) do
    w(string.format("| %s | %s | %s | %s | %s |", m.file, tostring(m.addon), tostring(m.locale),
        tostring(m.interface), tostring(m.created)))
end

---------------------------------------------------------------------------
-- Client-Faehigkeiten und Dungeon-Journal (aus dem Abschnitt "caps")
---------------------------------------------------------------------------

local function yn(v)
    if v == true then return "ja" elseif v == false then return "nein" end
    return tostring(v)
end

local function capsLine(label, c)
    if type(c) ~= "table" then return end
    local parts = { "Zone " .. tostring(c.zone) }
    if c.sub and c.sub ~= "" then parts[#parts + 1] = "Bereich " .. tostring(c.sub) end
    if c.instanceID then parts[#parts + 1] = "instanceID " .. tostring(c.instanceID) end
    parts[#parts + 1] = "Karte " .. tostring(c.mapID) .. (c.mapType and (" (Typ " .. tostring(c.mapType) .. ")") or "")
    parts[#parts + 1] = "Position " .. yn(c.position) .. ", UnitPosition " .. yn(c.unitPosition)
    if c.floors then
        local f = {}
        for _, fl in ipairs(c.floors) do f[#f + 1] = tostring(fl.name) .. "=" .. tostring(fl.mapID) end
        parts[#parts + 1] = "Etagen: " .. table.concat(f, ", ")
    end
    if c.journalInstance then parts[#parts + 1] = "Journal-Instanz " .. tostring(c.journalInstance) end
    if c.encountersOnMap then parts[#parts + 1] = "Bosse auf Karte " .. tostring(c.encountersOnMap) end
    if c.entrances then parts[#parts + 1] = "Eingänge: " .. (#c.entrances > 0 and table.concat(c.entrances, ", ") or "keine") end
    if c.waypointAllowed ~= nil then parts[#parts + 1] = "Wegpunkt erlaubt " .. yn(c.waypointAllowed) end
    parts[#parts + 1] = "Chat-Sperre " .. yn(c.chatLockdown) .. ", Fraktion " .. tostring(c.faction)
    w("- **" .. label .. "** (" .. tostring(c.at) .. "): " .. table.concat(parts, "; "))
    local missing, broken = {}, {}
    for api, ok in pairs(c.apis or {}) do if ok ~= true then missing[#missing + 1] = api end end
    for t, res in pairs(c.templates or {}) do if res ~= "ok" then broken[#broken + 1] = t .. " (" .. tostring(res) .. ")" end end
    table.sort(missing); table.sort(broken)
    w("  - fehlende APIs: " .. (#missing > 0 and table.concat(missing, ", ") or "keine"))
    w("  - Templates mit Fehler: " .. (#broken > 0 and table.concat(broken, "; ") or "keine"))
end

local anyCaps = false
for _, m in ipairs(meta) do if m.caps then anyCaps = true end end
if anyCaps then
    w()
    w("## Client-Fähigkeiten")
    for _, m in ipairs(meta) do
        local c = m.caps
        if c then
            w()
            w("### " .. m.file .. " (" .. tostring(c.locale or m.locale) .. ", Build " .. tostring(c.build) .. ")")
            local ev = c.events or {}
            w("- Ereignisse: ENCOUNTER_START " .. tostring(ev.ENCOUNTER_START or 0) .. ", ENCOUNTER_END "
                .. tostring(ev.ENCOUNTER_END or 0) .. ", BOSS_KILL " .. tostring(ev.BOSS_KILL or 0))
            capsLine("draußen", c.draussen)
            capsLine("in der Instanz", c.instanz)
            if type(c.journal) == "table" then
                w("- Dungeon-Journal: " .. (c.journal.vorhanden and (#(c.journal.instances or {}) .. " Instanzen") or "nicht vorhanden"))
            end
        end
    end
    -- Journal-Inhalt einmal pro Sprache auflisten
    local seen = {}
    for _, m in ipairs(meta) do
        local j = m.caps and m.caps.journal
        local loc = tostring(m.caps and m.caps.locale or m.locale)
        if type(j) == "table" and j.vorhanden and not seen[loc] and #(j.instances or {}) > 0 then
            seen[loc] = true
            w()
            w("## Dungeon-Journal (" .. loc .. ", aus `" .. m.file .. "`)")
            for _, inst in ipairs(j.instances) do
                local encs = {}
                for _, e in ipairs(inst.encounters or {}) do
                    encs[#encs + 1] = tostring(e.name) .. " (" .. tostring(e.encounterID) .. ")"
                end
                w("- " .. tostring(inst.name) .. (inst.raid and " [Schlachtzug]" or "")
                    .. " – instanceID " .. tostring(inst.instanceID) .. ", Karte " .. tostring(inst.areaMapID)
                    .. ", Journal " .. tostring(inst.id) .. ": " .. (#encs > 0 and table.concat(encs, ", ") or "keine Bosse"))
            end
        end
    end
end

local ids = {}
for rid in pairs(routes) do ids[#ids + 1] = rid end
for rid in pairs(learned) do if not routes[rid] then ids[#ids + 1] = rid end end
table.sort(ids)

local SHOW = { "type", "text", "hint", "questID", "boss", "optional" }

for _, rid in ipairs(ids) do
    local r = routes[rid]
    local L, O, R, E = learned[rid], obs[rid], runs[rid], edits[rid]
    if L or O or R or E then
        w()
        w("## " .. rid .. (r and (" - " .. r.name) or " (unbekannte Route)"))
        if R then
            w(string.format("- Runs: %d, weitester Schritt: %d%s", R.n, R.maxStep,
                R.timed > 0 and string.format(", Ø Dauer: %d min", R.secs / R.timed / 60) or ""))
        end
        if L then
            w("- **Erkennung (angelernt von " .. L.exporters .. " Export(en)):**")
            w("  - instanceID: " .. top(L.instanceIDs))
            w("  - Zonennamen: " .. top(L.zones))
            w("  - mapID: " .. top(L.mapIDs))
            w("  - Bereiche: " .. top(L.subzones, 8))
        end
        if O and r then
            w("- **Beobachtungen pro Schritt:**")
            local keys = {}
            for k in pairs(O) do keys[#keys + 1] = k end
            table.sort(keys, function(a, b)
                local na, nb = tonumber(a), tonumber(b)
                if na and nb then return na < nb end
                if na or nb then return na ~= nil end
                return tostring(a) < tostring(b)
            end)
            for _, k in ipairs(keys) do
                local d = O[k]
                local st = r.steps[tonumber(k) or -1]
                local label = st and (st.text:sub(1, 50)) or ("neuer Schritt " .. tostring(k))
                local line = string.format("  - #%s %s: %dx", tostring(k), label, d.n)
                if d.n > 0 and d.secs > 0 then line = line .. string.format(", Ø %d s", d.secs / d.n) end
                if next(d.subzones) then line = line .. "; Bereich: " .. top(d.subzones, 2) end
                if next(d.encounters) then line = line .. "; Boss: " .. top(d.encounters, 2) end
                w(line)
            end
        end
        if E and r then
            w("- **Änderungen:**")
            for _, ex in ipairs(E) do
                w("  - aus `" .. ex.file .. "` (Basis-Version " .. tostring(ex.base) .. "):")
                local seen = {}
                for pos, st in ipairs(ex.steps) do
                    local key = st._key
                    local orig = type(key) == "number" and r.steps[key] or nil
                    if orig then
                        seen[key] = true
                        local diffs = {}
                        for _, f in ipairs(SHOW) do
                            if tostring(orig[f]) ~= tostring(st[f]) then
                                diffs[#diffs + 1] = f .. ": \"" .. tostring(orig[f]) .. "\" -> \"" .. tostring(st[f]) .. "\""
                            end
                        end
                        local status = st.verified and "geprüft" or "ungeprüft"
                        if #diffs > 0 then
                            w("    - #" .. key .. " geändert (" .. status .. "): " .. table.concat(diffs, "; "))
                        elseif st.verified and not orig.verified then
                            w("    - #" .. key .. " geprüft" .. (st.seenSubzone and (", Bereich: " .. st.seenSubzone) or ""))
                        end
                    else
                        w("    - NEU an Position " .. pos .. ": [" .. tostring(st.type) .. "] " .. tostring(st.text)
                            .. (st.questID and (" (Quest " .. st.questID .. ")") or ""))
                    end
                end
                for i = 1, #r.steps do
                    if not seen[i] then w("    - #" .. i .. " GELÖSCHT: " .. r.steps[i].text:sub(1, 60)) end
                end
            end
        end
    end
end

io.write(table.concat(out, "\n"), "\n")
