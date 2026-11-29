-- Scharlachrotes Kloster: Kathedrale (Scarlet Monastery: Cathedral)
--
-- Quellen (abgeglichen per Websuche 2026-11-28, Seiten selbst nicht direkt abrufbar):
--   https://www.wowhead.com/forever/dungeon-journal/scarlet-monastery-cathedral
--   https://wowf.io/en/dungeons/scarlet-monastery-cathedral/guide
--   https://wow.gg/guides/scarlet-monastery-cathedral
--   https://wowforeverguides.com/dungeons/scarlet-monastery-cathedral
--   https://mmonster.co/wow-forever/guides/dungeons/scarlet-monastery-cathedral
--   https://www.icy-veins.com/wow-classic/scarlet-monastery-cathedral-dungeon-guide (Classic)
--   https://mapsfortanks.wordpress.com/2011/10/01/scarlet-monastery-the-cathedral/ (Classic)
--   https://wowpedia.fandom.com/wiki/High_Inquisitor_Fairbanks (Classic)
--   https://www.destructoid.com/whats-new-in-wow-forevers-scarlet-monastery-quests-and-order-guide/
--
-- Raumnamen im Text sind frei übersetzt; "subzone" enthält die englischen Namen
-- aus den Quellen. Deutsche Subzonen-Namen aus dem Probe-Log nachtragen.
-- Stand: Entwurf. Alle Schritte unverifiziert. Ob man im Hof links oder rechts
-- herum geht, legen die Quellen nicht fest - im Spiel entscheiden und eintragen.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "SM_CATHEDRAL",
    version = 1,
    short = "Kloster: Kathedrale",
    name  = "Scharlachrotes Kloster: Kathedrale",
    level = "38-46",
    match = {
        instanceID = 189,   -- Classic-Wert, alle SM-Flügel teilen ihn -> Flügel per Probe klären
        mapIDs     = nil,   -- TODO aus /fdgprobe
        zoneNames  = { "Scharlachrotes Kloster", "Scarlet Monastery" },
    },
    notes = "Tür ist verschlossen: Scharlachroter Schlüssel (Bibliothek) oder Schurke. Erst Schiff und Seitenräume leeren, dann Mograine.",
    steps = {
        {
            id = 1,
            type = "move",
            text = "Im Klostergebäude die Treppe hoch bis ans Ende der Eingangshalle. Dort die LINKE der zwei verschlossenen Türen.",
            hint = "Schlüssel aus der Bibliothek nötig (oder Schurke).",
            uncertain = "Ein Classic-Guide vertauscht links/rechts. Passt es nicht: andere verschlossene Tür.",
            verified = false,
        },
        {
            id = 2,
            type = "move",
            text = "Nach dem Portal in den Kathedralenhof. Eine Seite wählen (links ODER rechts) und am Rand entlang Richtung Kathedralentreppe vorarbeiten.",
            hint = "Patrouillen im Hof beobachten, erst ziehen wenn sie weggelaufen sind.",
            uncertain = "Quellen nennen keine feste Seite. Gewählte Seite im Bearbeiten-Modus eintragen.",
            verified = false,
        },
        {
            id = 3,
            type = "move",
            text = "Am Ende des Hofs die Treppe hoch und durch das große Portal ins Kirchenschiff.",
            verified = false,
        },
        {
            id = 4,
            type = "move",
            text = "Kirchenschiff: Gruppen zwischen den Bänken einzeln zu dir ziehen, im Mittelgang Richtung Altar vorarbeiten. Mograine am Altar NICHT anziehen!",
            hint = "Übrig gebliebene Gegner im Raum helfen später Mograine.",
            verified = false,
        },
        {
            id = 5,
            type = "move",
            text = "Seitenräume rechts leeren. Im Raum rechts vom Altar geht es zu Fairbanks.",
            hint = "Classic-Route: erst Schiff, dann rechte Seite mit Fairbanks, dann linke Seite.",
            verified = false,
        },
        {
            id = 6,
            type = "boss",
            text = "Fairbanks (optional): im Nebenraum rechts vom Altar die Fackel an der Wand anklicken. Eine Geheimtür öffnet sich, dahinter steht er.",
            boss = "Hochinquisitor Fairbanks",
            optional = true,
            uncertain = "Quellen: 'Nebenraum rechts vom Altar' vs. 'Fackel an der Nordwand in einer Sackgasse'. Ob Fairbanks in Forever existiert, ist nicht bestätigt.",
            verified = false,
        },
        {
            id = 7,
            type = "move",
            text = "Seitenräume links leeren. Danach muss die ganze Kathedrale bis auf Mograine leer sein.",
            verified = false,
        },
        {
            id = 8,
            type = "boss",
            text = "Scharlachroter Kommandant Mograine am Altar. Erst ziehen, wenn alles leer ist.",
            boss = "Scharlachroter Kommandant Mograine",
            hint = "Nach seinem Tod kommt Weißsträhne - Leben/Mana nicht unten lassen.",
            verified = false,
        },
        {
            id = 9,
            type = "boss",
            text = "Hochinquisitorin Weißsträhne kommt aus der Tür hinter dem Altar und belebt Mograine wieder. Weißsträhne zuerst töten, dann Mograine.",
            boss = "Hochinquisitorin Weißsträhne",
            hint = "Sie kann die Gruppe einschlaefern, bevor sie Mograine wiederbelebt.",
            verified = false,
        },
        {
            id = 10,
            type = "quest",
            questID = 1048,
            faction = "Horde",
            text = "Into the Scarlet Monastery: Mograine und Weißsträhne sind Ziele.",
            uncertain = "ID 1048 auf Wowhead Forever gelistet. Quellen uneinig, ob Weißsträhne oder Doan/Loksey zur Zielliste gehören.",
            verified = false,
        },
        {
            id = 11,
            type = "quest",
            questID = 1053,
            faction = "Alliance",
            text = "In the Name of the Light: Mograine und Weißsträhne sind Ziele.",
            uncertain = "Quest-ID aus Classic, in Forever nicht geprüft.",
            verified = false,
        },
    },
})
