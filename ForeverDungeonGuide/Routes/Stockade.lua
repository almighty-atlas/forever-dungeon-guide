-- Das Verlies (The Stockade)
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://www.method.gg/wow-forever/dungeons/the-stockade
--   https://allthings.how/wow-forever-stormwind-stockade/
--   https://foreverdb.net/dungeon/34-stormwind-stockade
--   https://wowforeverguides.com/dungeons/the-stockade
--   https://wowhandbook.com/zones/dungeons/stockade/
--
-- Stand: Entwurf. Alle Schritte unverifiziert. Quellen uneinig, ob Ost- oder Westflügel zuerst.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "STOCKADE",
    version = 1,
    name  = "Das Verlies",
    short = "Verlies",
    level = "24-32",
    match = { instanceID = 34, zoneNames = { "Das Verlies", "Verlies", "The Stockade" } },
    notes = "Kurzer Gefängnis-Dungeon: ein Hauptgang, dann ein Ost- und ein Westflügel mit Zellen.",
    steps = {
        { id = 1, type = "move", text = "Eingang in Sturmwind im Magierviertel/Kanälen (ca. 50.4, 66.2).", uncertain = "Stadtteil aus Classic-Wissen.", verified = false },
        { id = 2, type = "boss", text = "Targorr der Schreckliche im geraden Hauptgang.", boss = "Targorr der Schreckliche", verified = false },
        { id = 3, type = "boss", text = "Kam Deepfury.", boss = "Kam Deepfury", uncertain = "Genauer Ort in den Quellen nicht beschrieben.", verified = false },
        { id = 4, type = "move", text = "Am Ende des Hauptgangs teilt sich der Weg: zuerst den Ostflügel.",
          uncertain = "Quellen uneinig: Ost- oder Westflügel zuerst.", verified = false },
        { id = 5, type = "boss", text = "Hamhock im Ostflügel.", boss = "Hamhock", verified = false },
        { id = 6, type = "boss", text = "Bazil Thredd am Ende des Ostflügels.", boss = "Bazil Thredd",
          hint = "Betäubt den Tank: Dann greift er den Nächsten auf der Bedrohungsliste an.", verified = false },
        { id = 7, type = "move", text = "Zurück zur Gabelung und in den Westflügel.", verified = false },
        { id = 8, type = "boss", text = "Bruegal Ironknuckle (selten) meist im linken Gang Richtung Dextren.", boss = "Bruegal Ironknuckle", optional = true, verified = false },
        { id = 9, type = "boss", text = "Dextren Ward am Ende des Westflügels.", boss = "Dextren Ward", verified = false },
    },
})
