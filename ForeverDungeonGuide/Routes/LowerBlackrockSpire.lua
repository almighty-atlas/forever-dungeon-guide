-- Untere Schwarzfelsspitze (Lower Blackrock Spire)
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://wowforever.be/guides/dungeons/lower-blackrock-spire/guide/
--   https://wowf.io/en/dungeons/lower-blackrock-spire/guide
--   https://wow.gg/guides/lower-blackrock-spire
--   https://wowforeverguides.com/dungeons/lower-blackrock-spire
--   https://wowforever.gg/en/guides/dungeons-level-30-60/lower-blackrock-spire/
--   https://www.wowhead.com/classic/guide/lower-blackrock-spire-lbrs-dungeon-strategy-wow-classic (Classic)
--
-- Stand: Entwurf. Alle Schritte unverifiziert. Reihenfolge Vosh'gajin/Voone uneinig.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "LBRS",
    name  = "Untere Schwarzfelsspitze",
    short = "Schwarzfelsspitze unten",
    level = "55-60",
    match = { instanceID = 229, zoneNames = { "Schwarzfelsspitze", "Untere Schwarzfelsspitze", "Blackrock Spire", "Lower Blackrock Spire" } },
    notes = "Schlüssel-Run für die Obere Spitze: nur Omokk, Voone und Wyrmthalak (je ein Edelstein für das Siegel des Aufstiegs).",
    steps = {
        { type = "move", text = "Im Schwarzfels zum Portal der Schwarzfelsspitze (oberer Teil des Bergs).", uncertain = "Weg im Schwarzfels aus Classic-Wissen.", verified = false },
        { type = "boss", text = "Spirestone-Rares (selten): Butcher, Battle Lord, Lord Magus in den ersten Bereichen.", boss = "Spirestone-Rares", optional = true, verified = false },
        { type = "boss", text = "Hochlord Omokk bei den Ogern. Edelstein für das Siegel.", boss = "Hochlord Omokk", verified = false },
        { type = "boss", text = "Schattenjäger Vosh'gajin bei den Trollen, mit zwei Schattenpriestern.", boss = "Schattenjäger Vosh'gajin", verified = false },
        { type = "boss", text = "Kriegsmeister Voone. Edelstein für das Siegel.", boss = "Kriegsmeister Voone",
          uncertain = "Manche Guides machen Voone vor Vosh'gajin.", verified = false },
        { type = "boss", text = "Mother Smolderweb (Spinnen).", boss = "Mother Smolderweb", verified = false },
        { type = "boss", text = "Urok Doomhowl (Ereignis): mit Omokks Kopf am Tributhaufen beschwören. Erst kommen Oger-Wellen.", boss = "Urok Doomhowl", optional = true, verified = false },
        { type = "boss", text = "Quartiermeister Zigris.", boss = "Quartiermeister Zigris", verified = false },
        { type = "boss", text = "Halycon und danach Gizrul the Slavener.", boss = "Halycon & Gizrul", verified = false },
        { type = "boss", text = "Overlord Wyrmthalak, Endboss. Edelstein für das Siegel.", boss = "Overlord Wyrmthalak", verified = false },
    },
})
