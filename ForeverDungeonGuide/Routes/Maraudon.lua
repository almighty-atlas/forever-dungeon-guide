-- Maraudon
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://www.wowhead.com/forever/guide/maraudon-dungeon-overview-location-rewards
--   https://wowforever.be/guides/dungeons/maraudon/guide/
--   https://wow.gg/guides/maraudon
--   https://classicwowforever.com/dungeons/maraudon/
--   https://wowhandbook.com/zones/dungeons/maraudon/
--   https://www.wowhead.com/classic/guide/maraudon-dungeon-strategy-wow-classic (Classic)
--   https://wowpedia.fandom.com/wiki/Maraudon (Classic)
--
-- Stand: Entwurf. Alle Schritte unverifiziert. Ein Classic-Guide vertauscht die Seiten
-- (lila/orange); Forever-Guides sagen: orange = Noxxion/Razorlash, lila = Vyletongue.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "MARAUDON",
    version = 1,
    name  = "Maraudon",
    level = "45-52",
    match = { instanceID = 349, zoneNames = { "Maraudon" } },
    notes = "Zwei Außenflügel (orange, lila), die sich an den Giftfällen treffen. Das Zepter von Celebras ist eine Abkürzung ins Innere.",
    steps = {
        { id = 1, type = "move", text = "Eingang im Tal der Speere im Westen von Desolace (ca. 29.5, 57.8). Hinter einer Steintür teilt sich der Weg zu einem orangen und einem lila Portal.", verified = false },
        { id = 2, type = "move", text = "Zuerst den orangen Flügel (Foulspore Cavern): Pflanzen und Elementare.", subzone = "Foulspore Cavern", verified = false },
        { id = 3, type = "boss", text = "Noxxion im orangen Flügel.", boss = "Noxxion", verified = false },
        { id = 4, type = "boss", text = "Razorlash (optional) im orangen Flügel.", boss = "Razorlash", optional = true, verified = false },
        { id = 5, type = "move", text = "Zurück zur Gabelung und in den lila Flügel (Wicked Grotto): Dämonen und Satyrn.", subzone = "Wicked Grotto", verified = false },
        { id = 6, type = "boss", text = "Tinkerer Gizlock im lila Flügel.", boss = "Tinkerer Gizlock",
          uncertain = "Ein Classic-Guide verortet Gizlock im Inneren auf dem Weg zu Theradras.", verified = false },
        { id = 7, type = "boss", text = "Lord Vyletongue am Ende des lila Flügels.", boss = "Lord Vyletongue", verified = false },
        { id = 8, type = "move", text = "Beide Flügel treffen sich an den Giftfällen (Poison Falls). Oben patrouilliert selten Meshlok the Harvester.", subzone = "Poison Falls", verified = false },
        { id = 9, type = "boss", text = "Unterhalb der Fälle: Celebras the Cursed.", boss = "Celebras the Cursed",
          hint = "Danach entsteht über eine Questreihe das Zepter von Celebras (Abkürzung für spätere Runs).", verified = false },
        { id = 10, type = "move", text = "Hinunter in das innere Maraudon (Earth Song Falls).", subzone = "Earth Song Falls", verified = false },
        { id = 11, type = "boss", text = "Landslide auf dem Weg nach unten.", boss = "Landslide", uncertain = "Nur aus Classic-Quellen.", verified = false },
        { id = 12, type = "boss", text = "Rotgrip im Wasser auf dem Weg nach unten.", boss = "Rotgrip", uncertain = "Nur aus Classic-Quellen.", verified = false },
        { id = 13, type = "boss", text = "Prinzessin Theradras an Zaetars Grab, Endboss.", boss = "Prinzessin Theradras", subzone = "Zaetar's Grave", verified = false },
    },
})
