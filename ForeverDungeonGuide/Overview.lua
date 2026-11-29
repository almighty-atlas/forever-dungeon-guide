-- ForeverDungeonGuide - Schrittübersicht: alle Schritte der Route als Liste.
-- Klick auf eine Zeile springt zu diesem Schritt. Dazu "Von vorn" und "In Gruppe posten".

local _, ns = ...
local UI = ns.UI

local W = 380
local ROW_H = 18
local overview

local function build()
    local Wd = UI.W
    overview = Wd.newFrame("ForeverDungeonGuideOverview", UIParent, 0.95)
    overview:SetSize(W, 440)
    overview:SetFrameStrata("MEDIUM")
    Wd.makeMovable(overview)
    Wd.closeOnEscape("ForeverDungeonGuideOverview")

    overview.title = Wd.text(overview, "GameFontNormal", W - 60)
    overview.title:SetPoint("TOPLEFT", 14, -12)
    local close = CreateFrame("Button", nil, overview, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -2, -2)
    Wd.skin("close", close)

    local restart = Wd.button(overview, "Von vorn", 80, function()
        ns.Restart(ns.Current())
        UI.Refresh()
    end)
    restart:SetPoint("TOPLEFT", 14, -32)
    local post = Wd.button(overview, "In Gruppe posten", 130, function() ns.PostStep() end)
    post:SetPoint("TOPLEFT", 98, -32)
    -- falsch angelernte Erkennung (z. B. falscher Klosterfluegel) zuruecksetzen
    local forget = Wd.button(overview, "Erkennung vergessen", 140, function()
        local r = ns.Current()
        if r and ns.Data then
            ns.Data.Forget(r)
            if ns.Chat then ns.Chat("Angelernte Erkennung für " .. (r.short or r.name) .. " gelöscht.") end
        end
    end)
    forget:SetPoint("TOPLEFT", 232, -32)

    -- Vorab-Hinweise der Route (Schluessel, Vorquests); Liste beginnt darunter
    overview.notes = Wd.text(overview, "GameFontHighlightSmall", W - 30, 0.95, 0.85, 0.55)
    overview.notes:SetPoint("TOPLEFT", 14, -60)

    local scroll = Wd.scrollFrame("ForeverDungeonGuideOverviewScroll", overview)
    scroll:SetPoint("TOPLEFT", 12, -62)
    scroll:SetPoint("BOTTOMRIGHT", -32, 12)
    overview.scroll = scroll
    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(W - 50, 10)
    scroll:SetScrollChild(child)
    Wd.skin("scroll", rawget(scroll, "ScrollBar") or _G["ForeverDungeonGuideOverviewScrollScrollBar"])
    overview.child = child
    overview.rows = {}
    overview:Hide()
end

local function row(i)
    local r = overview.rows[i]
    if r then return r end
    r = CreateFrame("Button", nil, overview.child)
    r:SetSize(W - 50, ROW_H)
    r:SetPoint("TOPLEFT", 0, -(i - 1) * ROW_H)
    r.label = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    r.label:SetPoint("LEFT", 2, 0)
    r.label:SetWidth(W - 56)
    r.label:SetJustifyH("LEFT")
    if r.label.SetWordWrap then r.label:SetWordWrap(false) end
    UI.W.skin("font", r.label)
    r:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    -- voller Text als Tooltip (die Zeile selbst ist abgeschnitten)
    r:SetScript("OnEnter", function(self)
        local route = ns.Current()
        local st = route and self.index and ns.GetSteps(route)[self.index]
        if not st or not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(st.text or "", 1, 1, 1, true)
        if st.hint then GameTooltip:AddLine("Tipp: " .. st.hint, 0.75, 0.85, 1, true) end
        if st.uncertain and not st.verified then GameTooltip:AddLine("Unsicher: " .. st.uncertain, 1, 0.6, 0.2, true) end
        local why = ns.HiddenReason(st)
        if why then GameTooltip:AddLine("Ausgeblendet: " .. why, 0.6, 0.6, 0.6) end
        GameTooltip:Show()
    end)
    r:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    r:SetScript("OnClick", function(self)
        local route = ns.Current()
        if route and self.index then
            ns.GoTo(route, self.index, "liste")
            UI.Refresh()
        end
    end)
    overview.rows[i] = r
    return r
end

function UI.RefreshOverview()
    if not overview or not overview:IsShown() then return end
    local route = ns.Current()
    if not route then return end
    overview.title:SetText((route.short or route.name) .. " - Schritte")
    local top = -62
    if route.notes then
        overview.notes:SetText("Vorab: " .. route.notes)
        overview.notes:Show()
        local h = overview.notes:GetStringHeight() or 12
        if h < 10 then h = 12 end
        top = -60 - h - 6
    else
        overview.notes:SetText("")
        overview.notes:Hide()
    end
    overview.scroll:ClearAllPoints()
    overview.scroll:SetPoint("TOPLEFT", 12, top)
    overview.scroll:SetPoint("BOTTOMRIGHT", -32, 12)
    local steps = ns.GetSteps(route)
    local cur = ns.GetIndex(route)
    local visibleNo = 0
    for i, st in ipairs(steps) do
        local r = row(i)
        local why = ns.HiddenReason(st)
        local visible = why == nil
        local no
        if visible then
            visibleNo = visibleNo + 1
            no = tostring(visibleNo) .. "."
        else
            no = "-"
        end
        local color
        if i == cur then
            color = "|cffffd100"
        elseif not visible then
            color = "|cff777777"
        elseif st.verified then
            color = "|cff66dd66"
        else
            color = "|cffffffff"
        end
        local tag = (UI.TYPE_COLOR[st.type] or "") .. (UI.TYPE_LABEL[st.type] or "?") .. "|r"
        local suffix = (not visible) and ("  |cff777777(" .. why .. ")|r") or ""
        r.label:SetText(no .. " " .. tag .. "  " .. color .. (st.text or "") .. "|r" .. suffix)
        r.index = i
        r:Show()
    end
    for i = #steps + 1, #overview.rows do overview.rows[i]:Hide() end
    overview.child:SetHeight(math.max(10, #steps * ROW_H))
end

function UI.ToggleOverview()
    if not overview then build() end
    if overview:IsShown() then
        overview:Hide()
        return
    end
    local main = UI.Main()
    overview:ClearAllPoints()
    if main and main:IsShown() then
        overview:SetPoint("TOPRIGHT", main, "TOPLEFT", -4, 0)
    else
        overview:SetPoint("CENTER")
    end
    overview:Show()
    UI.RefreshOverview()
end
