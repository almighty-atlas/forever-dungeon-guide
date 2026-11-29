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
--   Eigener Run 2026-11-29 (Export, deDE): Bereichsnamen, Bossnamen, Encounter-IDs.
--
-- Version 2: "subzone" = Bereich, in dem man sich bei diesem Schritt befindet (fuer das
-- Mitlaufen). Zwischen den benannten Raeumen zeigt die Minimap nur "Das Scharlachrote
-- Kloster", daher haben Weg-Schritte dort keinen Bereich. Das Grosse Vestibuel liegt
-- ausserhalb der Instanz. Quest-Hinweise stehen am Boss-Schritt (quests), nicht mehr als
-- eigener Schritt.
-- Stand: Entwurf. Abfolge Kammer der Buße -> Unglückseliger Kreuzgang -> Ehrengrabmal
-- im eigenen Run bestätigt, genaue Abbiegungen (Türen, Treppen) fehlen noch.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "SM_GRAVEYARD",
    version = 2,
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
            subzone = { deDE = "Das Große Vestibül", enUS = "The Grand Vestibule" },
            verified = false,
        },
        {
            id = 2,
            type = "move",
            text = "Dem Gang folgen bis in die Kammer der Buße.",
            verified = false,
        },
        {
            id = 3,
            type = "move",
            text = "Kammer der Buße: Wachen und den umherlaufenden Zauberer zuerst einzeln ziehen, Vishas am Tisch noch nicht.",
            subzone = { deDE = "Die Kammer der Buße", enUS = "Chamber of Atonement" },
            verified = false,
        },
        {
            id = 4,
            type = "boss",
            text = "Befrager Vishas steht am Tisch, neben ihm ein Wahrsager: den zuerst töten.",
            boss = "Befrager Vishas",
            subzone = { deDE = "Die Kammer der Buße", enUS = "Chamber of Atonement" },
            encounterID = 444,
            verified = false,
        },
        {
            id = 5,
            type = "move",
            faction = "Horde",
            text = "Horde: Nach Vishas den Gefangenen Vorrel Sengutz im selben Raum ansprechen und 'Vorrel's Revenge' annehmen.",
            hint = "Der Ring für die Quest kommt später außerhalb (Alteracgebirge), nicht hier im Dungeon.",
            uncertain = "Quest 1051 ist im Forever-Client vorhanden, Text/Ziele dort nicht geprüft.",
            subzone = { deDE = "Die Kammer der Buße", enUS = "Chamber of Atonement" },
            verified = false,
        },
        {
            id = 6,
            type = "move",
            text = "Hinaus auf den offenen Friedhof (Unglückseliger Kreuzgang). In Bahnen zwischen den Grabreihen leeren, dort verstecken sich Patrouillen.",
            subzone = { deDE = "Der Unglückselige Kreuzgang", enUS = "Forlorn Cloister" },
            verified = false,
        },
        {
            id = 7,
            type = "boss",
            text = "Seltene Gegner auf dem Friedhof (nicht immer da): Azshir the Sleepless, Fallen Champion oder Ironspine.",
            boss = "Seltener Gegner",
            optional = true,
            hint = "Höchstens einer davon erscheint, oft keiner.",
            subzone = { deDE = "Der Unglückselige Kreuzgang", enUS = "Forlorn Cloister" },
            verified = false,
        },
        {
            id = 8,
            type = "move",
            text = "Am Ende des Friedhofs hinunter ins Ehrengrabmal (Gruft).",
            subzone = { deDE = "Der Unglückselige Kreuzgang", enUS = "Forlorn Cloister" },
            uncertain = "Quellen sagen nur 'unterste Ebene' - Eingang und Treppe zur Gruft im Spiel ergänzen.",
            verified = false,
        },
        {
            id = 9,
            type = "boss",
            text = "Blutmagier Thalnos ganz am Ende der Gruft.",
            boss = "Blutmagier Thalnos",
            hint = "Feuernova trifft alle in seiner Nähe: Nahkämpfer Leben hochhalten, wenn möglich kurz raus.",
            subzone = { deDE = "Das Ehrengrabmal", enUS = "Honor's Tomb" },
            encounterID = 2779,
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
