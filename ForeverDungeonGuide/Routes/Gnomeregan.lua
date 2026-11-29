-- Gnomeregan
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://www.warcrafttavern.com/forever/guides/gnomeregan/
--   https://www.method.gg/wow-forever/dungeons/gnomeregan
--   https://wowforeverinfo.com/guides/gnomeregan/
--   https://wowhandbook.com/zones/dungeons/gnomeregan/
--   https://www.icy-veins.com/wow-classic/gnomeregan-dungeon-guide (Classic)
--   https://www.wow-pro.com/28-35-gnomeregan-instance-guide/ (Classic)
--
-- Stand: Entwurf. Alle Schritte unverifiziert. Ort von Viscous Fallout uneinig.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "GNOMEREGAN",
    version = 1,
    name  = "Gnomeregan",
    level = "29-38",
    match = { instanceID = 90, zoneNames = { "Gnomeregan" } },
    notes = "Zwei Eingänge: Haupteingang (Dun Morogh) und Hintertür (braucht den Werkstattschlüssel von Elektrokutor 6000).",
    steps = {
        { id = 1, type = "move", text = "Haupteingang in Dun Morogh westlich von Eisenschmiede. Nach dem Aufzug links zum Portal.", verified = false },
        { id = 2, type = "move", text = "Im Dungeon am Ende des ersten linken Abzweigs: Blastmaster Emi Shortfuse ansprechen.", verified = false },
        { id = 3, type = "boss", text = "Emi-Event: ihr helfen, die Troggtunnel zu versiegeln. Danach erscheint Grubbis.", boss = "Grubbis", optional = true,
          hint = "Ein Guide nennt Grubbis optional.", verified = false },
        { id = 4, type = "boss", text = "Viscous Fallout.", boss = "Viscous Fallout",
          uncertain = "Quellen: 'Halle der Zahnräder' vs. 'Saubere Zone'.", verified = false },
        { id = 5, type = "move", text = "Weiter zur Startrampe (Launch Bay).", verified = false },
        { id = 6, type = "boss", text = "Elektrokutor 6000 auf der mittleren Plattform oben in der Startrampe. Droppt den Werkstattschlüssel.", boss = "Elektrokutor 6000", verified = false },
        { id = 7, type = "boss", text = "Crowd Pummeler 9-60 in den Ingenieurlaboren, nahe der Hintertür.", boss = "Crowd Pummeler 9-60", verified = false },
        { id = 8, type = "boss", text = "Dark Iron Ambassador (selten, nicht immer da).", boss = "Dark Iron Ambassador", optional = true, verified = false },
        { id = 9, type = "boss", text = "Robogenieur Thermaplugg, Endboss.", boss = "Robogenieur Thermaplugg",
          hint = "Ruft laufende Bomben: abfangen, bevor sie die Gruppe erreichen.", verified = false },
    },
})
