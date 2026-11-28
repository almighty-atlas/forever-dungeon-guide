-- Blackmaw Hold (neu in WoW Forever, Azshara)
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://www.warcrafttavern.com/forever/guides/blackmaw-hold/
--   https://www.wow-pro.com/blackmaw-hold-guide-wow-forever/
--   https://mobalytics.gg/wow-forever/dungeons/blackmaw-hold-complete-dungeon-guide-uncas
--   https://wow.gg/guides/blackmaw-hold
--   https://forevertalents.org/dungeons/blackmaw-hold/
--   https://conquestcapped.com/guides/wow-forever/wow-forever-blackmaw-hold-guide/
--
-- Neuer Forever-Dungeon. Deutscher Name unbekannt -> englisch.
-- Stand: Entwurf. Alle Schritte unverifiziert.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "BLACKMAW",
    name  = "Blackmaw Hold",
    level = "55-60",
    match = { zoneNames = { "Blackmaw Hold" } },
    notes = "Kein Schlüssel nötig. Abkürzung: Vom Vorsprung direkt am Anfang der Festung hinunterspringen, landet nahe dem Behemoth.",
    steps = {
        { type = "move", text = "Eingang: Furbolg-Tunnel im Norden von Azshara, westlich von Holzschlundfeste (ca. 38-39, 32-33). Beide Fraktionen gleich.", verified = false },
        { type = "boss", text = "Im Hain: Festering Grotto zu Withermaw.", boss = "Withermaw", uncertain = "Genauer Ort uneinig.", verified = false },
        { type = "boss", text = "Bonesnout the Unbroken im nahen Dickicht. Zuerst seine Ritualisten töten.", boss = "Bonesnout the Unbroken", verified = false },
        { type = "boss", text = "Impaan the Imprisoner: den Hügel hinauf Richtung Defiled Peak.", boss = "Impaan the Imprisoner", verified = false },
        { type = "move", text = "Hinüber in die untere Festung.", verified = false },
        { type = "boss", text = "Elder Shaman Bloodmane.", boss = "Elder Shaman Bloodmane", verified = false },
        { type = "boss", text = "Unbound Spirit (Ereignis): Ein Furbolg im Raum startet den Kampf.", boss = "Unbound Spirit",
          uncertain = "Ein Guide nennt Elder Bramblesnap als Auslöser.", verified = false },
        { type = "boss", text = "Blackmaw Behemoth und Clawbert zusammen im selben Raum.", boss = "Behemoth & Clawbert", verified = false },
        { type = "boss", text = "Im Raum der beiden hinunterspringen: Varrox Bleakhoof, Endboss.", boss = "Varrox Bleakhoof", verified = false },
    },
})
