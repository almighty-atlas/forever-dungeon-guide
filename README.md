# Forever Dungeon Guide

Schritt-für-Schritt-Wegbeschreibungen für Dungeons in **World of Warcraft: Forever**.
Gedacht für Tanks, die den Weg noch nicht kennen: Das Addon zeigt den aktuellen
Schritt und läuft mit. Betrittst du einen bekannten Raum oder fällt ein Boss, springt es
von selbst zum passenden Schritt. Du kannst jederzeit von Hand weiter- oder zurückschalten,
das Mitlaufen lässt sich in den Optionen abschalten.

## Inhalt des Repos

| Pfad | Zweck |
|---|---|
| `ForeverDungeonGuide/` | Das eigentliche Addon |
| `ForeverDungeonGuide/Routes/` | Eine Lua-Datei pro Dungeon mit den Schritten: alle 35 Dungeons von WoW Forever (Classic + 9 neue), Stand 28.11.2026, alle noch ungeprüft |
| `tools/FDG_Probe/` | Optionales Test-Addon für API-Fragen |
| `tools/scripts/` | Mock der WoW-API, Smoke-Tests, Export-Auswertung, ZIP-Paket |
| `exports/` | Exporte aus dem Spiel (von dir und Freunden) zum Zusammenführen |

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
**Minimap-Symbol** (Karte) oder mit `/fdg`. Weitere Befehle: `/fdg liste` (Schrittübersicht),
`/fdg optionen`, `/fdg export`.

- **Minimap-Symbol:** Linksklick öffnet oder schließt das Fenster, Rechtsklick öffnet
  die Optionen. Mit gedrückter linker Maustaste verschiebst du das Symbol am Rand.
- Oben steht der Dungeon. Ein Klick darauf öffnet die Liste zum Wechseln, z. B. für
  einen anderen Flügel des Klosters.
- **Welcher Flügel?** Teilen sich mehrere Flügel eine Instanz (Kloster, Düsterbruch), kann
  das Addon beim Betreten noch nicht wissen, welcher es ist. Dann stehen die Flügel als Knöpfe
  im Fenster. Du musst aber nichts drücken: Im ersten benannten Raum (z. B. „Die Kammer der
  Buße“) erkennt das Addon den Flügel von selbst.
- **Mitlaufen:** Betrittst du einen Raum, der zu einem späteren Schritt gehört, springt das
  Addon dorthin; nach einem Bosskill geht es hinter den Boss-Schritt. Darüber steht kurz
  „Automatisch weiter: …“. Es springt nur vorwärts, auf dem Rückweg nach dem Endboss passiert
  nichts. Abschaltbar in den Optionen („Automatisch mitlaufen“).
- **Quest-Hinweise:** Hast du eine passende Quest im Log, steht sie am Boss-Schritt
  (z. B. „Quest: Into the Scarlet Monastery – Loksey ist eines der Ziele.“).
- **< Zurück / Weiter >** blättert durch die Schritte.
- **Vorab:** Beim ersten Schritt steht, was du vor dem Start wissen musst (Schlüssel,
  Vorquests, Bedingungen). Dasselbe zeigt der Tooltip über dem Dungeon-Namen und die Übersicht.
- **Danach:** Unter dem aktuellen Schritt steht klein der nächste – auch im Kampf.
- **Filter:** Schritte der anderen Fraktion sind ausgeblendet; optionale Bosse lassen
  sich in den Optionen ausblenden. Die Übersicht zeigt ausgeblendete Schritte grau mit Grund.
- Unten links steht, wie viele Schritte der Route schon geprüft sind.
- **Übersicht** öffnet links neben dem Fenster alle Schritte der Route als Liste. Ein
  Klick auf eine Zeile springt zu diesem Schritt. Dort gibt es auch „Von vorn“ und
  „Schritt in Gruppe posten“.
- **Weitermachen oder von vorn:** Betrittst du einen Dungeon nach mehr als 20 Minuten
  wieder, steht oben im Fenster „Letztes Mal warst du bei Schritt …“ mit den Knöpfen
  „Weitermachen“ und „Von vorn“. Schaltest du einfach weiter, verschwindet die Frage.
- **Boss-Hinweis (ohne Mitlaufen):** Nach einem Bosskill erscheint „Boss besiegt: …“. Stehst
  du auf dem Boss-Schritt, leuchtet „Weiter“ auf. Stehst du woanders, gibt es „Springen“.
- **Im Kampf** zeigt das Fenster nur die Anweisung und die Vorschau (abschaltbar). Beim
  Boss-Schritt bleibt der Tipp stehen, denn dann ist er die Taktik.
- **Fenster zu:** Schließt du das Fenster im Dungeon, bleibt es dort zu und geht erst im
  nächsten Dungeon wieder von selbst auf.
- **Schritt in Gruppe posten:** Während eines Bosskampfs sperrt das Spiel Chatnachrichten
  von Addons. Dann zeigt das Addon den Schritt nur dir an, statt eine Fehlermeldung des
  Spiels auszulösen.
