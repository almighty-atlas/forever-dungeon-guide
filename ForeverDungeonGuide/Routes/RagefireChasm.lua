-- Flammenschlund (Ragefire Chasm)
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://wowforeverinfo.com/guides/ragefire-chasm/
--   https://wowhandbook.com/zones/dungeons/ragefire-chasm/
--   https://www.warcrafttavern.com/wow-classic/guides/ragefire-chasm/ (Classic)
--   https://almarsguides.com/wow/instances/classic/ragefirechasm/ (Classic)
--   https://warcraft.wiki.gg/wiki/Ragefire_Chasm_(Classic) (Classic)
--
-- Stand: Entwurf. Alle Schritte unverifiziert. Quest-IDs unbekannt -> Quests nur als Tipp.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "RFC",
    version = 1,
    name  = "Der Flammenschlund",
    short = "Flammenschlund",
    level = "13-18",
    match = { instanceID = 389, zoneNames = { "Der Flammenschlund", "Flammenschlund", "Ragefire Chasm" } },
    notes = "Eingang in Orgrimmar (Kluft der Schatten). Horde-Quest 'Hidden Enemies' (Thrall): Jergosh und Bazzalan töten.",
    steps = {
        { id = 1, type = "move", text = "Eingang in Orgrimmar in der Kluft der Schatten. Nach dem Portal dem Gang nach unten folgen.", verified = false },
        { id = 2, type = "boss", text = "Oggleflint: im Raum an der ersten Abzweigung rechts.", boss = "Oggleflint", verified = false },
        { id = 3, type = "move", text = "Zurück auf den Hauptweg und weiter in die große Lavahöhle.", verified = false },
        { id = 4, type = "boss", text = "Taragaman der Hungerleider auf dem Plateau in der großen Lavahöhle.", boss = "Taragaman der Hungerleider", verified = false },
        { id = 5, type = "move", text = "Weiter bis ans Ende einer Höhle: Zuerst die Wachen der Brennenden Klinge davor leeren.", verified = false },
        { id = 6, type = "boss", text = "Jergosh der Herbeirufer am Ende der Höhle.", boss = "Jergosh der Herbeirufer", hint = "Quest 'Hidden Enemies' (Horde).",
          uncertain = "Ein Guide widerspricht sich, ob Jergosh oder Bazzalan zuerst.", verified = false },
        { id = 7, type = "boss", text = "Bazzalan: die Rampe in Jergoshs Raum hinauf.", boss = "Bazzalan", hint = "Liegt abseits - nur nötig für 'Hidden Enemies'.", optional = true, verified = false },
    },
})
