-- ForeverDungeonGuide - Oberflaeche: Hauptfenster, Bearbeiten-Dialog, Dungeon-Liste, Export.

local _, ns = ...
local UI = {}
ns.UI = UI

local WIDTH = 360
local PAD = 14
local INNER = WIDTH - 2 * PAD

local TYPE_LABEL = { move = "Weg", boss = "Boss", quest = "Quest" }
local TYPE_COLOR = { move = "|cffffffff", boss = "|cffff6060", quest = "|cffffd100" }
local TYPE_ORDER = { "move", "boss", "quest" }

local main, editor, list, export, options

---------------------------------------------------------------------------
-- Optionales Theming (EllesmereUI): jedes Element wird hier vorgemerkt und
-- angepasst, sobald ns.skin gesetzt ist (siehe Theme.lua).
---------------------------------------------------------------------------

local SKIN_FN = {
    shell = "Shell", panel = "Panel", button = "Button", check = "Checkbox",
    edit = "EditBox", close = "CloseButton", scroll = "ScrollBar", font = "Font",
}
local skinQueue = {}

local function applySkinEntry(e)
    local S = ns.skin
    if not S then return end
    local fn = S[SKIN_FN[e.kind]]
    if type(fn) ~= "function" then return end
    if (e.kind == "shell" or e.kind == "panel") and e.w.SetBackdrop then
        pcall(e.w.SetBackdrop, e.w, nil)
    end
    local ok, err = pcall(fn, e.w, unpack(e, 1, e.n))
    if not ok then ns.Diag("Skin-Fehler " .. e.kind .. ": " .. ns.Str(err)) end
end

local function skin(kind, w, ...)
    if not w then return w end
    local e = { kind = kind, w = w, n = select("#", ...), ... }
    skinQueue[#skinQueue + 1] = e
    applySkinEntry(e)
    return w
end

-- Wird von Theme.lua aufgerufen, wenn EllesmereUI den Skin freigibt.
function UI.ApplySkin(S)
    ns.skin = S
    for _, e in ipairs(skinQueue) do applySkinEntry(e) end
    if type(S.OnLooksChanged) == "function" then
        pcall(S.OnLooksChanged, function() UI.Refresh() end)
    end
    UI.Refresh()
end

-- Titelfarbe: EllesmereUI-Akzent, sonst Blizzard-Gold
local function accentColor()
    local S = ns.skin
    if S and type(S.GetAccentColor) == "function" then
        local ok, r, g, b = pcall(S.GetAccentColor)
        if ok and r then return r, g, b end
    end
    return 1, 0.82, 0
end

---------------------------------------------------------------------------
-- Bausteine
---------------------------------------------------------------------------

local function applyBackdrop(f, alpha)
    if not f.SetBackdrop then return end
    f:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 },
    })
    f:SetBackdropColor(0, 0, 0, alpha or 0.85)
    f:SetBackdropBorderColor(0.6, 0.6, 0.6, 1)
end

-- kind: "shell" (eigenes Fenster) oder "panel" (Unterflaeche) fuer das Theming
local function newFrame(name, parent, alpha, kind)
    local tmpl = BackdropTemplateMixin and "BackdropTemplate" or nil
    local f = CreateFrame("Frame", name, parent or UIParent, tmpl)
    applyBackdrop(f, alpha)
    skin(kind or "shell", f)
    return f
end

local function makeMovable(f, onStop)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self)
        if self == main and ns.Setting("locked") then return end
        self:StartMoving()
    end)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        if onStop then onStop(self) end
    end)
end

local function closeOnEscape(name)
    if type(UISpecialFrames) == "table" then table.insert(UISpecialFrames, name) end
end

-- Frame mit Template; fehlt das Template im Client, ohne Template (wird protokolliert).
local function create(ftype, name, parent, template)
    if template then
        local ok, f = pcall(CreateFrame, ftype, name, parent, template)
        if ok and f then return f, true end
        ns.Diag("Template fehlt: " .. template .. " (" .. ns.Str(f) .. ")")
    end
    return CreateFrame(ftype, name, parent), false
end

-- Scrollbereich; ohne UIPanelScrollFrameTemplate wenigstens mit Mausrad.
local function scrollFrame(name, parent)
    local s, templ = create("ScrollFrame", name, parent, "UIPanelScrollFrameTemplate")
    if not templ then
        if s.EnableMouseWheel then s:EnableMouseWheel(true) end
        s:SetScript("OnMouseWheel", function(self, delta)
            local cur = self:GetVerticalScroll() or 0
            local max = self:GetVerticalScrollRange() or 0
            self:SetVerticalScroll(math.max(0, math.min(max, cur - delta * 40)))
        end)
    end
    return s
end

local function button(parent, text, width, onClick)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(width, 22)
    b:SetText(text)
    b:SetScript("OnClick", function(self)
        ns.Safe("Knopf '" .. text .. "'", onClick, self)
    end)
    skin("button", b)
    return b
end

local function setEnabled(b, on)
    if b.SetEnabled then b:SetEnabled(on) elseif on then b:Enable() else b:Disable() end
end

local function checkbox(parent, label, onClick)
    local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    cb:SetSize(22, 22)
    local fs = rawget(cb, "Text") or rawget(cb, "text")
    if type(fs) ~= "table" then
        fs = cb:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        fs:SetPoint("LEFT", cb, "RIGHT", 2, 0)
    end
    fs:SetText(label)
    cb.label = fs
    cb:SetScript("OnClick", function(self)
        ns.Safe("Haken '" .. label .. "'", onClick, self:GetChecked() and true or false)
    end)
    skin("check", cb)
    skin("font", fs)
    return cb
end

