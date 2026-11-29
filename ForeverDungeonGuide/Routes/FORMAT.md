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
    version = 1,                          -- erhoehen, sobald sich Schritte aendern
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
        { id = 1, type = "move",  text = "Treppe hoch, oben links", verified = false },
        { id = 2, type = "boss",  text = "Herod", hint = "Wirbelwind: Nahkaempfer raus",
          subzone = { deDE = "Halle der Champions", enUS = "Hall of Champions" }, verified = false },
        { id = 3, type = "quest", questID = 1048, faction = "Horde", text = "Herod toeten", verified = false },
    },
})
```

## Felder eines Schritts

| Feld | Pflicht | Bedeutung |
|---|---|---|
| `id` | ja | Feste Schritt-ID, ganze Zahl > 0, eindeutig in der Route (siehe Regeln unten) |
| `type` | ja | `"move"` (Weg), `"boss"` (Bosskampf), `"quest"` (Quest-Ziel) |
| `text` | ja | Kurze, konkrete Anweisung (Landmarken, links/rechts, Treppen, Türen) |
| `verified` | ja | `false`, bis im Spiel geprüft; im Bearbeiten-Modus auf `true` setzbar |
| `hint` | nein | Zusatzinfo (Taktik, gefährliche Pulls) – reine Info |
| `subzone` | nein | Bereich (Minimap-Text), in dem man sich **bei diesem Schritt befindet**: Text aus den Quellen oder `{ deDE = "...", enUS = "..." }`. Erkennt den Flügel und steuert das Mitlaufen (Raum betreten → erster spätere Schritt mit diesem Bereich). Weg-Schritte in Gängen, für die die Minimap nur den Dungeon-Namen zeigt, bekommen keinen Bereich |
| `quests` | nein | Quest-Hinweise am Schritt, nur sichtbar mit der Quest im Log: `{ { id = 1048, faction = "Horde", name = "Into the Scarlet Monastery", note = "Loksey ist eines der Ziele." } }` |
| `encounterID` | nein | Encounter-ID des Bosses (aus ENCOUNTER_END bzw. dem Journal im Export). Erkennt den Bosskill unabhängig von der Sprache |
| `boss` | nein | Bossname bei `type = "boss"`, falls `text` länger ist |
| `questID` | bei `quest` | Quest-ID; Schritt wird nur gezeigt, wenn die Quest im Log ist. `type = "quest"` nur für eine Handlung (Buch aufheben, NPC ansprechen). „Boss X ist ein Ziel“ gehört als `quests` an den Boss-Schritt, sonst steht man im Run auf einem Schritt ohne Handlung |
| `faction` | nein | `"Alliance"` oder `"Horde"` – reine Info |
| `optional` | nein | `true` für optionale Bosse/Abstecher |
| `uncertain` | nein | Text, wenn Quellen nur Classic abdecken oder sich widersprechen |

## Regeln für Schritt-IDs und Versionen

Beobachtungen, Prüfungen und eigene Änderungen der Spieler hängen an der Schritt-ID,
nicht an der Position. Deshalb:

- Eine vergebene `id` bleibt für immer an ihrem Schritt, auch wenn er verschoben wird.
- Neue Schritte bekommen die nächste freie Nummer (höchste `id` + 1), egal wo sie stehen.
- Gelöschte Schritte geben ihre `id` nicht frei, sie wird nie neu vergeben.
- Ändern sich Schritte (Text, neu, gelöscht, Reihenfolge), wird `version` der Route erhöht.
  Der Bericht (`merge_exports.lua`) zeigt dann, welche Exporte sich auf eine ältere Version beziehen.

Beim Klick auf „Stimmt“ merkt sich das Addon den Bereichsnamen pro Sprache (`seen = { deDE = ... }`)
in den SavedVariables, nicht in der Routen-Datei. Bestätigte Namen werden über den Bericht als
`subzone = { deDE = ..., enUS = ... }` in die Datei übernommen.

Die Datei muss zusätzlich in `ForeverDungeonGuide.toc` eingetragen werden.
Prüfen: `tools/scripts/check.sh` (validiert alle Routen-Dateien).
