-- Krol'dok Stronghold (neu in WoW Forever, Riverglades)
--
-- Quellen (abgeglichen per Websuche 2026-11-28, Seiten selbst nicht direkt abrufbar):
--   https://www.warcrafttavern.com/forever/guides/kroldok-stronghold/
--   https://www.wow-pro.com/kroldok-stronghold-guide-wow-forever/
--   https://wowforever.be/guides/dungeons/kroldok-stronghold/guide/
--   https://wow.gg/guides/kroldok-stronghold
--   https://forg.gg/en/forever/dungeons/kroldok-stronghold
--   https://mobalytics.gg/wow-forever/dungeons/kroldok-stronghold-dungeon-quests
--   https://www.magicgameworld.com/wow-forever-kroldok-stronghold-guide-cave-entrance-two-keys-and-overlord-mugg/
--
-- Neuer Forever-Dungeon: Es gibt keine Classic-Quellen. Reihenfolge Ashka/Tunk
-- und die Schlüssel-Abkürzung sind in den Quellen uneinheitlich.
-- Deutscher Dungeon-Name unbekannt -> englischer Name, aus Export-Diagnose nachtragen.
-- Stand: Entwurf. Alle Schritte unverifiziert.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "KROLDOK",
    version = 1,
    name  = "Krol'dok Stronghold",
    level = "40-45",
    match = {
        instanceID = nil,   -- unbekannt, aus Export-Diagnose
        mapIDs     = nil,
        zoneNames  = { "Krol'dok Stronghold" },
    },
    notes = "Quests vorher holen: Horde in Rog'mar, Allianz in Farholde Keep. Im Dungeon darf man reiten.",
    steps = {
        {
            id = 1,
            type = "move",
            text = "Eingang: Höhle WESTLICH der großen, geschlossenen Festungstore im Norden der Riverglades (ca. 37.5, 37.5).",
            hint = "Das große Tor ignorieren, es bleibt zu.",
            uncertain = "Ein Guide nennt 39, 39 'östlich des Tors'. Die meisten sagen westlich.",
            verified = false,
        },
        {
            id = 2,
            type = "move",
            text = "Nach dem Eingang rechts halten und hinunter in den Ogersteinbruch (erste Biegung).",
            verified = false,
        },
        {
            id = 3,
            type = "boss",
            text = "Slavecrusher Grox patrouilliert im Steinbruch. Die Arena leeren, während er weg ist, dann ihn ziehen.",
            boss = "Slavecrusher Grox",
            verified = false,
        },
        {
            id = 4,
            type = "move",
            text = "Der Straße folgen: Sie fällt in ein Lager voller Gegner ab. Gruppen einzeln ziehen.",
            verified = false,
        },
        {
            id = 5,
            type = "boss",
            text = "Twilight Commander Zarmok einzeln ziehen. Sein Tod öffnet das Tor dahinter.",
            boss = "Twilight Commander Zarmok",
            verified = false,
        },
        {
            id = 6,
            type = "boss",
            text = "Hinter dem Tor im Wolfsgehege: War Handler Ashka mit Snarlfang und Terrorhowl. Erst die Wölfe, dann Ashka.",
            boss = "War Handler Ashka",
            verified = false,
        },
        {
            id = 7,
            type = "boss",
            text = "Schmied Tunk an der Schmiede: droppt 'Krol'dok Moulding' (startet die Schlüssel-Quest).",
            boss = "Tunk",
            optional = true,
            hint = "Form später mit 4 Dickem Leder und 12 Eisenbarren abgeben: Kreza Darkthorn (Rog'mar) bzw. Alphonse Dumas (Farholde Keep).",
            uncertain = "Quellen uneinig, ob der Abstecher zu Tunk vor oder nach Ashka liegt.",
            verified = false,
        },
        {
            id = 8,
            type = "move",
            text = "Den Aufstieg mit den Hexenmeistern hinauf bis zum Beschwörungskreis.",
            hint = "Allianz: Zalfan Moonshadow ist unter den Hexenmeistern (Quest).",
            verified = false,
        },
        {
            id = 9,
            type = "boss",
            text = "Nar'gurk im Beschwörungskreis oben.",
            boss = "Nar'gurk",
            verified = false,
        },
        {
            id = 10,
            type = "move",
            text = "Über die Brücken. Die Krol'dok-Zenturios am Anfang lösen Wellen von je zwei Brutes aus.",
            hint = "Schamanen vor den Zenturios töten.",
            verified = false,
        },
        {
            id = 11,
            type = "boss",
            text = "Bossman Toof am Ende der Brücken.",
            boss = "Bossman Toof",
            verified = false,
        },
        {
            id = 12,
            type = "boss",
            text = "Overlord Mugg, Endboss.",
            boss = "Overlord Mugg",
            hint = "Droppt 'Eye of Mugg' (Horde-Questreihe).",
            uncertain = "Quellen uneinig, ob Mugg oder der Compound-Schlüssel die Abkürzung für spätere Runs öffnet.",
            verified = false,
        },
    },
})
