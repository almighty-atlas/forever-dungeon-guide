-- Uldaman
--
-- Quellen (abgeglichen per Websuche 2026-11-28, Seiten selbst nicht direkt abrufbar):
--   https://www.method.gg/wow-forever/dungeons/uldaman
--   https://wowforever.be/guides/dungeons/uldaman/guide/
--   https://wowf.io/en/dungeons/uldaman/guide
--   https://wow.gg/guides/uldaman
--   https://wowforeverinfo.com/guides/uldaman/
--   https://wowforeverguides.com/dungeons/uldaman
--   https://wowhandbook.com/zones/dungeons/uldaman/
--   https://www.wow-pro.com/35-45-james-uldaman-instance-guide/ (Classic)
--
-- Raumnamen im Text sind frei übersetzt; "subzone" enthält die englischen Namen.
-- Stand: Entwurf. Alle Schritte unverifiziert. Die Bossreihenfolge ist in den
-- Quellen einig, die Wege zwischen Ironaya und Archaedas beschreibt keine genau.
-- Quest-IDs unbekannt -> Quests nur als Tipp; im Spiel per "Ändern" als Quest-Schritt eintragen.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "ULDAMAN",
    version = 1,
    name  = "Uldaman",
    level = "42-52",
    match = {
        instanceID = 70,    -- Classic-Wert, per Export-Diagnose prüfen
        mapIDs     = nil,
        zoneNames  = { "Uldaman" },
    },
    notes = "Erster Run über den Vordereingang. Der Hintereingang (Dustwind Gulch) überspringt die frühen Quests und Ironaya.",
    steps = {
        {
            id = 1,
            type = "move",
            text = "Vordereingang: Ausgrabungsstätte im Norden der Ödlande, nahe der Straße nach Loch Modan (ca. 42.6, 10.8).",
            hint = "Die Tunnel vor dem Portal sind voller Elite-Troggs: nur als Gruppe reingehen.",
            uncertain = "Koordinaten je nach Quelle 42.6, 10.8 oder 44.2, 12.2.",
            verified = false,
        },
        {
            id = 2,
            type = "move",
            text = "Nach dem Portal den Grabungstunneln folgen. Sie teilen sich später in zwei Räume.",
            uncertain = "Quellen uneinig, ob zuerst Revelosh oder zuerst die Zwerge kommen.",
            verified = false,
        },
        {
            id = 3,
            type = "boss",
            text = "Revelosh (Trogg mit zwei normalen Troggs) am Westtor der Halle der Hüter. Droppt den 'Shaft of Tsol'.",
            boss = "Revelosh",
            subzone = "Hall of the Keepers",
            verified = false,
        },
        {
            id = 4,
            type = "boss",
            text = "Die verlorenen Zwerge (Baelog, Eric, Olaf) im Seitenraum von 'Dig Two' bei einer Truhe.",
            boss = "Die verlorenen Zwerge",
            hint = "Nur für die Horde feindlich. Horde: Baelog kontrollieren, Eric zuerst (Ansturm), dann Olaf.",
            verified = false,
        },
        {
            id = 5,
            type = "move",
            text = "Aus der Truhe der Zwerge das 'Gni'kiv Medallion' nehmen und mit dem 'Shaft of Tsol' zum 'Staff of Prehistoria' kombinieren.",
            verified = false,
        },
        {
            id = 6,
            type = "boss",
            text = "Ironaya in der Kartenkammer: mit dem Staff of Prehistoria wecken.",
            boss = "Ironaya",
            subzone = "Map Chamber",
            verified = false,
        },
        {
            id = 7,
            type = "boss",
            text = "Obsidian Sentinel.",
            boss = "Obsidian Sentinel",
            uncertain = "Ort in keiner Quelle beschrieben - im Spiel ergänzen.",
            verified = false,
        },
        {
            id = 8,
            type = "boss",
            text = "Ancient Stone Keeper.",
            boss = "Ancient Stone Keeper",
            uncertain = "Ort in keiner Quelle beschrieben - im Spiel ergänzen.",
            verified = false,
        },
        {
            id = 9,
            type = "boss",
            text = "Galgann Firehammer.",
            boss = "Galgann Firehammer",
            uncertain = "Ort in keiner Quelle beschrieben - im Spiel ergänzen.",
            verified = false,
        },
        {
            id = 10,
            type = "boss",
            text = "Grimlok.",
            boss = "Grimlok",
            uncertain = "Ort in keiner Quelle beschrieben - im Spiel ergänzen.",
            verified = false,
        },
        {
            id = 11,
            type = "boss",
            text = "Archaedas, Endboss, in seiner Arena.",
            boss = "Archaedas",
            hint = "Erweckt im Kampf Statuen: Adds aufsammeln.",
            uncertain = "Mechanik aus Classic, für Forever nicht bestätigt.",
            verified = false,
        },
        {
            id = 12,
            type = "move",
            text = "Optional: geheimer Raum hinter Archaedas' Arena mit den Platin-Scheiben (Quest 'The Platinum Discs').",
            optional = true,
            verified = false,
        },
    },
})
