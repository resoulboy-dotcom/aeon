#!/usr/bin/env bash
# publish-gate.sh - thin wrapper over scripts/publish-gate.mjs.
#
# Kept as a .sh entry point so skills can call a stable path regardless of the
# harness, but the logic lives once, in publish-gate.mjs (testable with node).
#
#   bash scripts/publish-gate.sh --skill digest --file /tmp/digest.md
#   exit 0 = pass, 1 = violations, 2 = usage/IO error
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec node "$DIR/publish-gate.mjs" "$@"
