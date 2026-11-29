-- Die Höhlen des Wehklagens (Wailing Caverns)
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://www.wowhead.com/forever/guide/wailing-caverns-dungeon-overview-location-rewards
--   https://wow.gg/guides/wailing-caverns
--   https://wowforeverguides.com/dungeons/wailing-caverns
--   https://wowhandbook.com/zones/dungeons/wailing-caverns/
--   https://expcarry.com/wow-forever-wailing-caverns-guide
--   https://mmonster.co/wow-forever/guides/dungeons/wailing-caverns
--
-- Stand: Entwurf. Alle Schritte unverifiziert. Reihenfolge der Nebenbosse je nach Quelle verschieden.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "WC",
    version = 1,
    name  = "Die Höhlen des Wehklagens",
    short = "Höhlen des Wehklagens",
    level = "15-24",
    match = { instanceID = 43, zoneNames = { "Die Höhlen des Wehklagens", "Höhlen des Wehklagens", "Wailing Caverns" } },
    notes = "Ziel: alle vier Giftzahnfürsten (Anacondra, Cobrahn, Pythas, Serpentis), dann Naralex-Event. Kresh, Skum und Verdan sind optional.",
    steps = {
        { id = 1, type = "move", text = "Eingang im Nördlichen Brachland: Höhle im Berg über der Oase. Nach dem Portal steht gleich der Jünger von Naralex.",
          hint = "Den Jünger erst am Ende ansprechen.", uncertain = "Eingangsbeschreibung aus Classic-Wissen.", verified = false },
        { id = 2, type = "boss", text = "Lady Anacondra in der ersten großen Höhle.", boss = "Lady Anacondra", verified = false },
        { id = 3, type = "boss", text = "Kresh (Schildkröte) in den Wasserbecken, falls er dir begegnet.", boss = "Kresh", optional = true, verified = false },
        { id = 4, type = "move", text = "Den westlichen Zweig nehmen: den langen Gang nach Westen.", verified = false },
        { id = 5, type = "boss", text = "Lord Cobrahn am Ende des Westzweigs.", boss = "Lord Cobrahn", verified = false },
        { id = 6, type = "move", text = "Zurück zur Kreuzung, an der Lord Pythas mit Patrouillen wartet.", verified = false },
        { id = 7, type = "boss", text = "Lord Pythas an der Kreuzung.", boss = "Lord Pythas", verified = false },
        { id = 8, type = "boss", text = "Skum (optional) auf dem Weg durch den Ostteil.", boss = "Skum", optional = true, verified = false },
        { id = 9, type = "boss", text = "Lord Serpentis im Ostteil der Höhlen.", boss = "Lord Serpentis", verified = false },
        { id = 10, type = "boss", text = "Verdan der Ewiglebende (optional) im Ostteil.", boss = "Verdan der Ewiglebende", optional = true,
          hint = "Seltener Gegner unterwegs möglich: Deviate Faerie Dragon.", verified = false },
        { id = 11, type = "move", text = "Ende der Ostschleife: Ein Wasserfall bringt euch nach unten, nahe dem Eingang.", verified = false },
        { id = 12, type = "move", text = "Zurück zum Jünger von Naralex am Eingang und das Event starten. Ihn durch die Wellen beschützen.", verified = false },
        { id = 13, type = "boss", text = "Mutanus der Verschlinger erscheint am Ende des Rituals.", boss = "Mutanus der Verschlinger", verified = false },
    },
})
