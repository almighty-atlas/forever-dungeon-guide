-- Scharlachrotes Kloster: Bibliothek (Scarlet Monastery: Library)
--
-- Quellen (abgeglichen per Websuche 2026-11-28, Seiten selbst nicht direkt abrufbar):
--   https://www.wowhead.com/forever/guide/scarlet-monastery-library-dungeon-overview-location-rewards
--   https://mobalytics.gg/wow-forever/dungeons/scarlet-monastery-library-guide
--   https://wowforeverguides.com/dungeons/scarlet-monastery-library
--   https://www.method.gg/wow-forever/dungeons/scarlet-monastery-library
--   https://www.warcrafttavern.com/forever/guides/scarlet-monastery-library/
--   https://www.icy-veins.com/wow-forever/scarlet-monastery-library-quests
--   https://almarsguides.com/wow/instances/classic/SMLibrary/ (Classic)
--   https://classicdb.ch/?quest=1050 (Classic, Quest-ID)
--   https://www.destructoid.com/whats-new-in-wow-forevers-scarlet-monastery-quests-and-order-guide/
--
--   Eigener Run 2026-11-29 (Export, deDE): Bereichsnamen, Bossnamen, Encounter-IDs.
--
-- Version 2: "subzone" = Bereich, in dem man sich bei diesem Schritt befindet (fuer das
-- Mitlaufen). Zwischen den benannten Raeumen zeigt die Minimap nur "Das Scharlachrote
-- Kloster", daher haben Weg-Schritte dort keinen Bereich. Das Grosse Vestibuel liegt
-- ausserhalb der Instanz. Quest-Hinweise stehen am Boss-Schritt (quests), nicht mehr als
-- eigener Schritt.
-- Stand: Entwurf. Abfolge Kreuzgang des Jägers -> Galerie der Schätze -> Athenaeum in zwei
-- eigenen Runs bestätigt. Lage der Quest-Bücher ist in den Quellen unterschiedlich beschrieben.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "SM_LIBRARY",
    version = 2,
    short = "Kloster: Bibliothek",
    name  = "Scharlachrotes Kloster: Bibliothek",
    level = "33-41",
    match = {
        instanceID = 189,   -- Classic-Wert, alle SM-Flügel teilen ihn -> Flügel per Probe klären
        mapIDs     = nil,   -- TODO aus Export-Diagnose
        zoneNames  = { "Scharlachrotes Kloster", "Scarlet Monastery" },
    },
    notes = "Kein Schlüssel nötig. Hier liegt der Scharlachrote Schlüssel für Waffenkammer und Kathedrale.",
    steps = {
        {
            id = 1,
            type = "move",
            text = "Im Klostergebäude die Treppe hoch bis ans Ende der Eingangshalle. Das offene Portal RECHTS nehmen.",
            hint = "Kein Schlüssel nötig.",
            uncertain = "Forever-Guides: 'offenes Portal rechts'. Rechts liegen auch die verschlossenen Türen - das offene ist die Bibliothek.",
            subzone = { deDE = "Das Große Vestibül", enUS = "The Grand Vestibule" },
            verified = false,
        },
        {
            id = 2,
            type = "move",
            text = "Den Gängen folgen bis in den Kreuzgang des Jägers, wo Loksey mit seinen Hunden steht.",
            verified = false,
        },
        {
            id = 3,
            type = "boss",
            text = "Hundemeister Loksey mit seinen Hunden.",
            boss = "Hundemeister Loksey",
            hint = "Ein Guide empfiehlt: zuerst die drei Hunde, dann Loksey.",
            subzone = { deDE = "Der Kreuzgang des Jägers", enUS = "Huntsman's Cloister" },
            encounterID = 446,
            quests = {
                { id = 1048, faction = "Horde", name = "Into the Scarlet Monastery", note = "Loksey ist eines der Ziele." },
                { id = 1053, faction = "Alliance", name = "In the Name of the Light", note = "Loksey ist eines der Ziele (Angabe aus Classic)." },
            },
            verified = false,
        },
        {
            id = 6,
            type = "move",
            text = "Hinter Loksey weiter Richtung Doan durch die Galerie der Schätze.",
            subzone = { deDE = "Die Galerie der Schätze", enUS = "Gallery of Treasures" },
            uncertain = "Eine Quelle: rechts in den Gang mit den 4 Archivar-Büsten. Abbiegungen im Spiel prüfen.",
            verified = false,
        },
        {
            id = 7,
            type = "quest",
            questID = 1050,
            faction = "Alliance",
            text = "Mythology of the Titans: Das Buch liegt im Gang zwischen Loksey und Doan auf dem Boden, bei einer Bank.",
            uncertain = "Drei Quellen, drei Lagen: 'Nordteil des Quergangs', 'erster Raum links vor Doans Gang', 'Flur nach Loksey'. Auf dem Weg den Boden absuchen.",
            verified = false,
        },
        {
            id = 8,
            type = "move",
            text = "Weiter ins Athenaeum: der letzte lange Raum, der zu Doan führt.",
            subzone = { deDE = "Das Athenaeum", enUS = "Athenaeum" },
            verified = false,
        },
        {
            id = 9,
            type = "quest",
            questID = 1049,
            faction = "Horde",
            text = "Compendium of the Fallen: Das Buch steht im Regal am Anfang des letzten Raums vor Doan.",
            uncertain = "Quest-ID aus Classic, in Forever nicht geprüft.",
            subzone = { deDE = "Das Athenaeum", enUS = "Athenaeum" },
            verified = false,
        },
        {
            id = 10,
            type = "move",
            text = "Vor Doans Tür stehen zwei Mönche: diese zuerst töten.",
            subzone = { deDE = "Das Athenaeum", enUS = "Athenaeum" },
            verified = false,
        },
        {
            id = 11,
            type = "boss",
            text = "Arkanist Doan: in der Raummitte halten.",
            boss = "Arkanist Doan",
            hint = "Wenn er 'Detonation' wirkt: weg von ihm, Richtung Wand. Allianz-Quest 'Past Due' (neu in Forever) braucht ein Buch von Doan.",
            subzone = { deDE = "Das Athenaeum", enUS = "Athenaeum" },
            encounterID = 447,
            verified = false,
        },
        {
            id = 12,
            type = "move",
            text = "Scharlachroter Schlüssel: in der Truhe hinter Doan (Doan's Strongbox). Jeder sollte ihn nehmen.",
            hint = "Öffnet Waffenkammer und Kathedrale.",
            subzone = { deDE = "Das Athenaeum", enUS = "Athenaeum" },
            verified = false,
        },
        {
            id = 13,
            type = "move",
            text = "Flügel geschafft. Weiter zur Waffenkammer: zurück in die Eingangshalle, verschlossene Tür rechts.",
            verified = false,
        },
    },
})
