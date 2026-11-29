-- Minimaler WoW-API-Mock fuer Smoke-Tests ausserhalb des Spiels (Lua 5.1).
-- Ersetzt KEINEN Test im Spiel: es wird nur geprueft, dass der Code ohne
-- Laufzeitfehler durchlaeuft. Aufruf siehe tools/scripts/smoketest.sh

local M = {}
M.frames = {}
M.chat = {}
M.secrets = setmetatable({}, { __mode = "k" })

-- Nachbildung eines "secret value" (12.x): Index, Aufruf, Verkettung und Laenge werfen
-- einen Fehler. Vergleiche/Bool-Tests lassen sich in Lua 5.1 nicht abfangen.
function M.secret()
    local p = newproxy(true)
    local mt = getmetatable(p)
    local function boom() error("attempt to use a secret value", 2) end
    mt.__index, mt.__newindex, mt.__call, mt.__concat, mt.__len = boom, boom, boom, boom, boom
    mt.__tostring = function() return "SECRET" end
    M.secrets[p] = true
    return p
end

local function noop() end

local FrameMT = {}
FrameMT.__index = function(t, k)
    local v = rawget(FrameMT, k)
    if v then return v end
    return noop
end
function FrameMT:SetScript(name, fn) self.scripts[name] = fn end
function FrameMT:GetScript(name) return self.scripts[name] end
function FrameMT:RegisterEvent(ev)
    if ev == "UNKNOWN_TEST_EVENT" then error("Attempt to register unknown event") end
    self.events[ev] = true
end
function FrameMT:UnregisterEvent(ev) self.events[ev] = nil end
function FrameMT:CreateFontString() return M.newFrame() end
function FrameMT:CreateTexture() return M.newFrame() end
function FrameMT:SetText(t) self.text = t end
function FrameMT:GetText() return self.text or "" end
function FrameMT:IsShown() return self.shown ~= false end
function FrameMT:Show() self.shown = true end
function FrameMT:Hide() self.shown = false end
function FrameMT:SetShown(v) self.shown = not not v end
function FrameMT:GetChecked() return self.checked end
function FrameMT:SetChecked(v) self.checked = v end
function FrameMT:GetPoint() return "CENTER", nil, "CENTER", 0, 0 end
function FrameMT:GetNumPoints() return 1 end
function FrameMT:GetStringHeight() return 12 end
function FrameMT:GetWidth() return 300 end
function FrameMT:GetHeight() return 100 end
function FrameMT:GetName() return self.name end
function FrameMT:GetCenter() return 500, 400 end
function FrameMT:GetEffectiveScale() return 1 end
function FrameMT:Click()
    local fn = self.scripts.OnClick
    if fn then fn(self, "LeftButton") end
end

