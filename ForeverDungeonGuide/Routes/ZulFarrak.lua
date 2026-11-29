-- Zul'Farrak
--
-- Quellen (abgeglichen per Websuche 2026-11-28, Seiten selbst nicht direkt abrufbar):
--   https://www.warcrafttavern.com/forever/guides/zulfarrak/
--   https://wowforever.be/guides/dungeons/zul-farrak/guide/
--   https://wow.gg/guides/zulfarrak
--   https://wowf.io/en/dungeons/zul-farrak/guide
--   https://wowcalc.net/en/forever/guides/dungeons/zul-farrak
--   https://wowforeverguides.com/dungeons/zul-farrak
--   https://wowhandbook.com/zones/dungeons/zulfarrak/
--
-- Raumnamen im Text sind frei übersetzt.
-- Stand: Entwurf. Alle Schritte unverifiziert. Bosse sind in fast beliebiger
-- Reihenfolge machbar; links/rechts auf dem Platz ist in den Quellen uneinheitlich.
-- Quest-IDs unbekannt -> Quests nur als Tipp; im Spiel per "Ändern" als Quest-Schritt eintragen.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "ZULFARRAK",
    version = 1,
    name  = "Zul'Farrak",
    level = "44-54",
    match = {
        instanceID = 209,   -- Classic-Wert, per Export-Diagnose prüfen
        mapIDs     = nil,
        zoneNames  = { "Zul'Farrak" },
    },
    notes = "Für Gahz'rilla braucht jemand den Schlägel von Zul'Farrak. Beim Treppen-Event darf Weegli nicht sterben.",
    steps = {
        {
            id = 1,
            type = "move",
            text = "Eingang im Nordwesten von Tanaris am Ende einer Schlucht nordwestlich von Gadgetzan (ca. 39, 20).",
            verified = false,
        },
        {
            id = 2,
            type = "move",
            text = "Nach dem Portal: offener Platz. Zuerst nach rechts/Osten (Theka, Antu'sul, Zum'rah), später nach links/Westen zum heiligen Teich.",
            uncertain = "Links/rechts ist in den Quellen uneinheitlich - im Spiel prüfen.",
            verified = false,
        },
        {
            id = 3,
            type = "boss",
            text = "Antu'sul in der Basiliskengrube. Zugang durch eine rissige Wand rechts, kurz vor Thekas Raum.",
            boss = "Antu'sul",
            uncertain = "Ein Guide verortet die Grube 'neben dem Eingang'.",
            verified = false,
        },
        {
            id = 4,
            type = "boss",
            text = "Theka der Märtyrer. Vorher die Gegner rund um ihn leeren.",
            boss = "Theka der Märtyrer",
            verified = false,
        },
        {
            id = 5,
            type = "boss",
            text = "Hexendoktor Zum'rah auf dem Friedhof.",
            boss = "Hexendoktor Zum'rah",
            hint = "Er lässt Zombies aus den Gräbern steigen. Vor dem Öffnen von Gräbern mit der Gruppe absprechen.",
            verified = false,
        },
        {
            id = 6,
            type = "move",
            text = "Zurück über den Platz auf die andere Seite zum heiligen Teich.",
            verified = false,
        },
        {
            id = 7,
            type = "boss",
            text = "Hydromantin Velratha bewacht den Teich-Hof.",
            boss = "Hydromantin Velratha",
            verified = false,
        },
        {
            id = 8,
            type = "boss",
            text = "Gahz'rilla: mit dem Schlägel von Zul'Farrak den Gong am Ende des Teichs schlagen.",
            boss = "Gahz'rilla",
            optional = true,
            hint = "Sein Schlag wirft alle in die Luft: im Wasser oder an Wand/Ruine links vom Eingangsbogen kämpfen.",
            verified = false,
        },
        {
            id = 9,
            type = "move",
            text = "Zur Pyramide. Oben steht der Sandfury-Scharfrichter neben den Käfigen.",
            verified = false,
        },
        {
            id = 10,
            type = "boss",
            text = "Scharfrichter oben auf der Pyramide töten, Schlüssel looten, Käfige öffnen (Sergeant Bly, Weegli und Crew).",
            boss = "Sandfury Executioner",
            verified = false,
        },
        {
            id = 11,
            type = "move",
            text = "Treppen-Event: Trolle stürmen von allen Seiten die Treppen hoch. Oben zusammenbleiben und halten.",
            hint = "Weegli am Leben halten, sonst gibt es keinen Weg zum Häuptling.",
            verified = false,
        },
        {
            id = 12,
            type = "boss",
            text = "Zum Schluss der Wellen: Nekrum Gutchewer und Schattenpriester Sezz'ziz.",
            boss = "Nekrum & Sezz'ziz",
            verified = false,
        },
        {
            id = 13,
            type = "move",
            text = "ZUERST Weegli ansprechen: Er sprengt die obere Tür zu Häuptling Ukorz. Erst danach Bly ansprechen.",
            verified = false,
        },
        {
            id = 14,
            type = "boss",
            text = "Bly und seine Crew werden feindlich: zuerst Heilerin Murta Grimgut, dann Oro Eyegouge und Raven, Bly zuletzt.",
            boss = "Sergeant Bly",
            verified = false,
        },
        {
            id = 15,
            type = "boss",
            text = "Durch die gesprengte Tür hinauf: Häuptling Ukorz Sandscalp und Ruuzlu, Endboss.",
            boss = "Häuptling Ukorz Sandscalp",
            verified = false,
        },
    },
})
