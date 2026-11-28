# Forever Dungeon Guide

Schritt-für-Schritt-Wegbeschreibungen für Dungeons in **World of Warcraft: Forever**.
Gedacht für Tanks, die den Weg noch nicht kennen: Das Addon zeigt den aktuellen
Schritt, du klickst selbst auf „Weiter“. Kein Auto-Tracking.

## Inhalt des Repos

| Pfad | Zweck |
|---|---|
| `ForeverDungeonGuide/` | Das eigentliche Addon |
| `ForeverDungeonGuide/Routes/` | Eine Lua-Datei pro Dungeon mit den Schritten: alle 35 Dungeons von WoW Forever (Classic + 9 neue), Stand 28.11.2026, alle noch ungeprüft |
| `tools/FDG_Probe/` | Optionales Test-Addon für API-Fragen |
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
   ln -sfn "$REPO/ForeverDungeonGuide" "$ADDONS/ForeverDungeonGuide"
   # nur bei Bedarf: Test-Addon
   # ln -sfn "$REPO/tools/FDG_Probe" "$ADDONS/FDG_Probe"
   ls -l "$ADDONS"
   ```
   Wine folgt Linux-Symlinks problemlos. Wichtig: Der Link-Name muss exakt dem
   Namen der `.toc`-Datei entsprechen (`FDG_Probe`, `ForeverDungeonGuide`).

4. Im Spiel: Charakterauswahl → **AddOns** → Addon aktivieren. Falls es als
   „veraltet“ markiert ist: Haken bei **„Veraltete AddOns laden“** setzen. Welche
   Interface-Nummer der Client meldet, steht später im Export (`interface=`).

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
find "$WOW/_forever_/WTF" -name "ForeverDungeonGuide.lua" -exec cat {} \;
```

## Benutzung

Das Fenster geht im Dungeon von selbst auf. Sonst öffnest du es über das
**Minimap-Symbol** (Karte) oder mit `/fdg`.

- **Minimap-Symbol:** Linksklick öffnet oder schließt das Fenster, Rechtsklick öffnet
  die Optionen. Mit gedrückter linker Maustaste verschiebst du das Symbol am Rand.
- Oben steht der Dungeon. Ein Klick darauf öffnet die Liste zum Wechseln, z. B. für
  einen anderen Flügel des Klosters.
- **< Zurück / Weiter >** blättert durch die Schritte.
- Unten links steht, wie viele Schritte der Route schon geprüft sind.
- **Optionen**: Minimap-Symbol ein/aus, „Alle Quest-Schritte anzeigen“ (auch zu
  Quests, die du nicht im Log hast), Prüfmodus ein/aus und Design wählen.

### Design: Standard oder EllesmereUI

In den Optionen wählst du zwischen **Standard (Blizzard)** und **EllesmereUI**. Die
Auswahl EllesmereUI geht nur, wenn EllesmereUI installiert ist. Das Addon nutzt dafür
die offizielle Skin-Schnittstelle von EllesmereUI und übernimmt so Fensterstil,
Schrift und Farben.

- Ein Wechsel wird erst nach dem Neuladen der Oberfläche aktiv. Dafür gibt es in den
  Optionen den Knopf „Jetzt neu laden“.
- Bleibt das Design trotz Auswahl beim Standard, ist der Skin in EllesmereUI
  ausgeschaltet. Einschalten kannst du ihn unter *Blizzard Skins+ > Window Skins >
  Third-Party Addons*.

### Route prüfen (Prüfmodus)

Solange in den Optionen der **Prüfmodus** an ist, gibt es eine zweite Knopfreihe:

| Knopf | Wirkung |
|---|---|
| **Stimmt** | Schritt als geprüft markieren und zum nächsten springen. Der aktuelle Bereichsname (Minimap) wird dabei mitgespeichert. |
| **Ändern** | Text, Tipp, Typ (Weg/Boss/Quest) und Quest-ID bearbeiten |
| **+ Neu** | Neuen Schritt hinter dem aktuellen einfügen |
| **Löschen** | Schritt entfernen (mit Rückfrage) |
| **Export** | Alle deine Änderungen als Text, dazu ein Diagnose-Protokoll. Mit Strg+A und Strg+C kopieren und an Claude schicken. |

Gelbe „Unsicher“-Zeilen zeigen, wo sich die Quellen widersprechen oder nur Classic
abdecken. Genau dort lohnt sich ein genauer Blick.

Änderungen gelten für alle deine Charaktere. Der Fortschritt (aktueller Schritt) wird
pro Charakter gespeichert.

## FDG_Probe (optional)

`tools/FDG_Probe/` ist ein reines Test-Addon für tiefere API-Fragen. Du brauchst es
nur, wenn Claude ausdrücklich danach fragt. Die wichtigsten Infos (Instanz-ID,
Karten-ID, Bereichsnamen, Boss-Kills) zeichnet ForeverDungeonGuide selbst auf und
packt sie in den Export.

## Entwicklung

Syntax-Check und Smoke-Tests (ohne Spiel, nur gegen einen API-Mock):

```bash
sudo pacman -S lua51        # CachyOS/Arch
tools/scripts/check.sh
```

Der Mock beweist nur, dass der Code ohne Lua-Fehler durchläuft – ob die APIs im
Forever-Client wirklich so funktionieren, zeigt nur der Test im Spiel.
