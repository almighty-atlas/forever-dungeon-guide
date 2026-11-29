-- Der Tempel von Atal'Hakkar (Versunkener Tempel)
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://wow.gg/guides/the-temple-of-atalhakkar
--   https://wowforeverguides.com/dungeons/sunken-temple
--   https://wowhandbook.com/zones/dungeons/temple-of-atalhakkar/
--   https://www.magicgameworld.com/wow-forever-secret-of-the-circle-guide-sunken-temple-statue-order/
--   https://www.theclick.gg/wow-forever-sunken-temple-statue-order/
--   https://www.wow-pro.com/45-53-james-guide-to-the-sunken-temple-aka-the-temple-of-atalhakkar/ (Classic)
--
-- Stand: Entwurf. Alle Schritte unverifiziert. Statuen-Reihenfolge in allen Quellen gleich;
-- die Bossreihenfolge danach ist uneinheitlich.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "SUNKEN_TEMPLE",
    version = 1,
    name  = "Der Tempel von Atal'Hakkar",
    short = "Versunkener Tempel",
    level = "50-55",
    match = { instanceID = 109, zoneNames = { "Der Tempel von Atal'Hakkar", "Tempel von Atal'Hakkar", "Versunkener Tempel", "The Temple of Atal'Hakkar", "Sunken Temple" } },
    notes = "Statuen-Reihenfolge: Süd, Nord, Südwest, Südost, Nordwest, Nordost. Richtung nach Lage im Ring, nicht nach Blickrichtung.",
    steps = {
        { id = 1, type = "move", text = "Im Sumpf der Trauer über den See zum Tempel schwimmen, an der Südseite die Treppe hinunter.", verified = false },
        { id = 2, type = "move", text = "Auf die Balkone rund um die Grube. Dort stehen die Statuen.", verified = false },
        { id = 3, type = "move", text = "Statuen anklicken in dieser Reihenfolge: Süd, Nord, Südwest, Südost, Nordwest, Nordost. Richtig aktivierte Statuen leuchten grün.", verified = false },
        { id = 4, type = "boss", text = "Atal'alarion erscheint nach der letzten Statue.", boss = "Atal'alarion", verified = false },
        { id = 5, type = "move", text = "Die sechs Trollwächter auf den Balkonen/Vorsprüngen töten.", verified = false },
        { id = 6, type = "boss", text = "Jammal'an der Prophet und Ogom der Elende (obere Ebene).", boss = "Jammal'an & Ogom", verified = false },
        { id = 7, type = "boss", text = "Grüne Drachen in der unteren Halle: Dreamscythe und Weaver.", boss = "Dreamscythe & Weaver", verified = false },
        { id = 8, type = "boss", text = "Avatar von Hakkar im Blutsanktum (mit dem Ei von Hakkar, Quest 'The God Hakkar').", boss = "Avatar von Hakkar", optional = true,
          uncertain = "Position in der Reihenfolge uneinig.", verified = false },
        { id = 9, type = "boss", text = "Morphaz und Hazzas.", boss = "Morphaz & Hazzas", verified = false },
        { id = 10, type = "boss", text = "Schatten von Eranikus, Endboss.", boss = "Schatten von Eranikus", verified = false },
    },
})
