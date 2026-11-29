#!/usr/bin/env bash
# Baut dist/ForeverDungeonGuide-<Version>.zip zum Weitergeben (ohne git).
# Im ZIP liegt nur der Addon-Ordner; entpacken nach .../_forever_/Interface/AddOns/
set -euo pipefail
cd "$(dirname "$0")/../.."
VERSION=$(sed -n 's/^## Version: *//p' ForeverDungeonGuide/ForeverDungeonGuide.toc | tr -d '\r')
mkdir -p dist
OUT="dist/ForeverDungeonGuide-${VERSION}.zip"
rm -f "$OUT"
if command -v zip >/dev/null; then
  zip -qr "$OUT" ForeverDungeonGuide -x 'ForeverDungeonGuide/Routes/FORMAT.md'
else
  python3 - "$OUT" <<'PY'
import os, sys, zipfile
out = sys.argv[1]
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for root, _, files in os.walk("ForeverDungeonGuide"):
        for f in files:
            p = os.path.join(root, f)
            if p.endswith("FORMAT.md"):
                continue
            z.write(p)
PY
fi
echo "$OUT"
