-- Düsterbruch: West (Dire Maul West)
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://wowcalc.net/en/forever/guides/dungeons/dire-maul
--   https://wowforevertierlist.com/dungeons/dire-maul
--   https://wowhandbook.com/zones/dungeons/dire-maul/
--   https://expcarry.com/wow-forever-dire-maul-wings-keys-tribute-guide
--
-- Stand: Entwurf. Alle Schritte unverifiziert. Nur die Hauptbosse sind belegt.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "DM_WEST",
    name  = "Düsterbruch: West",
    short = "Düsterbruch West",
    level = "56-60",
    match = { instanceID = 429, zoneNames = { "Düsterbruch", "Dire Maul" } },
    notes = "Braucht den Halbmondschlüssel (Düsterbruch Ost). Ob Forever den Schlüssel verlangt, ist nicht bestätigt.",
    steps = {
        { type = "move", text = "Westeingang von Düsterbruch: Tür mit dem Halbmondschlüssel öffnen.", verified = false },
        { type = "move", text = "Alle fünf Kristallpylone abschalten: die Elementare daneben töten.",
          uncertain = "Weitere Bosse auf dem Weg nicht beschrieben - im Spiel ergänzen.", verified = false },
        { type = "boss", text = "Immol'thar (gefangener Dämon). Erst angreifbar, wenn alle Pylone aus sind.", boss = "Immol'thar", verified = false },
        { type = "boss", text = "Prinz Tortheldrin, Endboss.", boss = "Prinz Tortheldrin", verified = false },
    },
})
