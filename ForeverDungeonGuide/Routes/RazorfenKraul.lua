-- Kral der Klingenhauer (Razorfen Kraul)
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://www.method.gg/wow-forever/dungeons/razorfen-kraul
--   https://wowforever.be/guides/dungeons/razorfen-kraul/guide/
--   https://wowf.io/en/dungeons/razorfen-kraul/guide
--   https://wow.gg/guides/razorfen-kraul
--   https://wowhandbook.com/zones/dungeons/razorfen-kraul/
--   https://www.wow-pro.com/24-29-james-razorfen-kraul-guide/
--
-- Stand: Entwurf. Alle Schritte unverifiziert. Lage von Agathelos uneinig.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "RFK",
    version = 1,
    name  = "Der Kral der Klingenhauer",
    short = "Kral der Klingenhauer",
    level = "29-38",
    match = { instanceID = 47, zoneNames = { "Der Kral der Klingenhauer", "Kral der Klingenhauer", "Razorfen Kraul" } },
    notes = "Am Ende Willix der Importeur zum Eingang eskortieren (Allianz-Quest).",
    steps = {
        { id = 1, type = "move", text = "Eingang im Südlichen Brachland, im Dornengestrüpp. Nach dem Portal dem Weg folgen.", uncertain = "Eingangsbeschreibung aus Classic-Wissen.", verified = false },
        { id = 2, type = "boss", text = "Roogug (optional, nur für Krieger-Quest / Phlogiston-Fläschchen).", boss = "Roogug", optional = true, verified = false },
        { id = 3, type = "boss", text = "Aggem Thorncurse in einem Seitenarm der Schlucht.", boss = "Aggem Thorncurse",
          uncertain = "Quellen: 'auf jeder Seite der Schlucht' vs. 'Höhlen im Osten'.", verified = false },
        { id = 4, type = "boss", text = "Death Speaker Jargba im anderen Seitenarm.", boss = "Death Speaker Jargba", verified = false },
        { id = 5, type = "boss", text = "Overlord Ramtusk. Ein Speerträger steht direkt neben ihm.", boss = "Overlord Ramtusk", verified = false },
        { id = 6, type = "boss", text = "Agathelos the Raging.", boss = "Agathelos the Raging",
          uncertain = "Ein Guide sagt: Agathelos' Bereich vor Ramtusk leeren. Andere: nach Ramtusk.", verified = false },
        { id = 7, type = "boss", text = "Blind Hunter (selten) in der Höhle voller Fledermäuse.", boss = "Blind Hunter", optional = true, verified = false },
        { id = 8, type = "boss", text = "Charlga Klingenflanke in ihrer Hütte: herausziehen und per Sichtlinie nach unten locken.", boss = "Charlga Razorflank", verified = false },
        { id = 9, type = "move", text = "Willix der Importeur ansprechen und zum Eingang eskortieren. Unterwegs gibt es Hinterhalte: vorher trinken.", verified = false },
    },
})
