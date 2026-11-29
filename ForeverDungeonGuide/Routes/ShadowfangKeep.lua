-- Burg Schattenfang (Shadowfang Keep)
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://wowforever.be/guides/dungeons/shadowfang-keep/guide/
--   https://wowforeverinfo.com/guides/shadowfang-keep/
--   https://wow.gg/guides/shadowfang-keep
--   https://mobalytics.gg/wow-forever/dungeons/shadowfang-keep-guide
--   https://wowhandbook.com/zones/dungeons/shadowfang-keep/
--   https://conquestcapped.com/guides/wow-forever/wow-forever-shadowfang-keep-guide/
--
-- Stand: Entwurf. Alle Schritte unverifiziert.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "SFK",
    version = 1,
    name  = "Burg Schattenfang",
    short = "Burg Schattenfang",
    level = "18-26",
    match = { instanceID = 33, zoneNames = { "Burg Schattenfang", "Shadowfang Keep" } },
    notes = "Horde-Quests u. a. 'Arugal Must Die'. Quest-IDs unbekannt.",
    steps = {
        { id = 1, type = "move", text = "Eingang: Burg im Silberwald südlich von Pyrewood. Nach dem Portal in die Zellen.", verified = false },
        { id = 2, type = "boss", text = "Rethilgore bewacht die Gefangenen in den Zellen.", boss = "Rethilgore", verified = false },
        { id = 3, type = "move", text = "Gefangenen deiner Fraktion befreien (Horde: Deathstalker Adamant, Allianz: Sorcerer Ashcrombe). Er öffnet die Tür zum Hof.", verified = false },
        { id = 4, type = "move", text = "Durch den Hof. Die Ställe mit dem Teufelsross sind ein optionaler Abstecher.", verified = false },
        { id = 5, type = "boss", text = "Razorclaw the Butcher in der Küche (über den Hof erreichbar).", boss = "Razorclaw the Butcher",
          hint = "Nicht ziehen, solange Patrouillen in der Nähe sind.", verified = false },
        { id = 6, type = "boss", text = "Baron Silberlein spukt im Speisesaal. Vorher den Saal leeren.", boss = "Baron Silberlein", verified = false },
        { id = 7, type = "boss", text = "Kommandant Springvale in den oberen Stockwerken.", boss = "Kommandant Springvale", verified = false },
        { id = 8, type = "boss", text = "Odo der Blindseher draußen auf dem Wehrgang der Mauer.", boss = "Odo der Blindseher", verified = false },
        { id = 9, type = "boss", text = "Fenrus der Verschlinger im runden Turmraum.", boss = "Fenrus der Verschlinger", verified = false },
        { id = 10, type = "boss", text = "Wolfmeister Nandos bewacht die Tür zu Arugal.", boss = "Wolfmeister Nandos", verified = false },
        { id = 11, type = "boss", text = "Erzmagier Arugal ganz oben in der Burg, Endboss.", boss = "Erzmagier Arugal", verified = false },
    },
})
