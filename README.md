# Forever Dungeon Guide

Schritt-für-Schritt-Wegbeschreibungen für Dungeons in **World of Warcraft: Forever**.
Gedacht für Tanks, die den Weg noch nicht kennen: Das Addon zeigt den aktuellen
Schritt, du klickst selbst auf „Weiter“. Kein Auto-Tracking.

## Inhalt des Repos

| Pfad | Zweck |
|---|---|
| `ForeverDungeonGuide/` | Das eigentliche Addon (Phase 1, in Arbeit) |
| `ForeverDungeonGuide/Routes/` | Eine Lua-Datei pro Dungeon mit den Schritten (Phase 2) |
| `tools/FDG_Probe/` | Test-Addon: prüft, welche APIs der Forever-Client liefert (Phase 0) |
| `tools/scripts/` | Mock der WoW-API + Smoke-Tests (laufen ohne Spiel, nur Lua 5.1) |

## Installation (CachyOS, WoW über Wine)

Die Addons werden **nicht kopiert, sondern verlinkt** – so kommen Änderungen aus dem
Repo sofort im Spiel an (`/reload` genügt).

1. Pfad zur WoW-Installation im Wine-Prefix herausfinden. Typische Orte:
   - Lutris/Battle.net: `~/Games/battlenet/drive_c/Program Files (x86)/World of Warcraft`
   - Eigenes Prefix: `~/.wine/drive_c/Program Files (x86)/World of Warcraft`
   - Steam/Proton: `~/.local/share/Steam/steamapps/compatdata/<ID>/pfx/drive_c/Program Files (x86)/World of Warcraft`

   Suchen geht auch so:
   ```bash
   find ~ -type d -name "_forever_" -path "*World of Warcraft*" 2>/dev/null
   ```

2. Variablen setzen (an deine Pfade anpassen):
   ```bash
   REPO="$HOME/dev/forever-dungeon-guide"
   WOW="$HOME/Games/battlenet/drive_c/Program Files (x86)/World of Warcraft"
   ADDONS="$WOW/_forever_/Interface/AddOns"
   mkdir -p "$ADDONS"
   ```

3. Symlinks anlegen:
   ```bash
   # Phase 0: Probe-Addon
   ln -sfn "$REPO/tools/FDG_Probe" "$ADDONS/FDG_Probe"
   # ab Phase 1: eigentliches Addon
   ln -sfn "$REPO/ForeverDungeonGuide" "$ADDONS/ForeverDungeonGuide"
   ls -l "$ADDONS"
   ```
   Wine folgt Linux-Symlinks problemlos. Wichtig: Der Link-Name muss exakt dem
   Namen der `.toc`-Datei entsprechen (`FDG_Probe`, `ForeverDungeonGuide`).

4. Im Spiel: Charakterauswahl → **AddOns** → Addon aktivieren. Falls es als
   „veraltet“ markiert ist: Haken bei **„Veraltete AddOns laden“** setzen und der
   Probe-Ausgabe die richtige Interface-Nummer entnehmen (siehe unten).

### Deinstallieren
```bash
rm "$ADDONS/FDG_Probe" "$ADDONS/ForeverDungeonGuide"   # entfernt nur die Links
```

## SavedVariables (Ergebnisse / Fortschritt)

Das Spiel schreibt gespeicherte Daten erst bei `/reload`, Logout oder Beenden:

```
$WOW/_forever_/WTF/Account/<ACCOUNTNAME>/SavedVariables/FDG_Probe.lua
$WOW/_forever_/WTF/Account/<ACCOUNTNAME>/<Realm>/<Charakter>/SavedVariables/ForeverDungeonGuide.lua
```

Schnell anzeigen:
```bash
find "$WOW/_forever_/WTF" -name "FDG_Probe.lua" -exec cat {} \;
```

## Phase 0 – FDG_Probe

Befehle im Spiel:

| Befehl | Wirkung |
|---|---|
| `/fdgprobe` | Snapshot: Build/Interface-Nummer, Zone/Subzone, `GetInstanceInfo`, Karten-ID, Position, Blickrichtung, Ziel-NPC-ID |
| `/fdgprobe mark <Text>` | Snapshot mit eigener Notiz, z. B. `/fdgprobe mark Treppe oben links` |
| `/fdgprobe quest <ID>` | Testet alle Quest-APIs für eine Quest-ID |
| `/fdgprobe quests` | Listet alle Quests im Log mit ihrer ID |
| `/fdgprobe events` | Zeigt, welche Events registriert werden konnten und wie oft sie gefeuert haben |
| `/fdgprobe copy` | Öffnet ein Fenster mit dem ganzen Log (Strg+A, Strg+C) |
| `/fdgprobe clear` | Log leeren |

Automatisch protokolliert werden: Betreten einer Instanz (Snapshot),
Subzonen-Wechsel, `ENCOUNTER_START/END`, `BOSS_KILL`, Tode aus dem Combat-Log,
neue Nameplates (mit NPC-ID) und Quest-Annahme/-Abgabe.

## Entwicklung

Syntax-Check und Smoke-Tests (ohne Spiel, nur gegen einen API-Mock):

```bash
sudo pacman -S lua51        # CachyOS/Arch
tools/scripts/check.sh
```

Der Mock beweist nur, dass der Code ohne Lua-Fehler durchläuft – ob die APIs im
Forever-Client wirklich so funktionieren, zeigt nur der Test im Spiel.
