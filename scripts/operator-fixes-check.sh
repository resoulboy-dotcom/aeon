#!/usr/bin/env bash
# operator-fixes-check.sh — alarme si une mise à jour amont efface les réparations opérateur.
set -euo pipefail
URL="https://raw.githubusercontent.com/resoulboy-dotcom/aeon/main/.github/workflows/messages.yml"
F=$(mktemp); trap 'rm -f "$F"' EXIT
curl -sf "$URL" -o "$F" || { echo "RED: workflow injoignable"; exit 1; }
fail=0
check() { if grep -q -e "$2" "$F"; then echo "ok   $1"; else echo "RED  $1"; fail=1; fi; }
check "cap de tours (OP-FIX-1)"        'OP-FIX-1 anchor'
check "multi-notify dans le prompt"    'You may call ./notify SEVERAL times'
check "fallback no-tools"              'no-tools --max-turns 2'
check "fallback étiqueté (OP-FIX-2)"   'OP-FIX-2'
check "variables HMS passées au job"   'HMS_BASE_URL'
exit $fail
