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
    name  = "Stratholme: Lebende Seite",
    short = "Stratholme Lebend",
    level = "58-60",
    match = { instanceID = 329, zoneNames = { "Stratholme" } },
    notes = "Haupttor. Postmeister Malown: 6 Briefkästen öffnen (je 3 Postboten, beim dritten Kasten kommt Malown).",
    steps = {
        { type = "move", text = "Haupttor am Ende der Steinbrücke im Nordwesten der Östlichen Pestländer.", verified = false },
        { type = "move", text = "Briefkästen (für Malown): Königsplatz, Marktreihe, Festgasse, Kreuzfahrerplatz, Ältestenplatz, vor Ezra Grimms Laden.",
          uncertain = "Deutsche Platznamen frei übersetzt.", verified = false },
        { type = "boss", text = "Timmy der Grausame erscheint, wenn alle Gegner auf dem Kreuzfahrerplatz tot sind.", boss = "Timmy der Grausame", verified = false },
        { type = "boss", text = "Postmeister Malown (nach drei geöffneten Briefkästen).", boss = "Postmeister Malown", optional = true, verified = false },
        { type = "move", text = "Durch die Festgasse zur Scharlachroten Bastion.", verified = false },
        { type = "boss", text = "Malor the Zealous in der Bastion.", boss = "Malor the Zealous", verified = false },
        { type = "boss", text = "Cannon Master Willey.", boss = "Cannon Master Willey", verified = false },
        { type = "boss", text = "Archivar Galford.", boss = "Archivar Galford", verified = false },
        { type = "boss", text = "Balnazzar (gibt sich erst als Großkreuzfahrer Dathrohan aus), Endboss.", boss = "Balnazzar", verified = false },
    },
})
