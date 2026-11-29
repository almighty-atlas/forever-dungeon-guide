-- The Shaper's Terrace (neu in WoW Forever, Krater von Un'Goro)
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://www.wowhead.com/forever/guide/the-shapers-terrace-dungeon-overview-location-rewards
--   https://www.warcrafttavern.com/forever/guides/shapers-terrace/
--   https://www.wow-pro.com/shapers-terrace-guide-wow-forever/
--   https://forg.gg/en/forever/dungeons/shapers-terrace
--   https://wowforeverguides.com/dungeons/the-shapers-terrace
--
-- Neuer Forever-Dungeon. Anzahl der Pflichtbosse uneinig (4, 5 oder 10).
-- Deutscher Name unbekannt -> englisch.
-- Stand: Entwurf. Alle Schritte unverifiziert.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "SHAPERS_TERRACE",
    version = 1,
    name  = "The Shaper's Terrace",
    short = "Shaper's Terrace",
    level = "58-60",
    match = { zoneNames = { "The Shaper's Terrace", "Shaper's Terrace" } },
    notes = "Jeder Raptor-Boss wird an einem Pult mit Machtkristallen beschworen: je 15 rote, blaue, grüne und gelbe mitbringen. Erst alle versammeln, dann einwerfen.",
    steps = {
        { id = 1, type = "move", text = "Eingang auf dem nördlichen Hügel des Kraters von Un'Goro über Marshals Zuflucht (ca. 48.1, 6.1).", verified = false },
        { id = 2, type = "boss", text = "Cinder (Südwesten): Pult auf dem Hügel direkt südlich des Wasserfalls.", boss = "Cinder", verified = false },
        { id = 3, type = "boss", text = "Snowtalon (Westen): Pult in der Höhle hinter dem Wasserfall am Path of the Shaper.", boss = "Snowtalon", verified = false },
        { id = 4, type = "boss", text = "Bolt (Mitte): Pult südlich der Teergruben, gelbe Kristalle.", boss = "Bolt", verified = false },
        { id = 5, type = "boss", text = "Vitrix (Norden).", boss = "Vitrix", verified = false },
        { id = 6, type = "boss", text = "Nanaya, Endboss.", boss = "Nanaya",
          uncertain = "Ort nicht beschrieben. Ein Guide nennt fünf weitere optionale Elite-Bosse.", verified = false },
    },
})
