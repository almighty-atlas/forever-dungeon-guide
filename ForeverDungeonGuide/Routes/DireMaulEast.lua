-- Düsterbruch: Ost (Dire Maul East)
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://games.gg/world-of-warcraft/guides/wow-forever-dire-maul-east-guide/
--   https://wowcalc.net/en/forever/guides/dungeons/dire-maul
--   https://wowforevertierlist.com/dungeons/dire-maul
--   https://wowhandbook.com/zones/dungeons/dire-maul/
--   https://mmonster.co/wow-forever/guides/dungeons/dire-maul-east
--
-- Stand: Entwurf. Alle Schritte unverifiziert.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "DM_EAST",
    version = 1,
    name  = "Düsterbruch: Ost",
    short = "Düsterbruch Ost",
    level = "54-60",
    match = { instanceID = 429, zoneNames = { "Düsterbruch", "Dire Maul" } },
    notes = "Hier gibt es den Halbmondschlüssel (von Pusillin) für West und Nord.",
    steps = {
        { id = 1, type = "move", text = "Düsterbruch liegt in Feralas. Den Osteingang nehmen.", uncertain = "Genauer Eingang aus Classic-Wissen.", verified = false },
        { id = 2, type = "boss", text = "Pusillin (Wichtel) durch die Hallen jagen, bis er stehen bleibt und kämpft. Droppt den Halbmondschlüssel.", boss = "Pusillin", verified = false },
        { id = 3, type = "boss", text = "Lethtendris.", boss = "Lethtendris", verified = false },
        { id = 4, type = "boss", text = "Hydrospawn.", boss = "Hydrospawn", verified = false },
        { id = 5, type = "boss", text = "Zevrim Thornhoof.", boss = "Zevrim Thornhoof", verified = false },
        { id = 6, type = "boss", text = "Alzzin the Wildshaper, Endboss.", boss = "Alzzin the Wildshaper", verified = false },
    },
})
