-- Stratholme: Lebende Seite (Main Gate)
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://wowforever.be/guides/dungeons/stratholme-living/guide/
--   https://wowf.io/en/dungeons/stratholme-main-gate/guide
--   https://wowforeverguides.com/dungeons/stratholme
--   https://wowhandbook.com/zones/dungeons/stratholme/
--   https://lfcarry.com/guides/wow-forever-stratholme
--
-- Stand: Entwurf. Alle Schritte unverifiziert.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "STRAT_LIVE",
    version = 1,
    name  = "Stratholme: Lebende Seite",
    short = "Stratholme Lebend",
    level = "58-60",
    match = { instanceID = 329, zoneNames = { "Stratholme" } },
    notes = "Haupttor. Postmeister Malown: 6 Briefkästen öffnen (je 3 Postboten, beim dritten Kasten kommt Malown).",
    steps = {
        { id = 1, type = "move", text = "Haupttor am Ende der Steinbrücke im Nordwesten der Östlichen Pestländer.", verified = false },
        { id = 2, type = "move", text = "Briefkästen (für Malown): Königsplatz, Marktreihe, Festgasse, Kreuzfahrerplatz, Ältestenplatz, vor Ezra Grimms Laden.",
          uncertain = "Deutsche Platznamen frei übersetzt.", verified = false },
        { id = 3, type = "boss", text = "Timmy der Grausame erscheint, wenn alle Gegner auf dem Kreuzfahrerplatz tot sind.", boss = "Timmy der Grausame", verified = false },
        { id = 4, type = "boss", text = "Postmeister Malown (nach drei geöffneten Briefkästen).", boss = "Postmeister Malown", optional = true, verified = false },
        { id = 5, type = "move", text = "Durch die Festgasse zur Scharlachroten Bastion.", verified = false },
        { id = 6, type = "boss", text = "Malor the Zealous in der Bastion.", boss = "Malor the Zealous", verified = false },
        { id = 7, type = "boss", text = "Cannon Master Willey.", boss = "Cannon Master Willey", verified = false },
        { id = 8, type = "boss", text = "Archivar Galford.", boss = "Archivar Galford", verified = false },
        { id = 9, type = "boss", text = "Balnazzar (gibt sich erst als Großkreuzfahrer Dathrohan aus), Endboss.", boss = "Balnazzar", verified = false },
    },
})
