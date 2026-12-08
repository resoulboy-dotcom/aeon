#!/usr/bin/env bash
# operator-fixes-check.sh — garde-fou contre le ré-écrasement des réparations opérateur
# (messages.yml édité le 2026-12-08 : cap de tours, multi-notify, fallback étiqueté,
#  variables HMS_*). Une mise à jour amont qui les ferait disparaître doit ROUGIR ici.
set -euo pipefail
URL="https://raw.githubusercontent.com/resoulboy-dotcom/aeon/main/.github/workflows/messages.yml"
F=$(mktemp); trap 'rm -f "$F"' EXIT
curl -sf "$URL" -o "$F" || { echo "RED: workflow injoignable"; exit 1; }
fail=0
check() { if grep -q "$2" "$F"; then echo "ok   $1"; else echo "RED  $1 (motif: $2)"; fail=1; fi; }
check "cap de tours (OP-FIX-1)"        'MSG_MAX_TURNS'
check "multi-notify dans le prompt"    'You may call ./notify SEVERAL times'
check "fallback no-tools"              '--no-tools --max-turns 2'
check "fallback étiqueté (OP-FIX-2)"   'R\\u00e9ponse de secours'
check "variables HMS passées au job"   'HMS_BASE_URL'
exit $fail
