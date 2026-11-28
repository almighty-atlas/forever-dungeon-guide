-- Die Todesminen (The Deadmines)
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://www.warcrafttavern.com/forever/guides/the-deadmines/
--   https://wowf.io/en/dungeons/deadmines/guide
--   https://wowforeverinfo.com/guides/deadmines/
--   https://wowforeverguides.com/dungeons/the-deadmines
--   https://lfcarry.com/guides/wow-forever-deadmines
--   https://wowhandbook.com/zones/dungeons/deadmines/
--
-- Laut einem Guide gegenüber Classic nur Belohnungen geändert und eine Quest neu.
-- Stand: Entwurf. Alle Schritte unverifiziert.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "DEADMINES",
    name  = "Die Todesminen",
    short = "Todesminen",
    level = "17-26",
    match = { instanceID = 36, zoneNames = { "Die Todesminen", "Todesminen", "The Deadmines" } },
    notes = "Allianz-Quests u. a. 'The Defias Brotherhood' (VanCleefs Kopf). Quest-IDs unbekannt.",
    steps = {
        { type = "move", text = "Eingang in Mondbruch (Westfall): im großen Gebäude den Minenschacht hinunter.",
          uncertain = "Eingangsbeschreibung aus Classic-Wissen.", verified = false },
        { type = "move", text = "Nach dem Portal den Minengängen folgen.", verified = false },
        { type = "boss", text = "Rhahk'Zor: sein Tod öffnet das erste Tor.", boss = "Rhahk'Zor", verified = false },
        { type = "boss", text = "Minenarbeiter Johnson (selten) in den Gängen.", boss = "Minenarbeiter Johnson", optional = true, verified = false },
        { type = "boss", text = "Sneed mit seinem Schredder: Erst den Schredder, dann Sneed. Danach öffnet sich das nächste Tor.", boss = "Sneed", verified = false },
        { type = "boss", text = "Gilnid in der Goblin-Gießerei.", boss = "Gilnid", verified = false },
        { type = "move", text = "Zum großen Tor der Bucht: Es wird mit einer Kanone (oder per Schlossknacken) geöffnet.",
          uncertain = "Ablauf am Kanonentor in Forever nicht bestätigt.", verified = false },
        { type = "move", text = "In die Bucht mit dem Kriegsschiff (Ironclad Cove).", subzone = "Ironclad Cove", verified = false },
        { type = "boss", text = "Mr. Smite nahe der Planke zum Schiff.", boss = "Mr. Smite", hint = "Bei 66 % und 33 % betäubt er die Gruppe kurz.", verified = false },
        { type = "boss", text = "Kapitän Grünhaut auf dem oberen Deck.", boss = "Kapitän Grünhaut", verified = false },
        { type = "boss", text = "Edwin VanCleef in der Kapitänskajüte ganz oben.", boss = "Edwin VanCleef",
          hint = "Ruft bei etwa 50 % Helfer. Allianz: Kopf für 'The Defias Brotherhood' looten.", verified = false },
        { type = "boss", text = "Krümel (Cookie) auf einem unteren Deck hinten, oft auf dem Rückweg.", boss = "Krümel", optional = true, verified = false },
    },
})
