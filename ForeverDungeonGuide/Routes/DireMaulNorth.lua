-- Düsterbruch: Nord (Dire Maul North)
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://wowcalc.net/en/forever/guides/dungeons/dire-maul
--   https://wowforevertierlist.com/dungeons/dire-maul
--   https://wowhandbook.com/zones/dungeons/dire-maul/
--   https://expcarry.com/wow-forever-dire-maul-wings-keys-tribute-guide
--
-- Stand: Entwurf. Alle Schritte unverifiziert. Nur die Grundlage des Tribut-Runs ist belegt.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "DM_NORTH",
    name  = "Düsterbruch: Nord",
    short = "Düsterbruch Nord",
    level = "56-60",
    match = { instanceID = 429, zoneNames = { "Düsterbruch", "Dire Maul" } },
    notes = "Gordok-Flügel. Tribut-Run: Wachen leben lassen, dafür gibt es eine bessere Truhe.",
    steps = {
        { type = "move", text = "Nordeingang von Düsterbruch: Tür mit dem Halbmondschlüssel öffnen.", verified = false },
        { type = "move", text = "Gordok-Oger: Sie droppen Gordok-Fesselschlüssel (für Gefangene).",
          uncertain = "Weg und Zwischenbosse nicht beschrieben - im Spiel ergänzen.", verified = false },
        { type = "boss", text = "König Gordok, Endboss. Für den Tribut-Run die anderen Wachen leben lassen.", boss = "König Gordok", verified = false },
    },
})
