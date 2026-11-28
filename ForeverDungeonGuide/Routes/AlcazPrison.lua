-- Alcaz Prison (neu in WoW Forever, Düstermarschen)
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://www.warcrafttavern.com/forever/guides/alcaz-island-prison/
--   https://wowforeverguides.com/dungeons/alcaz-prison
--   https://wowhandbook.com/zones/dungeons/alcaz-prison/
--   https://kami-labs.fr/en/wow-forever/prison-d-alcaz-wow-forever-boss-quetes-entree/
--   https://lfcarry.com/guides/wow-forever-alcaz-prison
--   https://conquestcapped.com/guides/wow-forever/wow-forever-alcaz-prison-guide/
--
-- Neuer Forever-Dungeon. Bossreihenfolge und Endboss in den Quellen uneinig.
-- Deutscher Name unbekannt -> englisch.
-- Stand: Entwurf. Alle Schritte unverifiziert.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "ALCAZ",
    name  = "Alcaz Prison",
    level = "48-53",
    match = { zoneNames = { "Alcaz Prison", "Alcaz Island Prison" } },
    notes = "Zwei Teile: Main Pavilion (Eingang) und Maximum Security Pavilion (letzte zwei Bosse). Commander Folkar ist Horde-Questgeber, kein Boss.",
    steps = {
        { type = "move", text = "Von Theramore die Küste nach Norden, zur Insel Alcaz schwimmen. Portal im Keller des Turms (ca. 75.3, 14.1).", verified = false },
        { type = "move", text = "Main Pavilion: Die rechte Seite beginnt mit verschlossenen Türen.", subzone = "Main Pavilion", verified = false },
        { type = "boss", text = "Overseer Wrex. Er hat den Schlüssel zur unteren Etage.", boss = "Overseer Wrex", verified = false },
        { type = "boss", text = "The Questioner: laut einem Guide früh töten, gleich nach Wrex (Fesselschlüssel).", boss = "The Questioner",
          uncertain = "Ein anderer Guide fand ihn zuletzt; Warcraft Tavern nennt ihn wegen einer Quest den eigentlichen Endboss.", verified = false },
        { type = "boss", text = "Tidemistress Ca'zass (Naga).", boss = "Tidemistress Ca'zass",
          hint = "Wer sie zieht, zieht laut einem Guide den ganzen Abschnitt mit.", uncertain = "Manche Gruppen machten sie vor Wrex.", verified = false },
        { type = "move", text = "Hinunter in den Maximum Security Pavilion.", subzone = "Maximum Security Pavilion", verified = false },
        { type = "boss", text = "Katerina the Cleaner.", boss = "Katerina the Cleaner", verified = false },
        { type = "boss", text = "Zarla Ober verwandelt sich in Blazeroar (Drache): Endboss der meisten Guides.", boss = "Blazeroar", verified = false },
    },
})
