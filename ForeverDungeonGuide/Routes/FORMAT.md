# Routen-Datenformat

Eine Lua-Datei pro Dungeon. Jede Datei hängt eine Tabelle an `ns.Routes` an
(`ns` ist der Addon-Namespace, den WoW jeder Datei als zweites Vararg übergibt).
Die Dateien haben keine Abhängigkeit zum restlichen Addon-Code.

```lua
-- Quellen:
--   https://...
local _, ns = ...
ns.Routes = ns.Routes or {}
table.insert(ns.Routes, {
    id      = "SM_ARMORY",                -- eindeutig, Grossbuchstaben
    name    = "Scharlachrotes Kloster: Waffenkammer",
    short   = "Kloster: Waffenkammer",    -- optional, kurzer Name fuer die Auswahlliste
    level   = "34-42",                    -- Info + Sortierung der Auswahlliste
    -- Erkennung (Phase 1). Werte aus der Probe eintragen, solange unbekannt: nil.
    match   = {
        instanceID = 189,                 -- 8. Rueckgabewert von GetInstanceInfo()
        mapIDs     = nil,                 -- C_Map.GetBestMapForUnit("player"), falls Fluegel sich so unterscheiden
        zoneNames  = { "Scharlachrotes Kloster", "Scarlet Monastery" },
    },
    notes   = "Allgemeine Hinweise zur Route",
    steps   = {
        { type = "move",  text = "Treppe hoch, oben links", verified = false },
        { type = "boss",  text = "Herod", hint = "Wirbelwind: Nahkaempfer raus", subzone = "Halle der Champions", verified = false },
        { type = "quest", questID = 1048, faction = "Horde", text = "Herod toeten", verified = false },
    },
})
```

## Felder eines Schritts

| Feld | Pflicht | Bedeutung |
|---|---|---|
| `type` | ja | `"move"` (Weg), `"boss"` (Bosskampf), `"quest"` (Quest-Ziel) |
| `text` | ja | Kurze, konkrete Anweisung (Landmarken, links/rechts, Treppen, Türen) |
| `verified` | ja | `false`, bis im Spiel geprüft; im Bearbeiten-Modus auf `true` setzbar |
| `hint` | nein | Zusatzinfo (Taktik, gefährliche Pulls) – reine Info |
| `subzone` | nein | Erwarteter Subzonen-Name (Minimap-Text), reine Info |
| `boss` | nein | Bossname bei `type = "boss"`, falls `text` länger ist |
| `questID` | bei `quest` | Quest-ID; Schritt wird nur gezeigt, wenn die Quest im Log ist |
| `faction` | nein | `"Alliance"` oder `"Horde"` – reine Info |
| `optional` | nein | `true` für optionale Bosse/Abstecher |
| `seenSubzone` | nein | Vom Addon beim Klick auf „Stimmt“ gespeicherter Minimap-Bereich (deutscher Name) |
| `uncertain` | nein | Text, wenn Quellen nur Classic abdecken oder sich widersprechen |

Die Datei muss zusätzlich in `ForeverDungeonGuide.toc` eingetragen werden.
Prüfen: `tools/scripts/check.sh` (validiert alle Routen-Dateien).