- **Fehler:** Geht im Addon etwas schief, steht einmal eine rote Zeile im Chat
  („ForeverDungeonGuide Fehler (…)“). Bitte die Zeile mit zurückmelden; Details stehen im Export.

### Tastenbelegung

Unter *Menü > Optionen > Tastaturbelegung > AddOns > Forever Dungeon Guide*:
Nächster Schritt, Vorheriger Schritt, Fenster ein/aus, Schrittübersicht und
„Schritt in den Gruppenchat“. Tipp für Tanks: Umschalt+Mausrad für Weiter/Zurück.

### Optionen

Automatisch mitlaufen, Minimap-Symbol ein/aus, alle Quest-Schritte anzeigen, Schritte der anderen Fraktion
anzeigen, optionale Bosse ausblenden, Prüfmodus, kompakt im Kampf,
Fenster sperren, Größe und Deckkraft, Datensammlung ein/aus und Design.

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
| **Export** | Alle deine Änderungen plus die gesammelten Daten als Text, dazu ein Fähigkeiten-Check des Clients (welche APIs es gibt, Karte, Etagen, Dungeon-Journal). Mit Strg+A und Strg+C kopieren und als Datei unter `exports/` ablegen (siehe unten). |

Gelbe „Unsicher“-Zeilen zeigen, wo sich die Quellen widersprechen oder nur Classic
abdecken. Genau dort lohnt sich ein genauer Blick.

Änderungen gelten für alle deine Charaktere. Der Fortschritt (aktueller Schritt) wird
pro Charakter gespeichert.

Gespeichert wird nur, was du geändert oder geprüft hast, jeweils am festen Schritt (Schritt-ID).
Kommt eine neue Version des Addons mit verbesserten Routen, siehst du die Verbesserungen sofort;
deine eigenen Prüfungen und Änderungen bleiben an ihren Schritten erhalten. Daten aus 0.2.x
werden beim ersten Start automatisch umgestellt (die alte Fassung bleibt als Sicherung liegen).

## Anlernen und Daten sammeln

Das Addon lernt mit, damit die Routen mit jedem Run besser werden. Alles bleibt in
deinen SavedVariables und verlässt das Spiel nur über den Export-Text, den du selbst
kopierst. Charakter- und Accountnamen werden nicht gespeichert.

- **Dungeon-Erkennung:** Wählst du im Dungeon von Hand die richtige Route (Klick auf den
  Namen) und schaltest darin weiter (oder drückst „Stimmt“), merkt sich das Addon Instanz-ID,
  Zonenname, Karten-ID und Bereich. Beim nächsten Mal wird der Dungeon bzw. Klosterflügel
  automatisch erkannt, auch die neuen Forever-Dungeons mit deutschem Namen. Nur eine andere
  Route anzusehen lernt nichts. Es zählt die Mehrheit, ein einzelner Fehlklick kippt die
  Erkennung also nicht. Ist sie trotzdem falsch: in der Übersicht „Erkennung vergessen“.
  Bei unklarem Flügel bewertet das Addon beim Weiterlaufen neu, sobald ein bekannter Bereich auftaucht.
- **Pro Schritt:** in welchem Bereich du „Weiter“ drückst, wie lange der Schritt dauert
  und welcher Boss-Encounter zu einem Boss-Schritt gehört.
- **Runs:** wann ein Dungeon begonnen und beendet wurde und wie weit du gekommen bist. Tod,
  Geisterlauf oder `/reload` unterbrechen den Run nur; erst ein anderer Dungeon oder mehr als
  20 Minuten Pause schließen ihn ab.

Die Datensammlung (Schritte und Runs) lässt sich in den Optionen abschalten. Das Anlernen
der Erkennung bleibt aktiv, weil es für die Funktion gebraucht wird.

### Mit Freunden zusammen verbessern

1. Freunde installieren das Addon aus dem ZIP (siehe unten) und spielen normal, gern
   mit Prüfmodus.
2. Danach im Fenster **Export**, Strg+A, Strg+C und dir den Text schicken.
3. Jeden Export als eigene Datei in `exports/` ablegen, z. B. `exports/2026-12-03_tom.txt`.
4. Auswerten:
   ```bash
   lua5.1 tools/scripts/merge_exports.lua exports/*.txt > exports/bericht.md
   ```
   Der Bericht zeigt pro Dungeon die Erkennungsdaten, Beobachtungen pro Schritt und alle
   Änderungen (geprüft, geändert, neu, gelöscht). Das Skript liest die Exporte nur als Daten
   und führt nichts davon aus.

### Addon an Freunde weitergeben (ohne git)

```bash
tools/scripts/package.sh        # erzeugt dist/ForeverDungeonGuide-<Version>.zip
```

Das ZIP entpacken nach `World of Warcraft/_forever_/Interface/AddOns/`, sodass dort ein
Ordner `ForeverDungeonGuide` liegt. Bei jedem Push baut GitHub das ZIP auch automatisch
(Reiter *Actions* > letzter Lauf > *Artifacts*).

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

Die gleichen Prüfungen laufen bei jedem Push auf GitHub (`.github/workflows/check.yml`).
