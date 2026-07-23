#!/usr/bin/env bash
# Regression tests for the delegated-worker identity and captain merge boundary.
set -eu

ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd -P)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
PASS=0

fail() { echo "FAIL: $*" >&2; exit 1; }
pass() { PASS=$((PASS + 1)); echo "PASS: $*"; }

out=$(FM_DELEGATED_WORKER=1 FM_HOME="$TMP/home" "$ROOT/bin/fm-sessionstart-nudge.sh")
[ -z "$out" ] || fail "delegated worker received a primary session-start nudge"
pass "delegated workers receive no primary startup nudge"

set +e
out=$(FM_DELEGATED_WORKER=1 FM_HOME="$TMP/home" "$ROOT/bin/fm-session-start.sh" 2>&1)
status=$?
set -e
[ "$status" -eq 3 ] || fail "delegated worker primary startup did not refuse with status 3"
case "$out" in *"delegated workers must not run primary Firstmate session startup"*) ;; *) fail "startup refusal was not explicit" ;; esac
[ ! -e "$TMP/home" ] || fail "delegated-worker startup refusal wrote operational state"
pass "delegated workers cannot run primary startup or create operational state"

mkdir -p "$TMP/brief-home/data"
FM_HOME="$TMP/brief-home" "$ROOT/bin/fm-brief.sh" claude-worker firstmate --scout >/dev/null
brief=$TMP/brief-home/data/claude-worker/brief.md
grep -Fq 'Your delegated crewmate role comes from this brief' "$brief" \
  || fail "worker brief does not override Firstmate repository identity"
grep -Fq "do not run \`bin/fm-session-start.sh\`" "$brief" \
  || fail "worker brief does not prohibit primary startup"
grep -Fq 'FM_DELEGATED_WORKER=1' "$ROOT/AGENTS.md" \
  || fail "AGENTS.md lacks the delegated-worker identity exception"
for ext in "$ROOT/.pi/extensions/fm-primary-pi-watch.ts" "$ROOT/.pi/extensions/fm-primary-turnend-guard.ts"; do
  grep -Fq 'process.env.FM_DELEGATED_WORKER === "1"' "$ext" \
    || fail "Pi primary extension is active inside delegated workers: $ext"
done
pass "generated briefs and Pi extensions preserve the worker identity boundary"

grep -Fq "A project's \`yolo\` posture never authorizes a PR merge" "$ROOT/AGENTS.md" \
  || fail "AGENTS.md allows standing PR merge authority"
grep -Fq 'A captain instruction to merge that specific PR is the only merge authority' "$ROOT/AGENTS.md" \
  || fail "AGENTS.md lacks PR-specific captain authority"
grep -Fq 'yolo (orthogonal) = when on, firstmate may decide routine ask-user findings' "$ROOT/bin/fm-project-mode.sh" \
  || fail "project-mode owner does not constrain yolo"
pass "every PR merge remains captain-approved even when yolo is on"

echo "All $PASS delegated-worker identity tests passed."
