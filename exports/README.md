# Exporte

Hier landen die Export-Texte aus dem Spiel (Knopf **Export** im Addon-Fenster), von dir
und von Freunden. Eine Datei pro Export, zum Beispiel `2026-12-01_atlas.txt` oder
`2026-12-03_freund-tom.txt`. Der Dateiname ist frei wählbar.

Die Exporte enthalten keine Charakter- oder Accountnamen, nur Routen-Änderungen,
angelernte Erkennungsdaten (Zonen, IDs, Bereiche), Schritt-Beobachtungen und Runs.

Auswerten:

```bash
lua5.1 tools/scripts/merge_exports.lua exports/*.txt > exports/bericht.md
```

Der Bericht zeigt pro Dungeon, was erkannt und beobachtet wurde und welche Schritte
geändert, geprüft, neu eingefügt oder gelöscht wurden (über die feste Schritt-ID, auch wenn
sich die Routen inzwischen geändert haben). Dazu kommen die Client-Fähigkeiten und, falls
der Client es hat, das Dungeon-Journal mit allen Bossen und Encounter-IDs. Daraus werden die
Routen-Dateien aktualisiert.

Exportformate: ab 0.3.0 `format = 3` (Änderungen als Auflage pro Schritt-ID). Ältere Exporte
mit `format = 2` werden weiter gelesen und umgerechnet.
