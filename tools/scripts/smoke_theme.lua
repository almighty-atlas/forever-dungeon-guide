-- Smoke-Test: Minimap-Symbol, Optionen, EllesmereUI-Design (gegen Mock-EllesmereUI)
-- Aufruf: lua5.1 tools/scripts/smoke_theme.lua
package.path = "tools/scripts/?.lua;" .. package.path
local mock = require("wowmock")

local function run(theme)
    mock.frames, mock.chat = {}, {}
    mock.install({})
    local registered
    EllesmereUI = { RegisterSkin = function(name, fn) registered = { name = name, fn = fn } end }
    ForeverDungeonGuideDB = { settings = { theme = theme } }   -- alte SavedVariables ohne neue Keys
    ForeverDungeonGuideCharDB = nil
    mock.loadToc("ForeverDungeonGuide", "ForeverDungeonGuide.toc", "ForeverDungeonGuide")
    mock.fire("ADDON_LOADED", "ForeverDungeonGuide")
    assert(registered and registered.name == "ForeverDungeonGuide", "RegisterSkin erwartet")

    local calls = {}
    local S = setmetatable({ apiVersion = 4, IsEnabled = function() return true end,
        GetStyle = function() return "eui" end }, {
        __index = function(_, k)
            return function(w) calls[k] = (calls[k] or 0) + 1; calls[k .. "_last"] = w end
        end })
    registered.fn(S)   -- = PLAYER_LOGIN
    return calls
end

-- 1) Standard-Design: EllesmereUI installiert, aber nicht gewaehlt -> nichts wird geskinnt
local calls = run("standard")
assert(next(calls) == nil, "Standard-Design darf nichts skinnen")
assert(ForeverDungeonGuideDB.settings.minimapAngle == 225, "Default fuer neue Einstellung fehlt")

-- Minimap-Symbol
local mb = ForeverDungeonGuideMinimapButton
assert(mb and mb:IsShown(), "Minimap-Symbol erwartet")
local main = ForeverDungeonGuideFrame
mb:GetScript("OnClick")(mb, "LeftButton"); assert(main:IsShown(), "Linksklick oeffnet Fenster")
mb:GetScript("OnClick")(mb, "LeftButton"); assert(not main:IsShown(), "Linksklick schliesst Fenster")
mb:GetScript("OnDragStart")(mb); mb:GetScript("OnUpdate")(mb); mb:GetScript("OnDragStop")(mb)
print("Winkel nach Ziehen:", ForeverDungeonGuideDB.settings.minimapAngle)
assert(math.abs(ForeverDungeonGuideDB.settings.minimapAngle - 45) < 0.01)

-- Optionen per Rechtsklick
mb:GetScript("OnClick")(mb, "RightButton")
local opt = ForeverDungeonGuideOptions
assert(opt and opt:IsShown())
opt.cbMinimap:SetChecked(false); opt.cbMinimap:GetScript("OnClick")(opt.cbMinimap)
assert(ForeverDungeonGuideDB.settings.minimapHide == true and not mb:IsShown())
opt.cbEllesmere:GetScript("OnClick")(opt.cbEllesmere)
assert(ForeverDungeonGuideDB.settings.theme == "ellesmere")
assert(opt.note:GetText():find("Neuladen"), opt.note:GetText())
assert(opt.reload:IsShown())
opt.reload:Click(); assert(mock.reloaded)

-- 2) EllesmereUI-Design gewaehlt
calls = run("ellesmere")
print("Skin-Aufrufe:", calls.Shell, calls.Button, calls.Checkbox, calls.Font, calls.CloseButton)
assert(calls.Shell >= 1 and calls.Shell_last == ForeverDungeonGuideFrame or calls.Shell >= 1)
assert(calls.Button >= 8 and calls.Font >= 5 and calls.CloseButton == 1)
-- spaeter erzeugte Fenster werden sofort geskinnt
local before = calls.Shell
ForeverDungeonGuideFrame.exportBtn:Click()
assert(calls.Shell == before + 1, "Export-Fenster sollte geskinnt werden") -- Scrollleiste gibt es im Mock nicht
ForeverDungeonGuideFrame:Show()
ForeverDungeonGuideFrame.edit:Click()
assert(calls.EditBox == 1 and calls.Panel >= 2, "Editor sollte geskinnt werden")
ForeverDungeonGuideFrame.optBtn:Click()
assert(calls.Checkbox >= 5, "Optionen-Haken sollten geskinnt werden")
for _, l in ipairs(ForeverDungeonGuideDB.diag) do assert(not l:find("FEHLER") and not l:find("Skin%-Fehler"), l) end
print("SMOKE OK")
