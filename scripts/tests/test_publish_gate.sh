#!/usr/bin/env bash
# Tests for scripts/publish-gate.mjs — the mechanical enforcement of the operator's
# channel policy (2026-12-07): the channel carries only what was set up and executed.
#
# Covers the two checks the 2026-12-07 violations would have hit:
#   - pitch/roadmap phrasing (the heartbeat shipped "Décision qui t'appartient")
#   - unverified links (the digest shipped malformed / non-resolving URLs)
# and the two things that must NOT be blocked: an ordinary news item and an
# operational alert that links a GitHub run URL.
#
# Network: the URL check is exercised against a local server (a 403 stub on
# 127.0.0.1) and an unbound port for the dead-link case. No external host is
# contacted, so the suite is offline-safe and deterministic.
#   Run: bash scripts/tests/test_publish_gate.sh
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1

GATE="scripts/publish-gate.mjs"
command -v node >/dev/null 2>&1 || { echo "skip - node not installed"; exit 0; }

TMP="$(mktemp -d)"; SERVER_PID=""
cleanup() { [ -n "$SERVER_PID" ] && kill "$SERVER_PID" 2>/dev/null; rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
pass() { echo "ok   - $1"; }
bad()  { echo "FAIL - $1"; fail=1; }

# run_gate <body-file> [extra args...] ; captures exit code in $rc
run_gate() {
  local f="$1"; shift
  node "$GATE" --file "$f" "$@" >"$TMP/out" 2>"$TMP/err"
  rc=$?
}

# 1. clean factual body, patterns only -> pass
cat >"$TMP/clean.md" <<'EOF'
Le relais a repondu en 40 s. Digest livre a 19:08 UTC, statut success, 6/8 runs.
EOF
run_gate "$TMP/clean.md" --no-url-check
[ "$rc" -eq 0 ] && pass "factual body passes (patterns)" || bad "factual body should pass (rc=$rc)"

# 2. the exact phrasing that shipped on 2026-12-07 -> fail
cat >"$TMP/pitch-fr.md" <<'EOF'
**Decision qui t'appartient** : ajouter un second provider au gateway.
EOF
run_gate "$TMP/pitch-fr.md" --no-url-check
[ "$rc" -eq 1 ] && grep -qi "pitch" "$TMP/err" && pass "FR pitch phrasing is blocked" \
  || bad "FR pitch phrasing should fail (rc=$rc)"

# 3. the unaccented variant the model actually wrote -> fail
cat >"$TMP/pitch-fr2.md" <<'EOF'
**Decision qui t appartient** : ajouter un second provider.
EOF
run_gate "$TMP/pitch-fr2.md" --no-url-check
[ "$rc" -eq 1 ] && pass "unaccented FR pitch phrasing is blocked" || bad "unaccented FR pitch should fail (rc=$rc)"

# 4. EN roadmap phrasing -> fail
cat >"$TMP/pitch-en.md" <<'EOF'
The next step is to add a second provider.
EOF
run_gate "$TMP/pitch-en.md" --no-url-check
[ "$rc" -eq 1 ] && pass "EN roadmap phrasing is blocked" || bad "EN roadmap should fail (rc=$rc)"

# 5. "coming soon" -> fail
printf 'Camofox support: coming soon.\n' >"$TMP/soon.md"
run_gate "$TMP/soon.md" --no-url-check
[ "$rc" -eq 1 ] && pass "'coming soon' is blocked" || bad "'coming soon' should fail (rc=$rc)"

# 6. a third-party news item about someone else's roadmap is NOT a self-pitch
cat >"$TMP/news.md" <<'EOF'
Google a double le tarif de l'API Gemini. La societe a detaille sa roadmap produit.
EOF
run_gate "$TMP/news.md" --no-url-check
[ "$rc" -eq 0 ] && pass "third-party news mentioning a roadmap passes" || bad "third-party news should pass (rc=$rc)"

# 7. a 404 is definitive evidence the item is wrong -> hard fail
cat >"$TMP/dead.md" <<'EOF'
Item verifie.
https://127.0.0.1:9/this-port-is-not-listening
EOF
run_gate "$TMP/dead.md" --timeout 2 --url-check-only
# port 9 refuses the connection -> 000 -> INCONCLUSIVE, not broken. That is the
# correct call: a refused connection here is a runner/network fact, not proof the
# operator's link is dead. It must NOT hard-fail, and must be surfaced.
[ "$rc" -eq 1 ] && grep -q "could not be confirmed" "$TMP/err" \
  && pass "an unreachable host is inconclusive (surfaced, not called broken)" || bad "unreachable host handling (rc=$rc)"

# 8. GitHub links are skipped, not failed (auth-walled; a private run URL 404s anonymously)
cat >"$TMP/gh.md" <<'EOF'
Run echoue : https://github.com/example/example/actions/runs/1234567890
EOF
run_gate "$TMP/gh.md" --timeout 2 --json
[ "$rc" -eq 0 ] && jq -e '.urls_skipped >= 1 and .passed == true' "$TMP/out" >/dev/null 2>&1 \
  && pass "github.com links are skipped, not failed" || bad "github link should be skipped (rc=$rc)"

# 8b. status-class handling against a local server (no external host):
#     403 -> inconclusive (pre-send: fail with a "confirm it" message; delivery:
#            pass with --soft-ok, so one Cloudflare block can't drop a digest)
#     404 -> definitive, hard fail everywhere
python3 - "$TMP" <<'PY' &
import http.server, socketserver, sys
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/missing":
            self.send_response(404)
        elif self.path == "/ok":
            self.send_response(200)
        else:
            self.send_response(403)
        self.end_headers(); self.wfile.write(b"x")
    def log_message(self, *a): pass
with socketserver.TCPServer(("127.0.0.1", 0), H) as s:
    open(sys.argv[1] + "/port", "w").write(str(s.server_address[1]))
    s.serve_forever()
PY
SERVER_PID=$!
for _ in $(seq 1 50); do [ -s "$TMP/port" ] && break; sleep 0.1; done
PORT=$(cat "$TMP/port" 2>/dev/null || true)
if [ -n "$PORT" ]; then
  printf 'Item.\nhttp://127.0.0.1:%s/a\n' "$PORT" >"$TMP/blocked.md"
  run_gate "$TMP/blocked.md" --timeout 3
  [ "$rc" -eq 1 ] && grep -q "could not be confirmed" "$TMP/err" \
    && pass "403 is inconclusive pre-send, flagged for confirmation" || bad "403 pre-send handling (rc=$rc)"
  run_gate "$TMP/blocked.md" --timeout 3 --soft-ok
  [ "$rc" -eq 0 ] && pass "403 passes at delivery with --soft-ok" || bad "403 should pass with --soft-ok (rc=$rc)"

  printf 'Item.\nhttp://127.0.0.1:%s/missing\n' "$PORT" >"$TMP/missing.md"
  run_gate "$TMP/missing.md" --timeout 3 --soft-ok
  [ "$rc" -eq 1 ] && grep -q "broken links" "$TMP/err" \
    && pass "404 is a hard failure even at delivery" || bad "404 should hard-fail (rc=$rc)"

  printf 'Item.\nhttp://127.0.0.1:%s/ok\n' "$PORT" >"$TMP/ok.md"
  run_gate "$TMP/ok.md" --timeout 3 --soft-ok
  [ "$rc" -eq 0 ] && pass "a 200 link passes" || bad "200 should pass (rc=$rc)"
else
  bad "could not start the local status stub"
fi
kill "$SERVER_PID" 2>/dev/null || true; SERVER_PID=""

# 9. JSON output shape
run_gate "$TMP/pitch-fr.md" --no-url-check --json
jq -e '.passed == false and (.pitch_patterns|length) >= 1 and (.url_soft|type) == "array"' "$TMP/out" >/dev/null 2>&1 \
  && pass "--json reports passed=false + the matched pattern" || bad "json output shape"

# 10. missing file -> usage error (2), distinct from a gate failure (1)
node "$GATE" --file "$TMP/does-not-exist.md" >/dev/null 2>&1
[ $? -eq 2 ] && pass "missing file exits 2 (usage/IO), not 1" || bad "missing file should exit 2"

# 11. no args -> usage error
node "$GATE" >/dev/null 2>&1
[ $? -eq 2 ] && pass "no arguments exits 2" || bad "no arguments should exit 2"

# 12. stdin form
printf 'Statut success, 0 echec.\n' | node "$GATE" -f - --no-url-check >/dev/null 2>&1
[ $? -eq 0 ] && pass "reads body from stdin (-f -)" || bad "stdin form should pass"

exit "$fail"
