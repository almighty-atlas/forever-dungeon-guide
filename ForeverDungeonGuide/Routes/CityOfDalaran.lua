-- City of Dalaran (neu in WoW Forever, Alteracgebirge)
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://www.warcrafttavern.com/forever/guides/city-of-dalaran/
--   https://www.method.gg/wow-forever/dungeons/city-of-dalaran
--   https://www.wow-pro.com/city-of-dalaran-guide-wow-forever/
--   https://forg.gg/en/forever/dungeons/city-of-dalaran
--   https://classicwowforever.com/dungeons/city-of-dalaran/
--   https://mobalytics.gg/wow-forever/dungeons/the-city-of-dalaran-guide
--   https://mmonster.co/wow-forever/guides/dungeons/city-of-dalaran
--
-- Neuer Forever-Dungeon. Die Orte der Stadt-Bosse beschreibt keine Quelle genau.
-- Deutscher Name unbekannt -> englisch.
-- Stand: Entwurf. Alle Schritte unverifiziert.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "DALARAN",
    version = 1,
    name  = "City of Dalaran",
    level = "28-35",
    match = { zoneNames = { "City of Dalaran", "Dalaran" } },
    notes = "Zugang per Schlüssel aus Questreihen: Allianz bei Emissary Jaques (Süderstade), Horde bei Magus Wordeen Voidglare (Tarrens Mühle). Erst Kanalisation, dann Stadt.",
    steps = {
        { id = 1, type = "move", text = "Allianz: durch die Kanalisation von Dalaran hinein. Horde: Tunnel von außen, braucht den Dalaran Sewer Key.",
          uncertain = "Genauer Eingang im Alteracgebirge nicht beschrieben.", verified = false },
        { id = 2, type = "boss", text = "Atrexis the Grave Knight in der Kanalisation, erster Boss.", boss = "Atrexis the Grave Knight", verified = false },
        { id = 3, type = "boss", text = "Geheim: Im Kanaltunnel hinter Atrexis den 'Tome of Dalaran' auf der lila Rune benutzen. Dann erscheint Lyn the Ignored.",
          boss = "Lyn the Ignored", optional = true,
          hint = "Tome: 'Black Tome' von Arugals Tisch in Burg Schattenfang am Ambermill-Leylinienfokus (Silberwald) benutzen.", verified = false },
        { id = 4, type = "move", text = "Hinauf in die Stadt. Die Stadt-Bosse sind in beliebiger Reihenfolge machbar.", verified = false },
        { id = 5, type = "boss", text = "Stadt-Bosse: Mana Devourer, Arcane Anomaly, Arcanic Enigma, Unstable Sentry.", boss = "Stadt-Bosse",
          uncertain = "Orte nicht beschrieben, Anzahl uneinig (8-10 Bosse). Im Spiel je Boss einen eigenen Schritt anlegen.", verified = false },
        { id = 6, type = "boss", text = "Fel Ancient hinter einer Barriere am Runeweaver Square. Zuerst die Treants töten, dann den Magier südlich der Barriere ansprechen.",
          boss = "Fel Ancient", subzone = "Runeweaver Square",
          uncertain = "Quellen nennen Magus Fansy Goodbringer oder Grindle Firespark als NPC für die Barriere.", verified = false },
        { id = 7, type = "move", text = "Wenn alle Stadt-Bosse tot sind: Portal an der Violetten Zitadelle.", hint = "Vorher erscheint das Portal laut Beta-Berichten nicht.", verified = false },
        { id = 8, type = "boss", text = "Shade of the Archmage, Endboss, im Purple Parlor.", boss = "Shade of the Archmage", subzone = "Purple Parlor", verified = false },
    },
})
