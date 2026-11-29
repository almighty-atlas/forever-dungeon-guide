-- Tiefschwarze Grotte (Blackfathom Deeps)
--
-- Quellen (abgeglichen per Websuche 2026-11-28):
--   https://wowforever.be/guides/dungeons/blackfathom-deeps/guide/
--   https://wowf.io/en/dungeons/blackfathom-deeps/guide
--   https://wow.gg/guides/blackfathom-deeps
--   https://wowforeverguides.com/dungeons/blackfathom-deeps
--   https://lfcarry.com/guides/wow-forever-blackfathom-deeps
--   https://almarsguides.com/wow/instances/classic/BlackfathomDepths/ (Classic)
--
-- Stand: Entwurf. Alle Schritte unverifiziert.

local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id    = "BFD",
    version = 1,
    name  = "Tiefschwarze Grotte",
    level = "22-32",
    match = { instanceID = 48, zoneNames = { "Tiefschwarze Grotte", "Blackfathom Deeps" } },
    notes = "Viel Wasser: Unterwasserwege, Atemleiste beachten.",
    steps = {
        { id = 1, type = "move", text = "Eingang an der Küste des Eschentals (Zoram-Strand), unter Wasser in einem alten Tempel.",
          uncertain = "Eingangsbeschreibung aus Classic-Wissen.", verified = false },
        { id = 2, type = "boss", text = "Ghamoo-ra (Schildkröte) in der ersten Höhle.", boss = "Ghamoo-ra", verified = false },
        { id = 3, type = "move", text = "Seitenweg nach Westen: kurzer Unterwassertunnel zu Lady Sarevess.", verified = false },
        { id = 4, type = "boss", text = "Lady Sarevess mit zwei Naga-Wachen in der Seitenhöhle.", boss = "Lady Sarevess",
          hint = "Gabelblitz (Kegel) und Frostnova: Gruppe verteilen.", verified = false },
        { id = 5, type = "move", text = "Zurück auf den Hauptweg und weiter.", verified = false },
        { id = 6, type = "boss", text = "Gelihast.", boss = "Gelihast", uncertain = "Genauer Ort in den Quellen nicht beschrieben.", verified = false },
        { id = 7, type = "boss", text = "Baron Aquanis (optional): Ereignis am Tiefenstein.", boss = "Baron Aquanis", optional = true, verified = false },
        { id = 8, type = "boss", text = "Lorgus Jett im nächsten Abschnitt. Old Serra'kis schwimmt dort unter Wasser.", boss = "Lorgus Jett",
          hint = "Old Serra'kis ist optional (Unterwasserkampf).", verified = false },
        { id = 9, type = "boss", text = "Zwielichtlord Kelris vor dem letzten Raum.", boss = "Zwielichtlord Kelris", verified = false },
        { id = 10, type = "move", text = "Vier Feuerbecken (Feuer von Aku'mai) rund um die Statue nacheinander anzünden. Jedes ruft eine Welle: erst leeren, dann das nächste.",
          hint = "Das erste Becken steht in Kelris' Raum.", verified = false },
        { id = 11, type = "boss", text = "Nach der vierten Welle öffnet sich der Weg: Aku'mai, Endboss.", boss = "Aku'mai",
          hint = "Aus der Giftwolke gehen. Wird bei wenig Leben wütend: Betäubungen/Cooldowns sparen.", verified = false },
    },
})
