-- ForeverDungeonGuide - eigenes Minimap-Symbol (ohne Libraries).
-- Linksklick: Fenster ein/aus. Rechtsklick: Optionen. Ziehen: Symbol am Rand verschieben.

local _, ns = ...
local M = {}
ns.Minimap = M

local btn

local function position()
    local angle = math.rad(ns.Setting("minimapAngle") or 225)
    local x, y = math.cos(angle), math.sin(angle)
    local w = (Minimap:GetWidth() or 140) / 2 + 5
    local h = (Minimap:GetHeight() or 140) / 2 + 5
    local shape = ns.Call("GetMinimapShape") or "ROUND"
    if shape == "SQUARE" then
        local dw, dh = math.sqrt(2 * w * w) - 10, math.sqrt(2 * h * h) - 10
        x = math.max(-w, math.min(x * dw, w))
        y = math.max(-h, math.min(y * dh, h))
    else
        x, y = x * w, y * h
    end
    btn:ClearAllPoints()
    btn:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

local function onDragUpdate()
    local mx, my = Minimap:GetCenter()
    local px, py = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale() or 1
    if not (mx and px) then return end
    px, py = px / scale, py / scale
    ns.Setting("minimapAngle", math.deg(math.atan2(py - my, px - mx)) % 360)
    position()
end

function M.Init()
    if btn or type(Minimap) ~= "table" then return end
    btn = CreateFrame("Button", "ForeverDungeonGuideMinimapButton", Minimap)
    btn:SetSize(31, 31)
    btn:SetFrameStrata("MEDIUM")
    btn:SetFrameLevel(8)
    btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    btn:RegisterForDrag("LeftButton")
    btn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local bg = btn:CreateTexture(nil, "BACKGROUND")
    bg:SetSize(20, 20)
    bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    bg:SetPoint("TOPLEFT", 7, -5)
    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetSize(17, 17)
    icon:SetTexture("Interface\\Icons\\INV_Misc_Map_01")
    icon:SetPoint("TOPLEFT", 7, -6)
    local border = btn:CreateTexture(nil, "OVERLAY")
    border:SetSize(53, 53)
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetPoint("TOPLEFT")

    btn:SetScript("OnClick", function(_, mouse)
        if mouse == "RightButton" then
            ns.UI.ShowOptions()
        else
            ns.UI.Toggle()
        end
    end)
    btn:SetScript("OnDragStart", function(self) self:SetScript("OnUpdate", onDragUpdate) end)
    btn:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
    btn:SetScript("OnEnter", function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("Forever Dungeon Guide")
        GameTooltip:AddLine("Linksklick: Fenster ein/aus", 1, 1, 1)
        GameTooltip:AddLine("Rechtsklick: Optionen", 1, 1, 1)
        GameTooltip:AddLine("Ziehen: Symbol verschieben", 1, 1, 1)
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    M.Update()
end

function M.Update()
    if not btn then return end
    if ns.Setting("minimapHide") then
        btn:Hide()
    else
        position()
        btn:Show()
    end
end
