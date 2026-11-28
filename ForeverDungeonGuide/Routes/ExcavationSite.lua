-- Excavation Site: Wetlands (neu in WoW Forever, Sumpfland)
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://www.method.gg/wow-forever/dungeons/excavation-site-wetlands
--   https://www.warcrafttavern.com/forever/guides/excavation-site-wetlands/
--   https://wowhandbook.com/zones/dungeons/excavation-site-wetlands/
--   https://mmonerds.com/guides/excavation-site-guide-wow-forever/
--   https://conquestcapped.com/guides/wow-forever/wow-forever-excavation-site-wetlands-guide/
--
-- Neuer Forever-Dungeon. Deutscher Name unbekannt -> englisch.
-- Stand: Entwurf. Alle Schritte unverifiziert. Position von Highland Horror uneinig.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "EXCAVATION",
    name  = "Excavation Site: Wetlands",
    short = "Excavation Site",
    level = "26-33",
    match = { zoneNames = { "Excavation Site: Wetlands", "Excavation Site" } },
    notes = "Weitgehend linear: Bucht, Dickicht mit Raptoren, Grabungsstätte, am Ende der Titanen-Wächter.",
    steps = {
        { type = "move", text = "Eingang im Sumpfland über Whelgars Ausgrabungsstätte (ca. 47.7, 56.2).", verified = false },
        { type = "boss", text = "Saltspine in der Bucht.", boss = "Saltspine",
          hint = "Staubsturm senkt die Bedrohung des Tanks: Heiler und Fernkämpfer mehr als 10 Meter weg.", verified = false },
        { type = "move", text = "Weiter ins Stalker's Thicket voller Raptoren (hohes Gras).", subzone = "Stalker's Thicket", verified = false },
        { type = "boss", text = "Shadetooth erscheint erst, wenn die Thicket Matriarch im hohen Gras tot ist.", boss = "Shadetooth",
          hint = "Gilt als schwerster Kampf. Schrecklicher Schrei: Gefürchtete können ins Gras laufen und Gruppen ziehen.", verified = false },
        { type = "boss", text = "Highland Horror (abseits des Hauptwegs, nördlich der Lost Dig Site).", boss = "Highland Horror", optional = true,
          uncertain = "Quellen uneinig, ob dritter oder vierter Boss und ob auf dem Hauptweg.", verified = false },
        { type = "move", text = "Zum Ende der Grabung. Der Relic Guardian schläft: am Titanen-Steuerpult wecken.", verified = false },
        { type = "boss", text = "Relic Guardian, Endboss.", boss = "Relic Guardian",
          hint = "Ausrüstungs-Check. Betäubungen und Verlangsamung: Cooldowns bereithalten.", verified = false },
    },
})
