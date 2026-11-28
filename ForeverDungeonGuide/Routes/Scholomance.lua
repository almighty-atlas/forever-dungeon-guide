-- Scholomance
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://wowforever.be/guides/dungeons/scholomance/guide/
--   https://wow.gg/guides/scholomance
--   https://wowforever.gg/en/guides/dungeons-level-30-60/scholomance/
--   https://wowforeverguides.com/dungeons/scholomance
--   https://warcraftmaps.com/guides/scholomance-guide
--   https://mmonster.co/wow-forever/guides/dungeons/scholomance
--
-- Stand: Entwurf. Alle Schritte unverifiziert. Raumzuordnung der Bosse uneinig.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "SCHOLOMANCE",
    name  = "Scholomance",
    level = "58-60",
    match = { instanceID = 289, zoneNames = { "Scholomance" } },
    notes = "Eintritt nur mit dem Skelettschlüssel. Gandling erscheint, wenn alle sechs Räume der Barov-Gruft komplett leer sind.",
    steps = {
        { type = "move", text = "Eingang auf der Insel Caer Darrow in den Westlichen Pestländern. Tür mit dem Skelettschlüssel öffnen.",
          uncertain = "Lage aus Classic-Wissen.", verified = false },
        { type = "boss", text = "Kirtonos der Herold auf dem Balkon: mit 'Blood of Innocents' am Kohlenbecken der Veranda beschwören.", boss = "Kirtonos der Herold", optional = true, verified = false },
        { type = "boss", text = "Jandice Barov.", boss = "Jandice Barov",
          uncertain = "Ort uneinig: 'unter einer Fackel an der Südwand im Raum mit den Pestwelpen' vs. 'oberes Studierzimmer'.", verified = false },
        { type = "boss", text = "Rattlegore im Keller. Droppt den Schlüssel zum Beobachtungsraum.", boss = "Rattlegore", verified = false },
        { type = "boss", text = "Beobachtungsraum (braucht eine Quest): Marduk Blackpool und Vectus.", boss = "Marduk & Vectus", optional = true, verified = false },
        { type = "boss", text = "Ras Frostraunen im Alchemielabor.", boss = "Ras Frostraunen", verified = false },
        { type = "move", text = "Barov-Gruft: sechs Räume mit je einem Boss, Reihenfolge egal. Jeden Raum KOMPLETT leeren, nicht nur den Boss.",
          hint = "Classic-Bosse dort: Lady Illucia Barov, Lord Alexei Barov, Instructor Malicia, Doctor Theolen Krastinov, Lorekeeper Polkelt, The Ravenian.",
          uncertain = "Bossnamen der Gruft aus Classic-Wissen.", verified = false },
        { type = "boss", text = "Dunkelmeister Gandling erscheint, wenn alle sechs Räume leer sind. Endboss.", boss = "Dunkelmeister Gandling", verified = false },
    },
})
