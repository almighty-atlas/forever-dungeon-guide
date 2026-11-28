-- ForeverDungeonGuide - optionales EllesmereUI-Design.
-- Nutzt die offizielle Skin-Schnittstelle von EllesmereUI (SKINNING_API.md):
-- EllesmereUI.RegisterSkin(name, fn) ruft fn(S) einmal bei PLAYER_LOGIN auf,
-- sofern der Spieler den Skin fuer dieses Addon in EllesmereUI nicht abgeschaltet hat.

local ADDON_NAME, ns = ...

function ns.ThemeInstalled()
    return type(EllesmereUI) == "table" and type(EllesmereUI.RegisterSkin) == "function"
end

if ns.ThemeInstalled() then
    local ok, err = pcall(EllesmereUI.RegisterSkin, ADDON_NAME, function(S)
        if ns.activeTheme ~= "ellesmere" then return end
        if type(S.IsEnabled) == "function" and not S.IsEnabled() then return end
        if ns.UI then ns.UI.ApplySkin(S) end
        ns.Diag("EllesmereUI-Design aktiv (Stil " .. ns.Str(type(S.GetStyle) == "function" and S.GetStyle()) .. ")")
    end)
    if not ok then ns.Diag("EllesmereUI.RegisterSkin fehlgeschlagen: " .. ns.Str(err)) end
end