function M.newFrame(name)
    local f = setmetatable({ scripts = {}, events = {}, name = name }, FrameMT)
    M.frames[#M.frames + 1] = f
    if name then _G[name] = f end
    return f
end

function M.fire(event, ...)
    for _, f in ipairs(M.frames) do
        if f.events[event] and f.scripts.OnEvent then
            f.scripts.OnEvent(f, event, ...)
        end
    end
end

function M.install(state)
    state = state or {}
    _G.CreateFrame = function(_, name, _, template)
        if template and state.missingTemplates and state.missingTemplates[template] then
            error('Couldn\'t find inherited node "' .. template .. '"')
        end
        return M.newFrame(name)
    end
    _G.issecretvalue = function(v) return M.secrets[v] == true end
    _G.C_ChatInfo = { InChatMessagingLockdown = function() return state.chatLockdown and true or false end }
    _G.UnitFactionGroup = function() return state.faction or "Horde", state.faction or "Horde" end
    _G.UIParent = M.newFrame("UIParent")
    _G.Minimap = M.newFrame("Minimap")
    _G.GetCursorPosition = function() return 600, 500 end
    _G.UISpecialFrames = {}
    _G.ReloadUI = function() M.reloaded = true end
    _G.DEFAULT_CHAT_FRAME = { AddMessage = function(_, msg) M.chat[#M.chat + 1] = msg end }
    _G.ChatFontNormal = {}
    _G.GameFontNormal = {}
    _G.BackdropTemplateMixin = {}
    _G.SlashCmdList = {}
    _G.C_Timer = { After = function(_, fn) fn() end }
    _G.strsplit = function(sep, s)
        local out = {}
        for part in string.gmatch(s, "([^" .. sep .. "]+)") do out[#out + 1] = part end
        return unpack(out)
    end
    _G.strtrim = function(s) return (string.gsub(s, "^%s*(.-)%s*$", "%1")) end
    _G.date = os.date
    _G.time = os.time
    _G.GetBuildInfo = function() return "1.60.1", "99999", "Nov 1 2026", 16001 end
    _G.IsInInstance = function()
        if state.outside then return false, "none" end
        return true, "party"
    end
    _G.GetZoneText = function() return state.zone or "Scharlachrotes Kloster" end
    _G.GetRealZoneText = _G.GetZoneText
    _G.GetSubZoneText = function() return state.subzone or "" end
    _G.GetMinimapZoneText = function() return state.subzone or "Waffenkammer" end
    _G.GetInstanceInfo = function()
        return state.instanceName or "Scharlachrotes Kloster", "party", 1, "Normal", 5, 0, false,
            state.instanceID or 189, 5, nil
    end
    _G.UnitExists = function(u) return u == "player" end
    _G.UnitGUID = function() return "Creature-0-1-189-1-3975-0000ABCD" end
    _G.UnitName = function() return "Herod" end
    _G.UnitPosition = function() return nil end
    _G.GetPlayerFacing = function() return nil end
    if state.journal then
        local J = state.journal
        local tier = 1
        _G.EJ_GetNumTiers = function() return 1 end
        _G.EJ_GetCurrentTier = function() return tier end
        _G.EJ_SelectTier = function(t) tier = t end
        _G.EJ_GetInstanceByIndex = function(i, raid)
            local inst = (not raid) and J[i]
            if inst then return inst.id, inst.name end
        end
        _G.EJ_GetInstanceInfo = function(id)
            for _, inst in ipairs(J) do
                if inst.id == id then return inst.name, "", 0, 0, 0, 0, inst.areaMapID, "", false, inst.instanceID end
            end
        end
        _G.EJ_GetEncounterInfoByIndex = function(j, id)
            for _, inst in ipairs(J) do
                if inst.id == id and inst.encounters[j] then
                    local e = inst.encounters[j]
                    return e[1], "Beschreibung", e[2], 0, "", id, e[3], inst.instanceID
                end
            end
        end
    end
    _G.C_Map = {
        GetBestMapForUnit = function()
            if state.noMap then return nil end   -- Forever: im Kloster gibt es keine Karten-ID
            return state.mapID or 435
        end,
        GetMapInfo = function(id) return { name = "Waffenkammer", mapType = 4, parentMapID = 0, mapID = id } end,
        GetPlayerMapPosition = function() return nil end,
        GetMapGroupID = function() return nil end,
    }
    _G.C_QuestLog = {
        IsOnQuest = function(id) return state.quests and state.quests[id] or false end,
        GetLogIndexForQuestID = function(id) return state.quests and state.quests[id] and 1 or nil end,
        GetNumQuestLogEntries = function() return 1, 1 end,
        GetInfo = function() return { questID = 1048, title = "In das Scharlachrote Kloster", level = 42, isHeader = false } end,
        IsQuestFlaggedCompleted = function() return false end,
        GetTitleForQuestID = function() return "Testquest" end,
    }
    _G.CombatLogGetCurrentEventInfo = function()
        return 0, "UNIT_DIED", false, "", "", 0, 0, "Creature-0-1-189-1-3975-0000ABCD", "Herod", 0, 0
    end
    _G.UnitAffectingCombat = function() return false end
    _G.InCombatLockdown = function() return false end
    _G.UnitName = function(u) if u == "player" then return "Testchar" end return "Herod" end
    _G.GetRealmName = function() return "Testrealm" end
    _G.GameTooltip = M.newFrame("GameTooltip")
    _G.StaticPopupDialogs = {}
    _G.StaticPopup_Show = noop
    _G.PlaySound = noop
    _G.SOUNDKIT = {}
    _G.wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
    _G.tinsert = table.insert
    _G.tremove = table.remove
end

-- Laedt eine Addon-Datei mit (addonName, namespace) als Vararg, wie WoW es tut.
function M.loadAddonFile(path, addonName, ns)
    local chunk, err = loadfile(path)
    if not chunk then error(err) end
    chunk(addonName, ns)
end

-- Liest eine .toc und laedt alle aufgefuehrten Lua-Dateien.
function M.loadToc(dir, tocName, addonName)
    local ns = {}
    for line in io.lines(dir .. "/" .. tocName) do
        line = string.gsub(line, "\r", "")
        if line ~= "" and not string.find(line, "^##") and not string.find(line, "^#") then
            local file = string.gsub(line, "\\", "/")
            M.loadAddonFile(dir .. "/" .. file, addonName, ns)
        end
    end
    return ns
end

return M
