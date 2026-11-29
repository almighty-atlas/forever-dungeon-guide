-- Schwarzfelstiefen (Blackrock Depths)
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://www.wowhead.com/forever/guide/blackrock-depths-dungeon-overview-location-rewards
--   https://forg.gg/en/forever/dungeons/blackrock-depths
--   https://wowhandbook.com/zones/dungeons/blackrock-depths/
--   https://leprestore.com/guides/world-of-warcraft-forever/wow-forever-blackrock-depths-guide/
--   https://expcarry.com/wow-forever-brd-keys-quest-routes-bosses
--   https://www.wow-pro.com/48-60-james-blackrock-depths-guide-brd/ (Classic)
--
-- Sehr großer Dungeon. Keine Quelle liefert eine vollständige Schritt-für-Schritt-Route;
-- Raumabfolge daher teils aus Classic-Wissen (markiert). Empfehlung der Guides: in zwei Runs teilen.
-- Stand: Entwurf. Alle Schritte unverifiziert.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "BRD",
    version = 1,
    name  = "Schwarzfelstiefen",
    level = "52-60",
    match = { instanceID = 230, zoneNames = { "Schwarzfelstiefen", "Blackrock Depths" } },
    notes = "Run 1: Gefängnis, Ring des Gesetzes, Schwarze Kammer, Fineous, Incendius, Bael'Gar (Schattenschmiede-Schlüssel). Run 2: Angerforge, Argelmach, Taverne, Imperator.",
    steps = {
        { id = 1, type = "move", text = "Im Schwarzfels (zwischen Sengender Schlucht und Brennender Steppe) die Kette hinunter zum Portal der Tiefen.",
          uncertain = "Weg im Schwarzfels aus Classic-Wissen.", verified = false },
        { id = 2, type = "boss", text = "Lord Roccor im Gang nach dem Eingang.", boss = "Lord Roccor", uncertain = "Ort aus Classic-Wissen.", verified = false },
        { id = 3, type = "move", text = "Ins Gefängnis (Detention Block): Zellen mit Gefangenen.", uncertain = "Aus Classic-Wissen.", verified = false },
        { id = 4, type = "boss", text = "Hochbefrager Gerstahn im Gefängnis.", boss = "Hochbefrager Gerstahn", uncertain = "Aus Classic-Wissen.", verified = false },
        { id = 5, type = "move", text = "Weiter zum Ring des Gesetzes. In die Arena laufen startet das Event.", verified = false },
        { id = 6, type = "boss", text = "Ring des Gesetzes: Wellen, dann ein zufälliger Champion (z. B. Gorosh, Grizzle, Eviscerator, Ok'thor, Anub'shiah).", boss = "Ring des Gesetzes", verified = false },
        { id = 7, type = "move", text = "Neben dem Ring: Schrein von Thaurissan mit dem Denkmal von Franclorn Forgewright.",
          hint = "Quest 'Dark Iron Legacy' gibt Franclorns Geist nur, solange du tot bist.", verified = false },
        { id = 8, type = "move", text = "Hinunter in die Schattenschmiede-Stadt. Die Schwarze Kammer ist optional.", verified = false },
        { id = 9, type = "boss", text = "Die Halle der Handwerker hinunter: Fineous Darkvire. Droppt Ironfel.", boss = "Fineous Darkvire", verified = false },
        { id = 10, type = "move", text = "Ironfel zurück am Denkmal von Franclorn ablegen: Belohnung ist der Schattenschmiede-Schlüssel.",
          hint = "Mit dem Schlüssel überspringen spätere Runs das ganze Gefängnis.", verified = false },
        { id = 11, type = "boss", text = "Lord Incendius am Schwarzen Amboss.", boss = "Lord Incendius", uncertain = "Ort aus Classic-Wissen.", verified = false },
        { id = 12, type = "boss", text = "Bael'Gar in der Lavahöhle.", boss = "Bael'Gar", uncertain = "Ort aus Classic-Wissen.", verified = false },
        { id = 13, type = "boss", text = "General Angerforge in der Garnison.", boss = "General Angerforge", verified = false },
        { id = 14, type = "boss", text = "Golemlord Argelmach in den Golemwerken.", boss = "Golemlord Argelmach", verified = false },
        { id = 15, type = "boss", text = "Taverne 'Zum Grimmigen Säufer': Hurley Blackbreath, Phalanx, Plugger Spazzring.", boss = "Grimmiger Säufer", optional = true,
          uncertain = "Deutscher Tavernenname aus Classic-Wissen.", verified = false },
        { id = 16, type = "boss", text = "Botschafter Flammenschlag in der Kammer der Verzauberung.", boss = "Botschafter Flammenschlag", verified = false },
        { id = 17, type = "boss", text = "Die Sieben im Grab der Beschwörer.", boss = "Die Sieben", optional = true, uncertain = "Aus Classic-Wissen.", verified = false },
        { id = 18, type = "boss", text = "Lyceum: Flammenwächter töten, mit ihren Fackeln beide Kohlenbecken entzünden, dann Magmus.", boss = "Magmus", verified = false },
        { id = 19, type = "boss", text = "Imperator Dagran Thaurissan im Thronsaal, mit Prinzessin Moira.", boss = "Imperator Dagran Thaurissan",
          hint = "Allianz-Quest: Moira nicht töten (Aus Classic-Wissen).", verified = false },
    },
})
