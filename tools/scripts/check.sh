#!/usr/bin/env bash
# Syntax-Check aller Lua-Dateien + Smoke-Tests gegen den WoW-Mock.
set -uo pipefail
cd "$(dirname "$0")/../.."
LUAC=$(command -v luac5.1 || command -v luac || true)
LUA=$(command -v lua5.1 || command -v lua || true)
[ -n "$LUAC" ] && [ -n "$LUA" ] || { echo "Lua 5.1 fehlt (pacman -S lua51 / apt install lua5.1)"; exit 1; }
fail=0
while IFS= read -r -d '' f; do
  "$LUAC" -p "$f" || fail=1
done < <(find . -name '*.lua' -not -path './.git/*' -not -path './dist/*' -print0)
[ $fail -eq 0 ] && echo "Syntax OK"
for t in tools/scripts/smoke_*.lua; do
  echo "== $t"
  out=$("$LUA" "$t" 2>&1); rc=$?
  if [ $rc -ne 0 ]; then echo "$out" | tail -15; fail=1; else echo "$out" | tail -1; fi
done
[ $fail -eq 0 ] && echo "ALLES OK" || echo "FEHLER"
exit $fail
