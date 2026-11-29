-- The Drowned City (neu in WoW Forever)
--
-- Quellen (abgeglichen per Websuche 2026-11-28, Seiten selbst nicht direkt abrufbar):
--   https://www.wowhead.com/forever/guide/the-drowned-city-dungeon-overview-location-rewards
--   https://www.warcrafttavern.com/forever/guides/the-drowned-city/
--   https://www.method.gg/wow-forever/dungeons/the-drowned-city
--   https://wow.gg/guides/the-drowned-city
--   https://lfcarry.com/guides/wow-forever-drowned-city
--   https://outputlag.com/guides/wow-forever-drowned-city-dungeon-guide/
--   https://conquestcapped.com/guides/wow-forever/wow-forever-the-drowned-city-guide/
--
-- Neuer Forever-Dungeon: Es gibt keine Classic-Quellen. Bosszahl und Weg
-- zwischen Dreadrise und Deathless Marrow sind in den Quellen unklar.
-- Deutscher Dungeon-Name unbekannt -> englischer Name, aus Export-Diagnose nachtragen.
-- Stand: Entwurf. Alle Schritte unverifiziert.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "DROWNED_CITY",
    version = 1,
    name  = "The Drowned City",
    level = "35-40",
    match = {
        instanceID = nil,   -- unbekannt, aus Export-Diagnose
        mapIDs     = nil,
        zoneNames  = { "The Drowned City" },
    },
    notes = "Grobe Richtung laut einem Guide: hoch, links, unter Wasser, rechts, dann nach hinten.",
    steps = {
        {
            id = 1,
            type = "move",
            text = "Eingang unter Wasser vor der Westküste des Schlingendorntals: Höhle westlich des Vile Reef (ca. 21.4, 27.8). Beide Fraktionen nutzen dasselbe Portal.",
            hint = "Lange Schwimmstrecke - Wasseratmung hilft.",
            uncertain = "Ein Guide beschreibt stattdessen eine Höhle hinter einer großen Steintafel am Meeresgrund westlich von Grom'gol.",
            verified = false,
        },
        {
            id = 2,
            type = "move",
            text = "Ankunft in der östlichen Höhle. Nach Westen zum Hügel mit dem ersten Boss.",
            subzone = "Sunken Hollow",
            verified = false,
        },
        {
            id = 3,
            type = "boss",
            text = "Zul'Alai auf dem Hügel.",
            boss = "Zul'Alai",
            hint = "Monströser Hieb betäubt alle in der Nähe. Ab 30 % schlägt er schneller und heilt sich: Cooldowns für das Ende aufheben.",
            verified = false,
        },
        {
            id = 4,
            type = "move",
            text = "Dem Laufsteg an der Ostseite des überfluteten Schreins ganz nach Süden folgen, bis in die Tiefen Archive.",
            subzone = "Deep Archives",
            verified = false,
        },
        {
            id = 5,
            type = "boss",
            text = "Var'Taka in den Tiefen Archiven.",
            boss = "Var'Taka",
            hint = "Zuerst die zwei Brinescale-Priesterinnen (heilen, Frostblitz). Var'Taka von der Gruppe wegdrehen: frontaler Spalten. Quest 'The Only Good Brinescale'.",
            verified = false,
        },
        {
            id = 6,
            type = "move",
            text = "Die leuchtende Perle anklicken: Sie schwächt die Barriere und öffnet den Weg.",
            verified = false,
        },
        {
            id = 7,
            type = "boss",
            text = "Optional: Im gefluteten Raum nahe Var'Taka alle 'Undying Offerings' töten, dann erscheint der Primeval Elemental.",
            boss = "Primeval Elemental",
            optional = true,
            hint = "Seltene Gegner in den Archiven: Gill (auf dem Weg zum Elementar) und Umbra.",
            uncertain = "Ein Guide zählt den Elementar zur Hauptroute, andere nennen ihn optional.",
            verified = false,
        },
        {
            id = 8,
            type = "boss",
            text = "Captain Dreadrise, Anführer der Saltseer-Piraten.",
            boss = "Captain Dreadrise",
            hint = "Sperrt Spieler in eine Wasserblase und wirkt eine Wasserblitz-Salve.",
            uncertain = "Weg von Var'Taka zu Dreadrise in keiner Quelle beschrieben - im Spiel ergänzen.",
            verified = false,
        },
        {
            id = 9,
            type = "move",
            text = "Wieder die leuchtende Perle anklicken. Damit öffnet sich der Weg in die untere Stadt.",
            verified = false,
        },
        {
            id = 10,
            type = "boss",
            text = "Deathless Marrow in der unteren Stadt.",
            boss = "Deathless Marrow",
            hint = "Gilt als schwerster Kampf: Blutblitz trifft alle, ständig neue Adds. Wächter zuerst töten (betäuben).",
            uncertain = "Quellen uneinig, ob das ein eigener Boss ist oder 'Deathless Guardians'.",
            verified = false,
        },
        {
            id = 11,
            type = "boss",
            text = "Min'loth die Schlange, Endboss.",
            boss = "Min'loth the Serpent",
            hint = "Zwei Formen. Mana und Gift-Entfernung für beide Phasen einplanen (Gift-Salven).",
            verified = false,
        },
    },
})