local function text(parent, font, width, r, g, b)
    local fs = parent:CreateFontString(nil, "OVERLAY", font)
    fs:SetJustifyH("LEFT")
    fs:SetJustifyV("TOP")
    fs:SetWidth(width or INNER)
    if fs.SetWordWrap then fs:SetWordWrap(true) end
    if r then
        fs:SetTextColor(r, g, b)
        skin("font", fs, r, g, b)
    else
        skin("font", fs)
    end
    return fs
end

-- Mehrzeiliges Eingabefeld mit Rahmen
local function textArea(parent, width, height)
    local box = newFrame(nil, parent, 0.6, "panel")
    box:SetSize(width, height)
    local eb = CreateFrame("EditBox", nil, box)
    eb:SetMultiLine(true)
    eb:SetAutoFocus(false)
    eb:SetFontObject(ChatFontNormal)
    eb:SetWidth(width - 14)
    eb:SetPoint("TOPLEFT", 7, -6)
    eb:SetMaxLetters(400)
    eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    box:EnableMouse(true)
    box:SetScript("OnMouseDown", function() eb:SetFocus() end)
    box.edit = eb
    return box
end

local function trim(s)
    return (string.gsub(s or "", "^%s*(.-)%s*$", "%1"))
end
UI.Trim = trim

---------------------------------------------------------------------------
-- Dungeon-Liste
---------------------------------------------------------------------------

local function countUnverified(route)
    local n = 0
    for _, s in ipairs(ns.GetSteps(route)) do
        if not s.verified then n = n + 1 end
    end
    return n
end

local LIST_COL_W, LIST_ROW_H = 230, 20

local function minLevel(r)
    return tonumber(string.match(r.level or "", "^(%d+)")) or 99
end

-- Routen nach Mindestlevel sortiert (stabil: bei gleichem Level TOC-Reihenfolge)
local function sortedRoutes()
    local t = {}
    for i, r in ipairs(ns.Routes) do t[i] = { r = r, i = i } end
    table.sort(t, function(a, b)
        local la, lb = minLevel(a.r), minLevel(b.r)
        if la ~= lb then return la < lb end
        return a.i < b.i
    end)
    local out = {}
    for i, e in ipairs(t) do out[i] = e.r end
    return out
end

