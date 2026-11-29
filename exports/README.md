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
geändert, geprüft, neu eingefügt oder gelöscht wurden. Daraus werden die Routen-Dateien
aktualisiert.
