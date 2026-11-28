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
    name  = "Das Verlies",
    short = "Verlies",
    level = "24-32",
    match = { instanceID = 34, zoneNames = { "Das Verlies", "Verlies", "The Stockade" } },
    notes = "Kurzer Gefängnis-Dungeon: ein Hauptgang, dann ein Ost- und ein Westflügel mit Zellen.",
    steps = {
        { type = "move", text = "Eingang in Sturmwind im Magierviertel/Kanälen (ca. 50.4, 66.2).", uncertain = "Stadtteil aus Classic-Wissen.", verified = false },
        { type = "boss", text = "Targorr der Schreckliche im geraden Hauptgang.", boss = "Targorr der Schreckliche", verified = false },
        { type = "boss", text = "Kam Deepfury.", boss = "Kam Deepfury", uncertain = "Genauer Ort in den Quellen nicht beschrieben.", verified = false },
        { type = "move", text = "Am Ende des Hauptgangs teilt sich der Weg: zuerst den Ostflügel.",
          uncertain = "Quellen uneinig: Ost- oder Westflügel zuerst.", verified = false },
        { type = "boss", text = "Hamhock im Ostflügel.", boss = "Hamhock", verified = false },
        { type = "boss", text = "Bazil Thredd am Ende des Ostflügels.", boss = "Bazil Thredd",
          hint = "Betäubt den Tank: Dann greift er den Nächsten auf der Bedrohungsliste an.", verified = false },
        { type = "move", text = "Zurück zur Gabelung und in den Westflügel.", verified = false },
        { type = "boss", text = "Bruegal Ironknuckle (selten) meist im linken Gang Richtung Dextren.", boss = "Bruegal Ironknuckle", optional = true, verified = false },
        { type = "boss", text = "Dextren Ward am Ende des Westflügels.", boss = "Dextren Ward", verified = false },
    },
})
