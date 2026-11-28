-- Hall of Thanes (neu in WoW Forever, unter Eisenschmiede)
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://www.warcrafttavern.com/forever/guides/hall-of-thanes/
--   https://www.wowhead.com/forever/news/the-hall-of-thanes-new-dungeon-walkthrough-for-wow-forever-382991
--   https://forg.gg/en/forever/dungeons/hall-of-thanes
--   https://www.gametruth.com/guides/wow-forever-hall-of-thanes-dungeon-guide/
--   https://conquestcapped.com/guides/wow-forever/wow-forever-hall-of-thanes-guide/
--   (verworfen: wowforever.games nennt völlig andere Bosse, widerspricht allen anderen)
--
-- Neuer Forever-Dungeon. Deutscher Name unbekannt -> englisch.
-- Stand: Entwurf. Alle Schritte unverifiziert.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "HALL_OF_THANES",
    name  = "Hall of Thanes",
    level = "13-20",
    match = { zoneNames = { "Hall of Thanes" } },
    notes = "Linearer Weg mit vier Bossen. Allianz: Für die volle Questreihe die Dark Iron Map aus dem Südosten von Dun Morogh mitnehmen.",
    steps = {
        { type = "move", text = "In Eisenschmiede zum Hohen Sitz: gleich beim Hineingehen die offene Tür LINKS. Den Gang hinunter ins alte Eisenschmiede, über die Brücke zum Portal.", verified = false },
        { type = "move", text = "Erste große Halle: Anvilmar's Rest. Zuerst die Geistergruppen an den Rändern leeren.", subzone = "Anvilmar's Rest", verified = false },
        { type = "boss", text = "Faldrim Anvilmar: ziehen, wenn er allein vorbeiläuft.", boss = "Faldrim Anvilmar", verified = false },
        { type = "move", text = "Durch den natürlichen Höhlengang weiter.", verified = false },
        { type = "boss", text = "Magmatus.", boss = "Magmatus", hint = "Zuerst den Beschwörer töten. Magmatus von der Gruppe weg tanken.", verified = false },
        { type = "move", text = "Weiter in die Säulenhalle.", verified = false },
        { type = "boss", text = "Plunder in der Säulenhalle.", boss = "Plunder",
          hint = "Rückstoß: so stehen, dass niemand in eine Trash-Gruppe geschleudert wird.", verified = false },
        { type = "move", text = "Nördlich der Säulenhalle über die Brücke zur Reliquienkammer der Könige.", subzone = "Reliquary of Kings", verified = false },
        { type = "boss", text = "Durgen Dirgehammer, Endboss. Nur den Trash an den Rändern leeren, NICHT die Steingolems.", boss = "Durgen Dirgehammer",
          hint = "Die Golems ziehen den Boss mit. Er wirkt Furcht. Sein Kopf ist das Dungeon-Questziel.", verified = false },
    },
})
