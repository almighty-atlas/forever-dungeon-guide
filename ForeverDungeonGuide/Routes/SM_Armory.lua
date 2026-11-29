-- Scharlachrotes Kloster: Waffenkammer (Scarlet Monastery: Armory)
--
-- Quellen (abgeglichen per Websuche 2026-11-28, Seiten selbst nicht direkt abrufbar):
--   https://www.wowhead.com/forever/guide/scarlet-monastery-armory-dungeon-overview-location-rewards
--   https://www.wowhead.com/forever/quest=1048/into-the-scarlet-monastery
--   https://wowforever.be/guides/dungeons/scarlet-monastery-armory/guide/
--   https://wow.gg/guides/scarlet-monastery-armory
--   https://www.method.gg/wow-forever/dungeons/scarlet-monastery-armory
--   https://www.icy-veins.com/wow-forever/scarlet-monastery-armory-guide
--   https://wowforeverguides.com/dungeons/scarlet-monastery-armory
--   https://vanilla-wow-archive.fandom.com/wiki/Scarlet_Monastery (Classic)
--   https://www.destructoid.com/whats-new-in-wow-forevers-scarlet-monastery-quests-and-order-guide/
--
-- Raumnamen im Text sind frei übersetzt; "subzone" enthält die englischen Namen
-- aus den Quellen. Deutsche Subzonen-Namen aus dem Probe-Log nachtragen.
-- Stand: Entwurf. Alle Schritte unverifiziert. Die Raum-Reihenfolge stammt aus
-- Forever-Guides; genaue Abbiegungen (Treppen/Tueren) innerhalb des Fluegels
-- fanden sich in keiner Quelle und muessen im Spiel ergaenzt werden.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "SM_ARMORY",
    version = 1,
    short = "Kloster: Waffenkammer",
    name  = "Scharlachrotes Kloster: Waffenkammer",
    level = "34-42",
    match = {
        instanceID = 189,   -- Classic-Wert, alle SM-Flügel teilen ihn -> Flügel per Probe klären
        mapIDs     = nil,   -- TODO aus /fdgprobe
        zoneNames  = { "Scharlachrotes Kloster", "Scarlet Monastery" },
    },
    notes = "Tür ist verschlossen: Scharlachroter Schlüssel (Bibliothek) oder Schurke mit Schlossknacken 175.",
    steps = {
        {
            id = 1,
            type = "move",
            text = "Im Klostergebäude die Treppe hoch bis ans Ende der Eingangshalle. Dort die RECHTE der zwei verschlossenen Türen.",
            hint = "Schlüssel aus der Bibliothek nötig (oder Schurke).",
            uncertain = "Quellen uneinig: neuere Forever-Guides sagen 'rechte Tür', ältere Classic-Guides 'zweite von rechts'. Passt es nicht: andere verschlossene Tür.",
            verified = false,
        },
        {
            id = 2,
            type = "move",
            text = "Nach dem Portal durch die Eingangshalle (Grand Vestibule) geradeaus weiter.",
            subzone = "The Grand Vestibule",
            uncertain = "Abbiegungen im Flügel in keiner Quelle beschrieben - im Spiel ergänzen.",
            verified = false,
        },
        {
            id = 3,
            type = "move",
            text = "Trainingsgelände: großer offener Hof mit Rekruten und Soldaten. Gruppen einzeln ziehen, Patrouillen vorbeilaufen lassen.",
            subzone = "Training Grounds",
            verified = false,
        },
        {
            id = 4,
            type = "move",
            text = "Weiter in die Waffenkammer der Fußsoldaten: Hallen mit Soldaten, Kaplänen und Verteidigern. Eine Gruppe nach der anderen.",
            hint = "Kapläne schilden/heilen: unterbrechen und zuerst töten. Myrmidonen werden wütend und schlagen hart.",
            subzone = "Footman's Armory",
            verified = false,
        },
        {
            id = 5,
            type = "move",
            text = "Danach die Waffenkammer der Kreuzfahrer: gleiches Vorgehen, Caster zuerst.",
            subzone = "Crusader's Armory",
            verified = false,
        },
        {
            id = 6,
            type = "move",
            text = "Weiter zur Halle der Champions (runder Saal am Ende). Vor dem Betreten Leben und Mana auffüllen lassen.",
            subzone = "Hall of Champions",
            uncertain = "Ob es eine Treppe/Rampe hinunter in den Saal gibt, ist nur indirekt belegt (Fernkämpfer sollen 'auf der Treppe' bleiben).",
            verified = false,
        },
        {
            id = 7,
            type = "boss",
            text = "Herod: in der Raummitte tanken.",
            boss = "Herod",
            hint = "Wirbelwind: Nahkämpfer kurz raus. Fernkämpfer bleiben oben auf der Treppe am Eingang, nicht runterspringen. Wird bei wenig Leben wütend.",
            subzone = "Hall of Champions",
            verified = false,
        },
        {
            id = 8,
            type = "quest",
            questID = 1048,
            faction = "Horde",
            text = "Into the Scarlet Monastery: Herod ist eines der Ziele.",
            uncertain = "ID 1048 ist auf Wowhead Forever gelistet. Ein Guide meldet fehlende Belohnungen in Forever.",
            verified = false,
        },
        {
            id = 9,
            type = "quest",
            questID = 1053,
            faction = "Alliance",
            text = "In the Name of the Light: Herod ist eines der Ziele.",
            uncertain = "Quest-ID aus Classic, in Forever nicht geprüft.",
            verified = false,
        },
        {
            id = 10,
            type = "move",
            text = "Nach Herods Tod stürmt eine Welle Scharlachroter Rekruten aus Richtung Trainingsgelände herein. Im Saal bleiben, sammeln, mit Flächenschaden töten.",
            hint = "Die Rekruten sind schwach, aber zahlreich.",
            verified = false,
        },
        {
            id = 11,
            type = "move",
            text = "Flügel geschafft. Weiter zur Kathedrale: zurück zum Ausgang, dort die andere verschlossene Tür.",
            verified = false,
        },
    },
})
