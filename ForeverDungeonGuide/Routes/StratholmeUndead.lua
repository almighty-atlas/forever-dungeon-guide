-- Stratholme: Untote Seite (Service Gate)
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://wow.gg/guides/stratholme-undead
--   https://wowforeverguides.com/dungeons/stratholme
--   https://wowhandbook.com/zones/dungeons/stratholme/
--   https://lfcarry.com/guides/wow-forever-stratholme
--   https://www.zockify.com/forever/dungeons/stratholme/
--
-- Stand: Entwurf. Alle Schritte unverifiziert. Reihenfolge der drei Ziggurats nicht bestätigt.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "STRAT_UD",
    version = 1,
    name  = "Stratholme: Untote Seite",
    short = "Stratholme Untot",
    level = "58-60",
    match = { instanceID = 329, zoneNames = { "Stratholme" } },
    notes = "Dienstbotentor: braucht den Schlüssel zur Stadt (von Magistrat Barthilas).",
    steps = {
        { id = 1, type = "move", text = "Durch das Dienstbotentor hinein (Schlüssel zur Stadt).", verified = false },
        { id = 2, type = "boss", text = "Magistrat Barthilas: droppt den Schlüssel zur Stadt (für spätere Runs).", boss = "Magistrat Barthilas", verified = false },
        { id = 3, type = "boss", text = "Ziggurat 1: Baronin Anastari. Danach im Ziggurat alle Thuzadin-Akolythen töten.", boss = "Baronin Anastari", verified = false },
        { id = 4, type = "boss", text = "Ziggurat 2: Nerub'enkan. Danach im Ziggurat alle Akolythen töten.", boss = "Nerub'enkan", verified = false },
        { id = 5, type = "boss", text = "Ziggurat 3: Maleki der Leichenblasse. Danach im Ziggurat alle Akolythen töten.", boss = "Maleki der Leichenblasse", verified = false },
        { id = 6, type = "boss", text = "Auf dem Schlachtplatz die Monstrositäten töten, dann erscheint Ramstein the Gorger.", boss = "Ramstein the Gorger", verified = false },
        { id = 7, type = "boss", text = "Baron Totenschwur im Schlachthaus, Endboss.", boss = "Baron Totenschwur", verified = false },
    },
})
