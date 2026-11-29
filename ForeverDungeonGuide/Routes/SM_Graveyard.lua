-- Scharlachrotes Kloster: Friedhof (Scarlet Monastery: Graveyard)
--
-- Quellen (abgeglichen per Websuche 2026-11-28, Seiten selbst nicht direkt abrufbar):
--   https://www.wowhead.com/forever/guide/scarlet-monastery-graveyard-dungeon-overview-location-rewards
--   https://wow.gg/guides/scarlet-monastery-graveyard
--   https://www.method.gg/wow-forever/dungeons/scarlet-monastery-graveyard
--   https://wowforever.be/guides/dungeons/scarlet-monastery-graveyard/guide/
--   https://mmonster.co/wow-forever/guides/dungeons/scarlet-monastery-graveyard
--   https://www.warcrafttavern.com/forever/guides/scarlet-monastery-graveyard/
--   https://mobalytics.gg/wow-forever/dungeons/scarlet-monastery-graveyard-dungeon-quests
--   https://www.wowhead.com/classic/quest=1051/vorrels-revenge (Classic, Quest-ID)
--   https://theforeverera.com/en/quests/1051/ (Quest 1051 im Forever-Client vorhanden)
--
-- Raumnamen im Text sind frei übersetzt; "subzone" enthält die englischen Namen
-- aus den Quellen. Deutsche Subzonen-Namen aus dem Probe-Log nachtragen.
-- Stand: Entwurf. Alle Schritte unverifiziert. Abfolge der Bereiche ist in den
-- Quellen einig, genaue Abbiegungen (Türen, Treppen) fehlen.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "SM_GRAVEYARD",
    version = 1,
    short = "Kloster: Friedhof",
    name  = "Scharlachrotes Kloster: Friedhof",
    level = "30-38",
    match = {
        instanceID = 189,   -- Classic-Wert, alle SM-Flügel teilen ihn -> Flügel per Probe klären
        mapIDs     = nil,   -- TODO aus Export-Diagnose
        zoneNames  = { "Scharlachrotes Kloster", "Scarlet Monastery" },
    },
    notes = "Kein Schlüssel nötig. Horde: 'Hearts of Zeal' (20 Herzen) droppt in allen vier Flügeln von Scharlachroten Gegnern.",
    steps = {
        {
            id = 1,
            type = "move",
            text = "Im Klostergebäude die Treppe hoch bis ans Ende der Eingangshalle. Das offene Portal ganz LINKS nehmen.",
            hint = "Kein Schlüssel nötig.",
            verified = false,
        },
        {
            id = 2,
            type = "move",
            text = "Dem Gang folgen bis in die Kammer der Buße.",
            subzone = "Chamber of Atonement",
            verified = false,
        },
        {
            id = 3,
            type = "move",
            text = "Kammer der Buße: Wachen und den umherlaufenden Zauberer zuerst einzeln ziehen, Vishas am Tisch noch nicht.",
            verified = false,
        },
        {
            id = 4,
            type = "boss",
            text = "Verhörer Vishas steht am Tisch, neben ihm ein Scharlachroter Wahrsager.",
            boss = "Verhörer Vishas",
            subzone = "Chamber of Atonement",
            verified = false,
        },
        {
            id = 5,
            type = "move",
            faction = "Horde",
            text = "Horde: Nach Vishas den Gefangenen Vorrel Sengutz im selben Raum ansprechen und 'Vorrel's Revenge' annehmen.",
            hint = "Der Ring für die Quest kommt später außerhalb (Alteracgebirge), nicht hier im Dungeon.",
            uncertain = "Quest 1051 ist im Forever-Client vorhanden, Text/Ziele dort nicht geprüft.",
            verified = false,
        },
        {
            id = 6,
            type = "move",
            text = "Hinaus auf den offenen Friedhof. In Bahnen zwischen den Grabreihen leeren, dort verstecken sich Patrouillen.",
            subzone = "Forlorn Cloister",
            verified = false,
        },
        {
            id = 7,
            type = "boss",
            text = "Seltene Gegner auf dem Friedhof (nicht immer da): Azshir the Sleepless, Fallen Champion oder Ironspine.",
            boss = "Seltener Gegner",
            optional = true,
            hint = "Höchstens einer davon erscheint, oft keiner.",
            verified = false,
        },
        {
            id = 8,
            type = "move",
            text = "Am Ende des Friedhofs hinunter in die Gruft.",
            subzone = "Honor's Tomb",
            uncertain = "Quellen sagen nur 'unterste Ebene' - Eingang und Treppe zur Gruft im Spiel ergänzen.",
            verified = false,
        },
        {
            id = 9,
            type = "boss",
            text = "Blutmagier Thalnos ganz am Ende der Gruft.",
            boss = "Blutmagier Thalnos",
            hint = "Feuernova trifft alle in seiner Nähe: Nahkämpfer Leben hochhalten, wenn möglich kurz raus.",
            subzone = "Honor's Tomb",
            verified = false,
        },
        {
            id = 10,
            type = "move",
            text = "Flügel geschafft. Nächster Flügel: Bibliothek - zurück in die Eingangshalle, offenes Portal rechts.",
            verified = false,
        },
    },
})
