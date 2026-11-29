-- Ruins of Lordaeron (neu in WoW Forever, über Unterstadt)
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://www.wowhead.com/forever/news/the-ruins-of-lordaeron-new-dungeon-walkthrough-for-wow-forever-383021
--   https://forg.gg/en/forever/dungeons/ruins-of-lordaeron
--   https://wowhandbook.com/zones/dungeons/ruins-of-lordaeron/
--   https://wowhandbook.com/news/ruins-of-lordaeron-secret-bosses/
--   https://www.ezg.com/blog/wow-forever-ruins-of-lordaeron-guide
--   (verworfen: wowforever.games und mythic-store nennen Bosse, die sonst niemand kennt)
--
-- Neuer Forever-Dungeon, offen gebaut: Bosse in beliebiger Reihenfolge, empfohlen im Uhrzeigersinn.
-- Deutscher Name unbekannt -> englisch.
-- Stand: Entwurf. Alle Schritte unverifiziert.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "RUINS_LORDAERON",
    version = 1,
    name  = "Ruins of Lordaeron",
    level = "15-22",
    match = { zoneNames = { "Ruins of Lordaeron" } },
    notes = "Offener Dungeon: Reihenfolge frei, im Uhrzeigersinn spart Laufwege. Viktor und The Abandoned sind Ereignis-Bosse.",
    steps = {
        { id = 1, type = "move", text = "Eingang in Tirisfal über Unterstadt, an der Nordseite der Ruinen.",
          uncertain = "Eingang und Koordinaten in den Quellen uneinheitlich.", verified = false },
        { id = 2, type = "boss", text = "Witherfang in der Königsgasse. Vorher die Spinnengruppen in der Nähe leeren.", boss = "Witherfang", subzone = "King's Alley", verified = false },
        { id = 3, type = "move", text = "Im Uhrzeigersinn weiter: am Turm auf der Eingangsseite vorbei Richtung Südosten.", verified = false },
        { id = 4, type = "boss", text = "The Baron im Südosten.", boss = "The Baron", verified = false },
        { id = 5, type = "boss", text = "Viktor the Vile (Ereignis): nach mehreren Add-Wellen die 'Kindled Flame' anklicken.", boss = "Viktor the Vile", optional = true,
          uncertain = "Ort uneinig: 'Kamin südwestlich der Lordamere-Aussicht' vs. 'Haus mit Schornstein unten links'. Ein Guide nennt ihn als letzten Boss.", verified = false },
        { id = 6, type = "boss", text = "The Abandoned in der Marktstraße (Ereignis): an einer Ritterstatue auslösen, nach mehreren Wellen erscheint er.", boss = "The Abandoned", optional = true, verified = false },
        { id = 7, type = "boss", text = "Bjork im Nordwesten.", boss = "Bjork", verified = false },
        { id = 8, type = "boss", text = "Rath'mael, letzter Boss der Runde.", boss = "Rath'mael",
          uncertain = "Ort uneinig: 'Friedhof am Ende der Route' vs. 'unter dem Kuppelbau in der Mitte'.", verified = false },
        { id = 9, type = "boss", text = "Lordaeron Captain (selten, nicht in jedem Run).", boss = "Lordaeron Captain", optional = true, verified = false },
    },
})
