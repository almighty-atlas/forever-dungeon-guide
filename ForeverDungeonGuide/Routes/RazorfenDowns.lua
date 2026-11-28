-- Huegel der Klingenhauer (Razorfen Downs)
--
-- Quellen (abgeglichen per Websuche 2026-11-28, Seiten selbst nicht direkt abrufbar):
--   https://wowforever.be/guides/dungeons/razorfen-downs/guide/
--   https://wow.gg/guides/razorfen-downs
--   https://forg.gg/en/forever/dungeons/razorfen-downs
--   https://www.warcrafttavern.com/forever/guides/razorfen-downs/
--   https://wowforeverguides.com/dungeons/razorfen-downs
--   https://www.destructoid.com/wow-forever-razorfen-downs-quests-guide-after-agamaggan/
--   https://wowclassicdb.com/quest/3341 (Classic, Quest-ID)
--   https://almarsguides.com/WoW/Instances/Classic/RazorfenDowns/ (Classic)
--   https://www.wow-pro.com/35-42-aphids-guide-to-the-razorfen-downs/ (Classic)
--
-- Raumnamen im Text sind frei übersetzt; "subzone" enthält die englischen Namen
-- aus den Quellen. Deutsche Subzonen-Namen aus dem Probe-Log nachtragen.
-- Stand: Entwurf. Alle Schritte unverifiziert. Forever-Guides sagen, das Layout
-- entspreche Classic. Widersprueche: Lage von Belnistrasz, Richtung der Spirale.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "RFD",
    name  = "Hügel der Klingenhauer",
    level = "37-46",
    match = {
        instanceID = 129,   -- Classic-Wert, per Probe prüfen
        mapIDs     = nil,   -- TODO aus /fdgprobe
        zoneNames  = { "Hügel der Klingenhauer", "Hügel der Klingenhauer", "Razorfen Downs" },
    },
    notes = "Für das Belnistrasz-Event muss JEDES Gruppenmitglied vorher 'Scourge of the Downs' abgeschlossen haben.",
    steps = {
        {
            type = "move",
            text = "Nach dem Portal dem Tunnel Richtung Osten folgen.",
            verified = false,
        },
        {
            type = "move",
            text = "Erste Gabelung: LINKS halten, am leuchtenden Eber-Götzen vorbei.",
            hint = "Rechts geht es direkt zur Dornenspirale - kürzer, aber dort warten die schwersten Gruppen.",
            verified = false,
        },
        {
            type = "move",
            text = "Weiter zur Kammer des Rufers mit dem großen Gong. Raum vorher komplett leeren.",
            subzone = "The Caller's Chamber",
            verified = false,
        },
        {
            type = "boss",
            text = "Tuten'kash (optional): Gong anschlagen. 1. Mal: 8 Grabunholde (Tomb Fiends), 2. Mal: 4 Grabhäscher (Tomb Reavers), 3. Mal: Tuten'kash.",
            boss = "Tuten'kash",
            optional = true,
            hint = "Zwischen den Wellen regenerieren. Namen der Adds frei übersetzt.",
            verified = false,
        },
        {
            type = "move",
            text = "Weiter nach Osten zum Knochenhaufen: Gruppen tanzender Skelette.",
            hint = "Die letzte Skelettgruppe zieht Mordresh mit - vorher voll regenerieren.",
            subzone = "Bone Pile",
            verified = false,
        },
        {
            type = "boss",
            text = "Mordresh Feuerauge auf dem Knochenhaufen ganz im Osten.",
            boss = "Mordresh Feuerauge",
            subzone = "Bone Pile",
            verified = false,
        },
        {
            type = "move",
            text = "Belnistrasz ansprechen (Zellen nahe Mordresh). Zuerst 'Scourge of the Downs' annehmen und abgeben.",
            hint = "Ohne diese Vorquest startet 'Extinguishing the Idol' nicht.",
            uncertain = "Lage von Belnistrasz: 'Zellen nahe Mordresh' vs. andere Angabe in einem zweiten Guide.",
            verified = false,
        },
        {
            type = "quest",
            questID = 3525,
            text = "Extinguishing the Idol: Belnistrasz zum Eber-Götzen begleiten und während des Rituals beschützen. Am Ende das Kohlenbecken anklicken.",
            hint = "Mehrere Wellen, zuletzt Plaguemaw the Rotting.",
            uncertain = "Quest-ID aus Classic, in Forever nicht geprüft.",
            verified = false,
        },
        {
            type = "boss",
            text = "Plaguemaw the Rotting: letzte Welle des Belnistrasz-Events.",
            boss = "Plaguemaw the Rotting",
            optional = true,
            verified = false,
        },
        {
            type = "move",
            text = "Zurück nach Westen zum Anfang der Dornenspirale.",
            subzone = "Spiral of Thorns",
            verified = false,
        },
        {
            type = "boss",
            text = "Ragglesnout (selten): steht manchmal auf dem unteren Ring der Spirale.",
            boss = "Ragglesnout",
            optional = true,
            verified = false,
        },
        {
            type = "boss",
            text = "Vielfraß (Glutton) wartet auf dem Pfad der Spirale.",
            boss = "Vielfraß",
            subzone = "Spiral of Thorns",
            verified = false,
        },
        {
            type = "move",
            text = "Der Spirale bis ans Ende folgen, zu Amnennar beim Zelt.",
            uncertain = "Quellen uneinig: 'oben auf dem Hügel' vs. 'Spirale hinunter zur Mitte'. Richtung im Spiel eintragen.",
            verified = false,
        },
        {
            type = "boss",
            text = "Amnennar der Kältebringer, Endboss.",
            boss = "Amnennar der Kältebringer",
            hint = "Laut einem Guide so tanken, dass er Richtung Zelt schaut. Er ruft im Kampf Frostgeister - Adds einsammeln.",
            verified = false,
        },
        {
            type = "quest",
            questID = 3636,
            faction = "Alliance",
            text = "Bring the Light: erledigt mit Amnennars Tod.",
            uncertain = "Quest-ID aus Classic, in Forever nicht geprüft.",
            verified = false,
        },
        {
            type = "quest",
            questID = 3341,
            faction = "Horde",
            text = "Bring the End: Amnennars Schädel looten.",
            uncertain = "Quest-ID aus Classic (Classic-Datenbank), in Forever nicht geprüft.",
            verified = false,
        },
    },
})
