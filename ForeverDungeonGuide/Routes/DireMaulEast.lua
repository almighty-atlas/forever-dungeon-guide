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
    name  = "Düsterbruch: Ost",
    short = "Düsterbruch Ost",
    level = "54-60",
    match = { instanceID = 429, zoneNames = { "Düsterbruch", "Dire Maul" } },
    notes = "Hier gibt es den Halbmondschlüssel (von Pusillin) für West und Nord.",
    steps = {
        { type = "move", text = "Düsterbruch liegt in Feralas. Den Osteingang nehmen.", uncertain = "Genauer Eingang aus Classic-Wissen.", verified = false },
        { type = "boss", text = "Pusillin (Wichtel) durch die Hallen jagen, bis er stehen bleibt und kämpft. Droppt den Halbmondschlüssel.", boss = "Pusillin", verified = false },
        { type = "boss", text = "Lethtendris.", boss = "Lethtendris", verified = false },
        { type = "boss", text = "Hydrospawn.", boss = "Hydrospawn", verified = false },
        { type = "boss", text = "Zevrim Thornhoof.", boss = "Zevrim Thornhoof", verified = false },
        { type = "boss", text = "Alzzin the Wildshaper, Endboss.", boss = "Alzzin the Wildshaper", verified = false },
    },
})