local function buildList()
    list = newFrame("ForeverDungeonGuideList", main, 0.97, "panel")
    list:SetFrameStrata("DIALOG")
    list:SetClampedToScreen(true)
    list.buttons = {}
    local routes = sortedRoutes()
    local rows = math.ceil(#routes / 2)
    for i, r in ipairs(routes) do
        local b = button(list, "", LIST_COL_W, function()
            ns.Select(r.id, true)
            ns.ambiguous = false
            list:Hide()
            UI.Refresh()
        end)
        b:SetHeight(LIST_ROW_H)
        local fs = b.GetFontString and b:GetFontString()
        if type(fs) == "table" and fs.SetFontObject and GameFontHighlightSmall then
            fs:SetFontObject(GameFontHighlightSmall)
        end
        -- spaltenweise fuellen: links die niedrigen Level, rechts die hohen
        local col = (i <= rows) and 0 or 1
        local row = (i <= rows) and (i - 1) or (i - 1 - rows)
        b:SetPoint("TOPLEFT", 8 + col * (LIST_COL_W + 4), -8 - row * (LIST_ROW_H + 2))
        b.route = r
        list.buttons[i] = b
    end
    list:SetSize(2 * LIST_COL_W + 20, rows * (LIST_ROW_H + 2) + 14)
    list:Hide()
end

local function toggleList()
    if not list then buildList() end
    if list:IsShown() then list:Hide() return end
    local current = ns.Current()
    for _, b in ipairs(list.buttons) do
        local r = b.route
        local open = countUnverified(r)
        local color = (r == current) and "|cffffd100" or (open == 0 and "|cff33ff33" or "|cffffffff")
        b:SetText(color .. (r.short or r.name) .. "|r |cff999999" .. (r.level or "") .. "|r")
    end
    list:ClearAllPoints()
    list:SetPoint("TOPLEFT", main.routeBtn, "BOTTOMLEFT", -8, 0)
    list:Show()
end

---------------------------------------------------------------------------
-- Bearbeiten-Dialog
---------------------------------------------------------------------------

local function editorSetType(t)
    editor.stepType = t
    editor.typeBtn:SetText("Typ: " .. TYPE_LABEL[t] .. "  (klicken zum Wechseln)")
    if t == "quest" then editor.questRow:Show() else editor.questRow:Hide() end
end

UI.EditorSetType = function(t) editorSetType(t) end

local function buildEditor()
    editor = newFrame("ForeverDungeonGuideEditor", UIParent, 0.95)
    editor:SetSize(360, 330)
    editor:SetPoint("CENTER")
    editor:SetFrameStrata("DIALOG")
    makeMovable(editor)
    closeOnEscape("ForeverDungeonGuideEditor")

    editor.title = skin("font", editor:CreateFontString(nil, "OVERLAY", "GameFontNormal"))
    editor.title:SetPoint("TOP", 0, -12)

    editor.typeBtn = button(editor, "", 330, function()
        local idx = 1
        for i, t in ipairs(TYPE_ORDER) do if t == editor.stepType then idx = i end end
        editorSetType(TYPE_ORDER[idx % #TYPE_ORDER + 1])
    end)
    editor.typeBtn:SetPoint("TOPLEFT", 15, -34)

    local l1 = text(editor, "GameFontNormalSmall", 330)
    l1:SetPoint("TOPLEFT", 15, -64)
    l1:SetText("Anweisung (kurz: Landmarke, links/rechts, Treppe, Tür):")
    editor.textBox = textArea(editor, 330, 80)
    editor.textBox:SetPoint("TOPLEFT", 15, -78)

    local l2 = text(editor, "GameFontNormalSmall", 330)
    l2:SetPoint("TOPLEFT", 15, -164)
    l2:SetText("Tipp (optional, z. B. Taktik oder Gefahr):")
    editor.hintBox = textArea(editor, 330, 50)
    editor.hintBox:SetPoint("TOPLEFT", 15, -178)

    editor.textBox.edit:SetScript("OnTabPressed", function() editor.hintBox.edit:SetFocus() end)
    editor.hintBox.edit:SetScript("OnTabPressed", function() editor.textBox.edit:SetFocus() end)

    editor.questRow = CreateFrame("Frame", nil, editor)
    editor.questRow:SetSize(330, 24)
    editor.questRow:SetPoint("TOPLEFT", 15, -236)
    local l3 = text(editor.questRow, "GameFontNormalSmall", 70)
    l3:SetPoint("LEFT", 0, 0)
    l3:SetText("Quest-ID:")
    local qtempl
    editor.questBox, qtempl = create("EditBox", nil, editor.questRow, "InputBoxTemplate")
    if not qtempl then
        editor.questBox:SetFontObject(ChatFontNormal)
        if editor.questBox.SetTextInsets then editor.questBox:SetTextInsets(4, 4, 0, 0) end
    end
    editor.questBox:SetSize(80, 20)
    editor.questBox:SetPoint("LEFT", 75, 0)
    editor.questBox:SetAutoFocus(false)
    editor.questBox:SetNumeric(true)
    editor.questBox:SetMaxLetters(7)
    editor.questPick = button(editor.questRow, "Aus Questlog wählen", 150, function() UI.ToggleQuestPicker() end)
    editor.questPick:SetPoint("LEFT", 170, 0)
    skin("edit", editor.questBox)

    editor.verified = checkbox(editor, "geprüft (stimmt so im Spiel)", function() end)
    editor.verified:SetPoint("TOPLEFT", 12, -262)

    editor.error = text(editor, "GameFontRedSmall", 330)
    editor.error:SetPoint("TOPLEFT", 15, -288)

    local save = button(editor, "Speichern", 120, function() UI.SaveEditor() end)
    save:SetPoint("BOTTOMLEFT", 15, 12)
    local cancel = button(editor, "Abbrechen", 120, function() editor:Hide() end)
    cancel:SetPoint("BOTTOMRIGHT", -15, 12)
    editor:Hide()
end

-- mode: "edit" (Schritt i aendern) oder "insert" (neuen Schritt nach i)
function UI.OpenEditor(route, i, mode)
    if not editor then buildEditor() end
    editor.route, editor.index, editor.mode = route, i, mode
    local s = ns.GetSteps(route)[i] or {}
    editor.error:SetText("")
    if mode == "insert" then
        editor.title:SetText("Neuer Schritt nach Schritt " .. (UI.visiblePos or i))
        editorSetType("move")
        editor.textBox.edit:SetText("")
        editor.hintBox.edit:SetText("")
        editor.questBox:SetText("")
        editor.verified:SetChecked(true)
    else
        editor.title:SetText("Schritt " .. (UI.visiblePos or i) .. " ändern")
        editorSetType(s.type or "move")
        editor.textBox.edit:SetText(s.text or "")
        editor.hintBox.edit:SetText(s.hint or "")
        editor.questBox:SetText(s.questID and tostring(s.questID) or "")
        editor.verified:SetChecked(s.verified and true or false)
    end
    editor:Show()
    editor.textBox.edit:SetFocus()
end

-- Liste der Quests im Log; Klick uebernimmt die ID (und den Titel, falls noch kein Text)
local picker
function UI.ToggleQuestPicker()
    if picker and picker:IsShown() then picker:Hide() return end
    if not picker then
        picker = newFrame("ForeverDungeonGuideQuestPicker", editor, 0.97, "panel")
        picker:SetFrameStrata("DIALOG")
        picker.rows = {}
        picker.empty = text(picker, "GameFontHighlightSmall", 260)
        picker.empty:SetPoint("TOPLEFT", 10, -10)
    end
    picker:ClearAllPoints()
    picker:SetPoint("TOPLEFT", editor, "TOPRIGHT", 4, 0)
    local quests = ns.GetQuestLog()
    for _, b in ipairs(picker.rows) do b:Hide() end
    for i, q in ipairs(quests) do
        local b = picker.rows[i]
        if not b then
            b = button(picker, "", 280, function(self)
                editor.questBox:SetText(tostring(self.quest.id))
                if UI.Trim(editor.textBox.edit:GetText()) == "" then
                    editor.textBox.edit:SetText(self.quest.title .. ": ")
                end
                if editor.stepType ~= "quest" then UI.EditorSetType("quest") end
                picker:Hide()
            end)
            b:SetHeight(20)
            b:SetPoint("TOPLEFT", 8, -8 - (i - 1) * 22)
            picker.rows[i] = b
        end
        b.quest = q
        b:SetText(q.title .. "  |cff999999" .. q.id .. "|r")
        b:Show()
    end
    picker.empty:SetText(#quests == 0 and "Keine Quests im Log." or "")
    picker:SetSize(296, math.max(40, #quests * 22 + 14))
    picker:Show()
end

function UI.SaveEditor()
    local fields = {
        type = editor.stepType,
        text = trim(editor.textBox.edit:GetText()),
        hint = trim(editor.hintBox.edit:GetText()),
        verified = editor.verified:GetChecked() and true or false,
    }
    if fields.text == "" then
        editor.error:SetText("Bitte eine Anweisung eintragen.")
        return
    end
    if fields.type == "quest" then
        fields.questID = tonumber(editor.questBox:GetText())
        if not fields.questID then
            editor.error:SetText("Quest-Schritte brauchen eine Quest-ID.")
            return
        end
    end
    if editor.mode == "insert" then
        ns.InsertStep(editor.route, editor.index, fields)
    else
        ns.UpdateStep(editor.route, editor.index, fields)
    end
    editor:Hide()
    UI.Refresh()
end

---------------------------------------------------------------------------
-- Export-Fenster
---------------------------------------------------------------------------

local function buildExport()
    export = newFrame("ForeverDungeonGuideExport", UIParent, 0.95)
    export:SetSize(600, 420)
    export:SetPoint("CENTER")
    export:SetFrameStrata("DIALOG")
    makeMovable(export)
    closeOnEscape("ForeverDungeonGuideExport")

    local title = text(export, "GameFontNormal", 570)
    title:SetPoint("TOPLEFT", 15, -12)
    title:SetText("Export: Strg+A und Strg+C drücken, dann als Datei unter exports/ ablegen oder an den Addon-Betreuer schicken.")

    local scroll = scrollFrame("ForeverDungeonGuideExportScroll", export)
    scroll:SetPoint("TOPLEFT", 15, -34)
    scroll:SetPoint("BOTTOMRIGHT", -34, 44)
    local eb = CreateFrame("EditBox", nil, scroll)
    eb:SetMultiLine(true)
    eb:SetAutoFocus(false)
    eb:SetFontObject(ChatFontNormal)
    eb:SetWidth(540)
    eb:SetScript("OnEscapePressed", function() export:Hide() end)
    scroll:SetScrollChild(eb)
    export.edit = eb
    skin("scroll", rawget(scroll, "ScrollBar") or _G["ForeverDungeonGuideExportScrollScrollBar"])

    local close = button(export, "Schließen", 120, function() export:Hide() end)
    close:SetPoint("BOTTOMRIGHT", -15, 12)
    local reset = button(export, "Meine Änderungen an dieser Route verwerfen", 300, function()
        if StaticPopup_Show then StaticPopup_Show("FDG_RESET_ROUTE", ns.Current().name) end
    end)
    reset:SetPoint("BOTTOMLEFT", 15, 12)
    export:Hide()
end

function UI.ShowExport()
    if not export then buildExport() end
    export.edit:SetText(ns.BuildExport())
    export:Show()
    export.edit:SetFocus()
    export.edit:HighlightText()
end

---------------------------------------------------------------------------
-- Optionen
---------------------------------------------------------------------------

local function refreshOptions()
    if not options then return end
    local theme = ns.Setting("theme") or "standard"
    local installed = ns.ThemeInstalled and ns.ThemeInstalled()
    options.cbMinimap:SetChecked(not ns.Setting("minimapHide"))
    options.cbAuto:SetChecked(ns.Setting("autoFollow") ~= false)
    options.cbCompact:SetChecked(ns.Setting("compactCombat") and true or false)
    options.cbLock:SetChecked(ns.Setting("locked") and true or false)
    options.cbData:SetChecked(ns.Setting("collectData") ~= false)
    options.scaleText:SetText(string.format("Größe: %d %%", (ns.Setting("scale") or 1) * 100 + 0.5))
    options.alphaText:SetText(string.format("Deckkraft: %d %%", (ns.Setting("alpha") or 1) * 100 + 0.5))
    options.cbQuests:SetChecked(ns.Setting("showAllQuests") and true or false)
    options.cbFaction:SetChecked(ns.Setting("showOtherFaction") and true or false)
    options.cbOptional:SetChecked(ns.Setting("hideOptional") and true or false)
    options.cbCheck:SetChecked(ns.Setting("checkMode") and true or false)
    options.cbStandard:SetChecked(theme ~= "ellesmere")
    options.cbEllesmere:SetChecked(theme == "ellesmere")
    setEnabled(options.cbEllesmere, installed and true or false)

    local note
    if not installed then
        note = "EllesmereUI ist nicht installiert."
    elseif theme ~= (ns.activeTheme or "standard") then
        note = "Das neue Design wird nach dem Neuladen der Oberfläche aktiv."
    elseif theme == "ellesmere" and not ns.skin then
        note = "EllesmereUI hat den Skin für dieses Addon nicht freigegeben. "
            .. "In EllesmereUI unter Blizzard Skins+ > Window Skins > Third-Party Addons einschalten."
    end
    options.note:SetText(note or "")
    if theme ~= (ns.activeTheme or "standard") then options.reload:Show() else options.reload:Hide() end
end

local function buildOptions()
    options = newFrame("ForeverDungeonGuideOptions", UIParent, 0.95)
    options:SetSize(360, 524)
    options:SetPoint("CENTER")
    options:SetFrameStrata("DIALOG")
    makeMovable(options)
    closeOnEscape("ForeverDungeonGuideOptions")

    local title = text(options, "GameFontNormal", 290)
    title:SetPoint("TOPLEFT", 15, -12)
    title:SetText("Forever Dungeon Guide - Optionen")

    options.cbAuto = checkbox(options, "Automatisch mitlaufen (bekannte Räume, Bosskills)", function(on)
        ns.Setting("autoFollow", on); UI.Refresh()
    end)
    options.cbAuto:SetPoint("TOPLEFT", 12, -36)
    options.cbMinimap = checkbox(options, "Minimap-Symbol anzeigen", function(on)
        ns.Setting("minimapHide", not on)
        if ns.Minimap then ns.Minimap.Update() end
    end)
    options.cbMinimap:SetPoint("TOPLEFT", 12, -60)
    options.cbQuests = checkbox(options, "Alle Quest-Schritte anzeigen (auch ohne Quest im Log)", function(on)
        ns.Setting("showAllQuests", on); UI.Refresh()
    end)
    options.cbQuests:SetPoint("TOPLEFT", 12, -84)
    options.cbFaction = checkbox(options, "Schritte der anderen Fraktion anzeigen", function(on)
        ns.Setting("showOtherFaction", on); UI.Refresh()
    end)
    options.cbFaction:SetPoint("TOPLEFT", 12, -108)
    options.cbOptional = checkbox(options, "Optionale Bosse und Abstecher ausblenden", function(on)
        ns.Setting("hideOptional", on); UI.Refresh()
    end)
    options.cbOptional:SetPoint("TOPLEFT", 12, -132)
    options.cbCheck = checkbox(options, "Prüfmodus (Knöpfe Stimmt / Ändern / Neu / Löschen)", function(on)
        ns.Setting("checkMode", on); UI.Refresh()
    end)
    options.cbCheck:SetPoint("TOPLEFT", 12, -156)
    options.cbCompact = checkbox(options, "Im Kampf nur die Anweisung zeigen", function(on)
        ns.Setting("compactCombat", on); UI.Refresh()
    end)
    options.cbCompact:SetPoint("TOPLEFT", 12, -180)
    options.cbLock = checkbox(options, "Fenster sperren (nicht verschiebbar)", function(on)
        ns.Setting("locked", on)
    end)
    options.cbLock:SetPoint("TOPLEFT", 12, -204)
    options.cbData = checkbox(options, "Daten zur Verbesserung sammeln (nur lokal, für den Export)", function(on)
        ns.Setting("collectData", on)
    end)
    options.cbData:SetPoint("TOPLEFT", 12, -228)

    local function stepper(label, y, key, minV, maxV, stepV)
        local fs = text(options, "GameFontHighlightSmall", 140)
        fs:SetPoint("TOPLEFT", 18, y - 4)
        local minus = button(options, "-", 26, function()
            ns.Setting(key, math.max(minV, (ns.Setting(key) or 1) - stepV)); UI.ApplyLook(); refreshOptions()
        end)
        minus:SetPoint("TOPLEFT", 160, y)
        local plus = button(options, "+", 26, function()
            ns.Setting(key, math.min(maxV, (ns.Setting(key) or 1) + stepV)); UI.ApplyLook(); refreshOptions()
        end)
        plus:SetPoint("TOPLEFT", 190, y)
        return fs
    end
    options.scaleText = stepper("Größe", -258, "scale", 0.6, 1.6, 0.1)
    options.alphaText = stepper("Deckkraft", -284, "alpha", 0.3, 1.0, 0.1)

    local l = text(options, "GameFontNormalSmall", 290)
    l:SetPoint("TOPLEFT", 15, -320)
    l:SetText("Design:")
    options.cbStandard = checkbox(options, "Standard (Blizzard)", function()
        ns.Setting("theme", "standard"); refreshOptions()
    end)
    options.cbStandard:SetPoint("TOPLEFT", 12, -334)
    options.cbEllesmere = checkbox(options, "EllesmereUI", function()
        ns.Setting("theme", "ellesmere"); refreshOptions()
    end)
    options.cbEllesmere:SetPoint("TOPLEFT", 12, -358)

    options.note = text(options, "GameFontHighlightSmall", 310, 1, 0.6, 0.2)
    options.note:SetPoint("TOPLEFT", 15, -388)

    options.reload = button(options, "Jetzt neu laden", 130, function()
        if ReloadUI then ReloadUI() end
    end)
    options.reload:SetPoint("BOTTOMLEFT", 15, 12)
    local close = button(options, "Schließen", 120, function() options:Hide() end)
    close:SetPoint("BOTTOMRIGHT", -15, 12)
    options:Hide()
end

function UI.ShowOptions()
    if not options then buildOptions() end
    refreshOptions()
    options:Show()
end

---------------------------------------------------------------------------
-- Hauptfenster
---------------------------------------------------------------------------

-- Bausteine fuer andere UI-Dateien (Overview.lua)
UI.W = {
    newFrame = function(...) return newFrame(...) end,
    scrollFrame = function(...) return scrollFrame(...) end,
    button = function(...) return button(...) end,
    checkbox = function(...) return checkbox(...) end,
    text = function(...) return text(...) end,
    skin = function(...) return skin(...) end,
    makeMovable = function(...) return makeMovable(...) end,
    closeOnEscape = function(...) return closeOnEscape(...) end,
    setEnabled = function(...) return setEnabled(...) end,
}
UI.TYPE_LABEL, UI.TYPE_COLOR = TYPE_LABEL, TYPE_COLOR
function UI.Main() return main end

local function savePosition(self)
    local point, _, relPoint, x, y = self:GetPoint()
    ns.CharSetting("pos", { point, relPoint, x, y })
end

local function buildMain()
    main = newFrame("ForeverDungeonGuideFrame", UIParent)
    main:SetSize(WIDTH, 200)
    main:SetFrameStrata("MEDIUM")
    makeMovable(main, savePosition)
    local pos = ns.CharSetting("pos")
    if type(pos) == "table" and pos[1] then
        main:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
    else
        main:SetPoint("RIGHT", UIParent, "RIGHT", -80, 80)
    end

    -- Kopfzeile: Dungeon-Name (klickbar) mit kleinem Pfeil, darunter eine Trennlinie
    local tb = CreateFrame("Button", nil, main)
    tb:SetSize(INNER - 26, 22)
    tb.label = tb:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    tb.label:SetPoint("LEFT", 0, 0)
    tb.label:SetJustifyH("LEFT")
    if tb.label.SetWordWrap then tb.label:SetWordWrap(false) end
    skin("font", tb.label)
    tb.arrow = tb:CreateTexture(nil, "OVERLAY")
    tb.arrow:SetSize(16, 16)
    tb.arrow:SetTexture("Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Up")
    tb:SetScript("OnClick", function() toggleList() end)
    tb:SetScript("OnEnter", function(self)
        self.label:SetAlpha(0.8)
        if GameTooltip then
            local r = ns.Current()
            GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
            GameTooltip:AddLine("Dungeon wechseln")
            if r and r.level then GameTooltip:AddLine("Stufe " .. r.level, 0.7, 0.7, 0.7) end
            if r and r.notes then GameTooltip:AddLine("Vorab: " .. r.notes, 0.95, 0.85, 0.55, true) end
            GameTooltip:Show()
        end
    end)
    tb:SetScript("OnLeave", function(self)
        self.label:SetAlpha(1)
        if GameTooltip then GameTooltip:Hide() end
    end)
    main.routeBtn = tb
    main.divider = main:CreateTexture(nil, "ARTWORK")
    main.divider:SetHeight(1)
    main.divider:SetWidth(INNER)
    if main.divider.SetColorTexture then main.divider:SetColorTexture(1, 1, 1, 0.15) end

    local close = CreateFrame("Button", nil, main, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -2, -2)
    close:SetScript("OnClick", function() UI.Hide() end)
    skin("close", close)

    main.status = text(main, "GameFontHighlightSmall")
    main.ambig = text(main, "GameFontHighlightSmall", nil, 1, 0.6, 0.2)
    -- Fluegel-Auswahl direkt im Fenster, solange unklar ist, welcher Fluegel es ist
    main.wingBtns = {}
    for k = 1, 4 do
        main.wingBtns[k] = button(main, "", 80, function(self)
            if self.routeId then
                ns.Select(self.routeId, true)
                ns.ambiguous = false
                UI.Refresh()
            end
        end)
        main.wingBtns[k]:Hide()
    end
    main.autoNote = text(main, "GameFontHighlightSmall", nil, 0.5, 0.9, 0.5)
    -- Weitermachen oder von vorn? (steht im Fenster statt als Popup beim Betreten)
    main.resumeText = text(main, "GameFontHighlightSmall", nil, 1, 0.82, 0)
    local halfW = (INNER - 6) / 2
    main.resumeYes = button(main, "Weitermachen", halfW, function()
        UI.resume = nil
        UI.Refresh()
    end)
    main.resumeNo = button(main, "Von vorn", halfW, function()
        UI.resume = nil
        ns.Restart(ns.Current())
        UI.Refresh()
    end)
    main.notes = text(main, "GameFontHighlightSmall", nil, 0.95, 0.85, 0.55)
    main.body = text(main, "GameFontHighlight")
    main.hint = text(main, "GameFontHighlightSmall", nil, 0.75, 0.85, 1)
    main.questInfo = text(main, "GameFontHighlightSmall", nil, 1, 0.82, 0)
    main.unsure = text(main, "GameFontHighlightSmall", nil, 1, 0.6, 0.2)
    main.info = text(main, "GameFontDisableSmall")
    main.nextStep = text(main, "GameFontDisableSmall")

    local half = (INNER - 6) / 2
    main.prev = button(main, "< Zurück", half, function()
        ns.Step(ns.Current(), -1); UI.Refresh()
    end)
    main.next = button(main, "Weiter >", half, function()
        ns.Step(ns.Current(), 1); UI.Refresh()
    end)

    local q = (INNER - 9) / 4
    main.ok = button(main, "Stimmt", q, function()
        local r = ns.Current()
        ns.MarkVerified(r, ns.GetIndex(r))
        ns.Step(r, 1)
        UI.Refresh()
    end)
    main.edit = button(main, "Ändern", q, function()
        local r = ns.Current()
        UI.OpenEditor(r, ns.GetIndex(r), "edit")
    end)
    main.add = button(main, "+ Neu", q, function()
        local r = ns.Current()
        UI.OpenEditor(r, ns.GetIndex(r), "insert")
    end)
    main.del = button(main, "Löschen", q, function()
        local r = ns.Current()
        if StaticPopup_Show then
            StaticPopup_Show("FDG_DELETE_STEP", tostring(UI.visiblePos or ns.GetIndex(r)), nil,
                { route = r, index = ns.GetIndex(r) })
        end
    end)

    main.boss = text(main, "GameFontHighlightSmall", INNER - 90, 0.4, 1, 0.4)
    main.jumpBtn = button(main, "Springen", 84, function()
        local r = ns.Current()
        local h = ns.bossHint
        if r and h and h.idx then
            ns.GoTo(r, h.idx, "boss")
            ns.Step(r, 1)
        end
        ns.bossHint = nil
        UI.Refresh()
    end)
    main.progress = text(main, "GameFontDisableSmall", 90)
    main.overBtn = button(main, "Übersicht", 80, function() UI.ToggleOverview() end)
    main.exportBtn = button(main, "Export", 64, function() UI.ShowExport() end)
    main.optBtn = button(main, "Optionen", 80, function() UI.ShowOptions() end)

    main:Hide()
end

local function place(widget, y, x)
    widget:ClearAllPoints()
    widget:SetPoint("TOPLEFT", main, "TOPLEFT", x or PAD, y)
end

-- Text setzen und Hoehe liefern; leere Texte werden ausgeblendet.
local function hideWings()
    for _, b in ipairs(main.wingBtns) do b:Hide() end
end

-- "Kloster: Friedhof" -> "Friedhof"
local function wingLabel(r)
    return string.match(r.short or r.name or "", ":%s*(.+)$") or r.short or r.name or "?"
end

-- Quest-Hinweise am Schritt: nur fuer Quests im Log (oder alle, wenn so eingestellt)
local function questInfo(st)
    if type(st.quests) ~= "table" then return nil end
    local lines = {}
    local me = ns.PlayerFaction()
    for _, q in ipairs(st.quests) do
        local otherFaction = q.faction and me and q.faction ~= me and not ns.Setting("showOtherFaction")
        local inLog = ns.IsOnQuest(q.id)
        if not otherFaction and (inLog or ns.Setting("showAllQuests")) then
            lines[#lines + 1] = "Quest: " .. (q.name or ("#" .. ns.Str(q.id)))
                .. (q.note and (" – " .. q.note) or "") .. (inLog and "" or " (nicht im Log)")
        end
    end
    return #lines > 0 and table.concat(lines, "\n") or nil
end

local function hideResume()
    main.resumeText:SetText("")
    main.resumeText:Hide()
    main.resumeYes:Hide()
    main.resumeNo:Hide()
end

local function setLine(fs, value, y)
    if value == nil or value == "" then
        fs:SetText("")
        fs:Hide()
        return y
    end
    fs:SetText(value)
    fs:Show()
    place(fs, y)
    local h = fs:GetStringHeight() or 12
    if h < 10 then h = 12 end
    return y - h - 6
end

function UI.Refresh()
    if not main or not main:IsShown() then return end
    local route = ns.Current()
    local y = -PAD + 2
    local tb = main.routeBtn
    place(tb, y)
    tb.label:SetText(route and route.name or "Keine Route")
    tb.label:SetTextColor(accentColor())
    local tw = math.min(tb.label:GetStringWidth() or 200, INNER - 46)
    tb.label:SetWidth(tw)
    tb.arrow:ClearAllPoints()
    tb.arrow:SetPoint("LEFT", tb, "LEFT", tw + 2, -1)
    y = y - 26
    place(main.divider, y)
    y = y - 8

    if not route then
        hideResume()
        hideWings()
        setLine(main.autoNote, nil, y)
        y = setLine(main.body, "Keine Routen geladen.", y)
        main:SetHeight(-y + PAD)
        return
    end
    local steps = ns.GetSteps(route)
    local i = ns.FixIndex(route)
    local visible = ns.VisibleList(route)
    local pos = 0
    for k, idx in ipairs(visible) do if idx == i then pos = k end end
    UI.visiblePos = pos
    local s = steps[i]

    if not s or pos == 0 then
        hideResume()
        hideWings()
        y = setLine(main.autoNote, nil, y)
        y = setLine(main.questInfo, nil, y)
        y = setLine(main.status, "Keine sichtbaren Schritte", y)
        y = setLine(main.ambig, nil, y)
        y = setLine(main.notes, nil, y)
        y = setLine(main.body, "Alle Schritte dieser Route sind ausgeblendet (Quests nicht im Log, andere Fraktion oder optional). In den Optionen lassen sie sich wieder einblenden.", y)
        y = setLine(main.hint, nil, y)
        y = setLine(main.unsure, nil, y)
        y = setLine(main.info, nil, y)
        y = setLine(main.nextStep, nil, y)
        s = nil
    else
        local sep = "  |cff666666-|r  "
        local status = (TYPE_COLOR[s.type] or "") .. (TYPE_LABEL[s.type] or "?") .. "|r"
            .. sep .. "|cffaaaaaaSchritt " .. pos .. " von " .. #visible .. "|r"
            .. sep .. (s.verified and "|cff33ff33geprüft|r" or "|cffff9933ungeprüft|r")
            .. (s.optional and (sep .. "|cffaaaaaaoptional|r") or "")
        y = setLine(main.status, status, y)
        -- unklarer Fluegel: Auswahl als Knoepfe (wird am ersten benannten Raum auch von selbst erkannt)
        local wingList = ns.ambiguous and select(3, ns.Detect()) or nil
        if type(wingList) == "table" and #wingList > 1 then
            y = setLine(main.ambig, "Welcher Flügel? Wird auch im ersten benannten Raum von selbst erkannt.", y)
            local n = math.min(#wingList, #main.wingBtns)
            local bw = (INNER - 3 * (n - 1)) / n
            for k, b in ipairs(main.wingBtns) do
                local wr = wingList[k]
                if k <= n and wr then
                    b.routeId = wr.id
                    b:SetText(((wr == route) and "|cffffd100" or "") .. wingLabel(wr))
                    b:SetWidth(bw)
                    place(b, y, PAD + (k - 1) * (bw + 3))
                    b:Show()
                else
                    b:Hide()
                end
            end
            y = y - 26
        else
            y = setLine(main.ambig, nil, y)
            hideWings()
        end

        -- Mitlaufen: kurz anzeigen, warum der Schritt gewechselt hat
        local an = ns.autoNote
        if an and ns.Now() - (an.at or 0) > 20 then ns.autoNote, an = nil, nil end
        y = setLine(main.autoNote, an and an.text or nil, y)

        -- Weitermachen-Abfrage; erledigt sich, sobald man selbst weiter- oder zurueckschaltet
        local rs = UI.resume
        if rs and (rs.id ~= route.id or rs.index ~= i) then UI.resume, rs = nil, nil end
        if rs and not (ns.inCombat and ns.Setting("compactCombat")) then
            y = setLine(main.resumeText, "Letztes Mal warst du bei Schritt " .. rs.pos .. ". Weitermachen oder von vorn?", y)
            place(main.resumeYes, y)
            place(main.resumeNo, y, PAD + (INNER - 6) / 2 + 6)
            main.resumeYes:Show()
            main.resumeNo:Show()
            y = y - 28
        else
            hideResume()
        end

        -- Boss besiegt: Hinweis (kein automatisches Weiterschalten)
        local h = ns.bossHint
        if h and ns.Now() - (h.at or 0) > 300 then ns.bossHint, h = nil, nil end
        local showJump = h and h.idx and h.idx ~= i
        if h then
            local msg = "Boss besiegt: " .. h.name
            if showJump then
                local jpos = 0
                for k, idx in ipairs(visible) do if idx == h.idx then jpos = k end end
                msg = msg .. " (Schritt " .. jpos .. ")"
            elseif h.idx == i then
                msg = msg .. " - weiter zum nächsten Schritt"
            end
            local y0 = y
            y = setLine(main.boss, msg, y)
            if showJump then
                place(main.jumpBtn, y0 + 4, WIDTH - PAD - 84)
                main.jumpBtn:Show()
                if y0 - y < 24 then y = y0 - 24 end
            else
                main.jumpBtn:Hide()
            end
        else
            setLine(main.boss, nil, y)
            main.jumpBtn:Hide()
        end
        if main.next.LockHighlight then
            if h and h.idx == i then main.next:LockHighlight() else main.next:UnlockHighlight() end
        end

        local compact = ns.inCombat and ns.Setting("compactCombat")
        -- Vorab-Hinweise der Route (Schluessel, Vorquests, Bedingungen) beim ersten Schritt
        y = setLine(main.notes, (pos == 1 and route.notes and not compact) and ("Vorab: " .. route.notes) or nil, y)
        y = setLine(main.body, (s.text ~= "" and s.text) or "(kein Text)", y)
        -- beim Boss bleibt der Tipp auch im Kampf stehen: dann ist er die Taktik
        y = setLine(main.hint, ((not compact or s.type == "boss") and s.hint) and ("Tipp: " .. s.hint) or nil, y)
        y = setLine(main.questInfo, (not compact) and questInfo(s) or nil, y)
        y = setLine(main.unsure, (not compact and s.uncertain and not s.verified) and ("Unsicher: " .. s.uncertain) or nil, y)

        local info = {}
        local area = ns.AreaName(s)
        if area then info[#info + 1] = "Bereich: " .. area end
        if s.type == "quest" then
            info[#info + 1] = "Quest " .. ns.Str(s.questID)
                .. (ns.IsOnQuest(s.questID) and " (im Log)" or " (nicht im Log)")
        end
        if s.faction then info[#info + 1] = (s.faction == "Horde" and "Horde" or "Allianz") end
        y = setLine(main.info, (not compact and #info > 0) and table.concat(info, "   ") or nil, y)

        -- Vorschau: was kommt danach? (auch im Kampf, damit man den Pull planen kann)
        local nxt = visible[pos + 1] and steps[visible[pos + 1]]
        local preview
        if nxt then
            preview = "Danach: " .. (TYPE_LABEL[nxt.type] and (TYPE_LABEL[nxt.type] .. " - ") or "")
                .. ns.Utf8Trunc(nxt.text or "", 140)
        end
        y = setLine(main.nextStep, preview, y)
    end
    if not s then
        setLine(main.boss, nil, y)
        main.jumpBtn:Hide()
    end
    local compact = ns.inCombat and ns.Setting("compactCombat")

    y = y - 4
    place(main.prev, y)
    place(main.next, y, PAD + (INNER - 6) / 2 + 6)
    setEnabled(main.prev, pos > 1)
    setEnabled(main.next, pos > 0 and pos < #visible)
    y = y - 26

    local checkMode = ns.Setting("checkMode") and not compact
    local q = (INNER - 9) / 4
    for k, b in ipairs({ main.ok, main.edit, main.add, main.del }) do
        if checkMode then
            place(b, y, PAD + (k - 1) * (q + 3))
            b:Show()
        else
            b:Hide()
        end
    end
    if checkMode then
        setEnabled(main.ok, s ~= nil)
        setEnabled(main.edit, s ~= nil)
        setEnabled(main.del, s ~= nil and #steps > 1)
        y = y - 26
    end

    local footer = { main.progress, main.overBtn, main.exportBtn, main.optBtn }
    if compact then
        for _, w in ipairs(footer) do w:Hide() end
    else
        y = y - 4
        local done = 0
        for _, st in ipairs(steps) do if st.verified then done = done + 1 end end
        main.progress:SetText(done .. "/" .. #steps .. " geprüft")
        place(main.progress, y - 6)
        place(main.overBtn, y, WIDTH - PAD - 232)
        place(main.exportBtn, y, WIDTH - PAD - 148)
        place(main.optBtn, y, WIDTH - PAD - 80)
        for _, w in ipairs(footer) do w:Show() end
        y = y - 22
    end

    main:SetHeight(-y + PAD)
    if UI.RefreshOverview then UI.RefreshOverview() end
end

function UI.ApplyLook()
    if not main then return end
    main:SetScale(ns.Setting("scale") or 1)
    main:SetAlpha(ns.Setting("alpha") or 1)
end

-- Beim Betreten: "Bei Schritt X weitermachen oder von vorn?" (Zeile im Hauptfenster)
function UI.AskResume(route)
    local cur = ns.FixIndex(route)
    local pos = 0
    for k, idx in ipairs(ns.VisibleList(route)) do if idx == cur then pos = k end end
    UI.resume = { id = route.id, index = cur, pos = pos }
    UI.Refresh()
end

function UI.Show()
    if not main then return end
    main:Show()
    ns.CharSetting("shown", true)
    ns.CharSetting("closedIn", false)
    UI.Refresh()
end

function UI.Hide()
    if not main then return end
    main:Hide()
    if list then list:Hide() end
    ns.CharSetting("shown", false)
    -- in dieser Instanz nicht von selbst wieder oeffnen
    ns.CharSetting("closedIn", ns.InstanceKey() or false)
end

function UI.Toggle()
    if not main then return end
    if main:IsShown() then UI.Hide() else UI.Show() end
end

function UI.Init()
    buildMain()

    if type(StaticPopupDialogs) == "table" then
        StaticPopupDialogs["FDG_DELETE_STEP"] = {
            text = "Schritt %s wirklich löschen?",
            button1 = YES or "Ja",
            button2 = NO or "Nein",
            OnAccept = function(_, data)
                if data and data.route then
                    ns.DeleteStep(data.route, data.index)
                    UI.Refresh()
                end
            end,
            timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
        }
        StaticPopupDialogs["FDG_RESET_ROUTE"] = {
            text = "Alle deine Änderungen an '%s' verwerfen? Danach gilt wieder die Version aus dem Addon.",
            button1 = YES or "Ja",
            button2 = NO or "Nein",
            OnAccept = function()
                ns.ResetEdits(ns.Current())
                if export and export:IsShown() then export.edit:SetText(ns.BuildExport()) end
                UI.Refresh()
            end,
            timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
        }
    end

    UI.ApplyLook()
    if ns.Minimap then ns.Minimap.Init() end
    if ns.CharSetting("shown") then UI.Show() end
end
