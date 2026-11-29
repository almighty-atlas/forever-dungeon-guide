-- Obere Schwarzfelsspitze (Upper Blackrock Spire)
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://wowforever.be/guides/dungeons/upper-blackrock-spire/guide/
--   https://wowforeverguides.com/dungeons/upper-blackrock-spire
--   https://forg.gg/en/forever/dungeons/upper-blackrock-spire
--   https://wowhandbook.com/zones/dungeons/blackrock-spire/
--   https://leprestore.com/guides/world-of-warcraft-forever/wow-forever-upper-blackrock-spire-guide/
--   https://www.icy-veins.com/wow-classic/upper-blackrock-spire-guide (Classic)
--
-- Stand: Entwurf. Alle Schritte unverifiziert.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "UBRS",
    version = 1,
    name  = "Obere Schwarzfelsspitze",
    short = "Schwarzfelsspitze oben",
    level = "58-60",
    match = { instanceID = 229, zoneNames = { "Schwarzfelsspitze", "Obere Schwarzfelsspitze", "Blackrock Spire", "Upper Blackrock Spire" } },
    notes = "Ein Gruppenmitglied braucht das Siegel des Aufstiegs (3 Edelsteine aus der Unteren Spitze, geschmiedet bei Emberstrife in den Düstermarschen).",
    steps = {
        { id = 1, type = "move", text = "In der Unteren Spitze zur großen oberen Tür: Wer das Siegel hat, öffnet sie.", uncertain = "Lage der Tür aus Classic-Wissen.", verified = false },
        { id = 2, type = "boss", text = "Pyroguard Emberseer: Feuerschaden stoppen (Event mit den Orb-Wächtern).", boss = "Pyroguard Emberseer", verified = false },
        { id = 3, type = "boss", text = "Solakar Flamewreath (optional): Ereignis in der Brutstätte.", boss = "Solakar Flamewreath", optional = true, verified = false },
        { id = 4, type = "boss", text = "Goraluk Anvilcrack und Jed Runewatcher (beide optional).", boss = "Goraluk & Jed", optional = true, verified = false },
        { id = 5, type = "boss", text = "Arena: erst Gyth, dann Kriegshäuptling Rend Schwarzfaust. Durchhalten!", boss = "Rend Schwarzfaust", verified = false },
        { id = 6, type = "boss", text = "Die Bestie.", boss = "Die Bestie", verified = false },
        { id = 7, type = "boss", text = "General Drakkisath, Endboss.", boss = "General Drakkisath", verified = false },
        { id = 8, type = "boss", text = "Lord Valthalak (nur per Quest beschworen).", boss = "Lord Valthalak", optional = true, verified = false },
    },
})
