#!/usr/bin/env bash
# operator-fixes-check.sh — alarme si une mise à jour amont efface les réparations opérateur.
# Passe par l'API Contents (blob commité, pas le cache raw). Sortie rouge = réparer.
set -euo pipefail
API="https://api.github.com/repos/resoulboy-dotcom/aeon/contents/.github/workflows/messages.yml?ref=main"
if [ -n "${GH_TOKEN:-}" ]; then HDR=(-H "Authorization: token $GH_TOKEN"); else HDR=(); fi
J=$(curl -sf "${HDR[@]}" "$API") || { echo "RED: API injoignable"; exit 1; }
F=$(mktemp); trap 'rm -f "$F"' EXIT
printf '%s' "$J" | python3 -c "import json,sys,base64;sys.stdout.write(base64.b64decode(json.load(sys.stdin)['content']).decode())" > "$F"
fail=0
check() { if grep -q -e "$2" "$F"; then echo "ok   $1"; else echo "RED  $1"; fail=1; fi; }
check "cap de tours (OP-FIX-1)"        'OP-FIX-1 anchor'
check "multi-notify dans le prompt"    'You may call ./notify SEVERAL times'
check "fallback no-tools"              'no-tools --max-turns 2'
check "fallback étiqueté (OP-FIX-2)"   'OP-FIX-2'
check "variables HMS passées au job"   'HMS_BASE_URL'
exit $fail
