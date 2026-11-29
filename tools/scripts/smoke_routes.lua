-- Validiert alle Routen-Dateien unter ForeverDungeonGuide/Routes/.
-- Aufruf aus dem Repo-Root: lua5.1 tools/scripts/smoke_routes.lua
local dir = "ForeverDungeonGuide/Routes"
local TYPES = { move = true, boss = true, quest = true }
local FACTIONS = { Alliance = true, Horde = true }
local KNOWN = { id = 1, type = 1, text = 1, verified = 1, hint = 1, subzone = 1, boss = 1,
    questID = 1, faction = 1, optional = 1, uncertain = 1, encounterID = 1, quests = 1 }

-- quests: Quest-Hinweise am Schritt { { id = 1048, faction = "Horde", name = "...", note = "..." }, ... }
local function validQuests(v)
    if v == nil then return true end
    if type(v) ~= "table" or #v == 0 then return false end
    for _, q in ipairs(v) do
        if type(q) ~= "table" or type(q.id) ~= "number" or type(q.name) ~= "string" then return false end
        if q.faction ~= nil and not FACTIONS[q.faction] then return false end
        if q.note ~= nil and type(q.note) ~= "string" then return false end
    end
    return true
end

-- subzone: Text (Name aus den Quellen) oder { deDE = "...", enUS = "..." }
local function validSubzone(v)
    if v == nil or (type(v) == "string" and v ~= "") then return true end
    if type(v) ~= "table" then return false end
    for k, name in pairs(v) do
        if type(k) ~= "string" or not k:match("^%a%a%u%u$") or type(name) ~= "string" then return false end
    end
    return true
end

local errors = 0
local function err(file, msg)
    errors = errors + 1
    print("FEHLER " .. file .. ": " .. msg)
end

local p = io.popen('ls "' .. dir .. '"/*.lua 2>/dev/null')
local files = {}
for f in p:lines() do files[#files + 1] = f end
p:close()

local ids = {}
local total = 0
for _, file in ipairs(files) do
    local ns = {}
    local chunk, lerr = loadfile(file)
    if not chunk then
        err(file, lerr)
    else
        local ok, rerr = pcall(chunk, "ForeverDungeonGuide", ns)
        if not ok then err(file, rerr) end
        local routes = ns.Routes or {}
        if #routes ~= 1 then err(file, "erwartet genau 1 Route, gefunden " .. #routes) end
        for _, r in ipairs(routes) do
            if type(r.id) ~= "string" then err(file, "id fehlt") end
            if ids[r.id] then err(file, "doppelte id " .. tostring(r.id)) end
            ids[r.id or "?"] = true
            if type(r.name) ~= "string" then err(file, "name fehlt") end
            if type(r.match) ~= "table" then err(file, "match fehlt") end
            if type(r.steps) ~= "table" or #r.steps == 0 then err(file, "steps fehlen") end
            if type(r.version) ~= "number" or r.version < 1 then err(file, "version fehlt (Zahl >= 1)") end
            local stepIds = {}
            for i, s in ipairs(r.steps or {}) do
                local where = r.id .. " Schritt " .. i
                -- feste Schritt-ID: ganze Zahl > 0, eindeutig, nie neu vergeben (siehe FORMAT.md)
                if type(s.id) ~= "number" or s.id < 1 or s.id ~= math.floor(s.id) then
                    err(file, where .. ": id fehlt (ganze Zahl > 0)")
                elseif stepIds[s.id] then
                    err(file, where .. ": id " .. s.id .. " doppelt")
                end
                stepIds[s.id or -i] = true
                if not validSubzone(s.subzone) then err(file, where .. ": subzone ungueltig") end
                if not validQuests(s.quests) then err(file, where .. ": quests ungueltig") end
                if s.encounterID ~= nil and type(s.encounterID) ~= "number" then err(file, where .. ": encounterID keine Zahl") end
                if not TYPES[s.type] then err(file, where .. ": ungueltiger type " .. tostring(s.type)) end
                if type(s.text) ~= "string" or s.text == "" then err(file, where .. ": text fehlt") end
                if s.verified ~= false and s.verified ~= true then err(file, where .. ": verified fehlt") end
                if s.type == "quest" and type(s.questID) ~= "number" then err(file, where .. ": questID fehlt") end
                if s.faction and not FACTIONS[s.faction] then err(file, where .. ": faction ungueltig") end
                if type(s.text) == "string" and #s.text > 200 then err(file, where .. ": text > 200 Zeichen") end
                for k in pairs(s) do
                    if not KNOWN[k] then err(file, where .. ": unbekanntes Feld " .. tostring(k)) end
                end
                total = total + 1
            end
            print(string.format("%-14s %3d Schritte  %s", r.id or "?", #(r.steps or {}), file))
        end
    end
end

if errors > 0 then
    print(errors .. " Fehler")
    os.exit(1)
end
print("SMOKE OK (" .. #files .. " Routen, " .. total .. " Schritte)")
