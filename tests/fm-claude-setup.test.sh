#!/usr/bin/env bash
# Behavior tests for Firstmate Claude's public, local-only setup contract.
set -eu

ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd -P)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
PASS=0

fail() { echo "FAIL: $*" >&2; exit 1; }
pass() { PASS=$((PASS + 1)); echo "PASS: $*"; }

file_mode() {
  if [ "$(uname)" = Darwin ]; then stat -f %Lp "$1"; else stat -c %a "$1"; fi
}

home=$TMP/clean-home
mkdir -p "$home"
out=$(FM_HOME="$home" "$ROOT/bin/fm-claude-setup.sh")
for name in claude-profile crew-harness secondmate-harness crew-dispatch.json; do
  cmp -s "$ROOT/docs/examples/$name" "$home/config/$name" \
    || fail "installed config/$name differs from its public example"
  [ "$(file_mode "$home/config/$name")" = 600 ] \
    || fail "config/$name is not owner-only"
done
for private in data state projects .env .no-mistakes; do
  [ ! -e "$home/$private" ] || fail "setup created private operational path $private"
done
case "$out" in *"Firstmate Claude local configuration is ready."*) ;; *) fail "setup did not report readiness" ;; esac
pass "clean setup installs only the four documented local config files"

before=$(find "$home/config" -type f -exec shasum -a 256 {} \; | sort)
out=$(FM_HOME="$home" "$ROOT/bin/fm-claude-setup.sh")
after=$(find "$home/config" -type f -exec shasum -a 256 {} \; | sort)
[ "$before" = "$after" ] || fail "idempotent setup changed matching config bytes"
case "$out" in *"unchanged: config/crew-dispatch.json"*) ;; *) fail "repeat setup did not report unchanged files" ;; esac
FM_HOME="$home" "$ROOT/bin/fm-claude-setup.sh" --check >/dev/null
pass "repeated setup and read-only check preserve matching configuration"

printf '%s\n' custom > "$home/config/crew-harness"
if FM_HOME="$home" "$ROOT/bin/fm-claude-setup.sh" >"$TMP/divergent.out" 2>"$TMP/divergent.err"; then
  fail "setup overwrote or accepted divergent local configuration"
fi
[ "$(cat "$home/config/crew-harness")" = custom ] || fail "setup changed divergent local configuration"
grep -q 'refusing to overwrite' "$TMP/divergent.err" || fail "divergent refusal was not explained"
pass "divergent local configuration is preserved and refused"

partial=$TMP/partial-home
mkdir -p "$partial/config"
printf '%s\n' custom > "$partial/config/crew-harness"
if FM_HOME="$partial" "$ROOT/bin/fm-claude-setup.sh" >/dev/null 2>"$TMP/partial.err"; then
  fail "setup accepted a partial home with divergent local configuration"
fi
[ "$(find "$partial/config" -type f | wc -l | tr -d ' ')" = 1 ] \
  || fail "preflight failure partially installed Claude defaults"
[ "$(cat "$partial/config/crew-harness")" = custom ] || fail "preflight failure changed the custom file"
pass "setup preflights every destination before installing any default"

linked=$TMP/linked-home
mkdir -p "$linked" "$TMP/elsewhere"
ln -s "$TMP/elsewhere" "$linked/config"
if FM_HOME="$linked" "$ROOT/bin/fm-claude-setup.sh" >/dev/null 2>"$TMP/link.err"; then
  fail "setup followed a linked config directory"
fi
[ -z "$(find "$TMP/elsewhere" -mindepth 1 -print -quit)" ] || fail "linked config target was modified"
pass "setup refuses linked configuration directories"

# The public dispatch defaults are native-Claude only: every harness (rule uses
# and the default) is claude, every model is a native Claude family, and no rule
# uses the quota-balanced selector, so no OpenAI/Codex/Pi/Grok or quota tool is
# implied by the standard setup.
jq -e '
  ([(.rules[]? | (if (.use|type)=="array" then .use[] else .use end)), .default]
    | map(.harness) | all(. == "claude"))
  and ([(.rules[]? | (if (.use|type)=="array" then .use[] else .use end)), .default]
    | map(.model) | all(. == "opus" or . == "sonnet" or . == "haiku"))
  and ([.rules[]? | .select? // empty] | index("quota-balanced") == null)
  and ([(.rules[]? | (if (.use|type)=="array" then .use[] else .use end)), .default]
    | map(.model) | (index("opus") != null and index("sonnet") != null and index("haiku") != null))
' "$ROOT/docs/examples/crew-dispatch.json" >/dev/null \
  || fail "public dispatch profile is not native-Claude-only across Opus, Sonnet, and Haiku"
[ "$(cat "$ROOT/docs/examples/claude-profile")" = 'v1' ] \
  || fail "public claude-profile marker is not v1"
[ "$(cat "$ROOT/docs/examples/crew-harness")" = 'claude' ] \
  || fail "public crew harness default is not native claude"
[ "$(cat "$ROOT/docs/examples/secondmate-harness")" = 'claude sonnet high' ] \
  || fail "public secondmate default is not native Claude Sonnet at high effort"
pass "public profiles are native-Claude-only across Opus, Sonnet, and Haiku without quota-balanced"

common_tools=$(grep '^COMMON_TOOLS=' "$ROOT/bin/fm-bootstrap.sh")
case " $common_tools " in
  *' codex '*|*' grok '*|*' pi '*|*' quota-axi '*)
    fail "standard Claude bootstrap requires an unsupported tool: $common_tools" ;;
esac
pass "standard bootstrap requires no native Codex, Grok, Pi, or quota tool"

echo "All $PASS Firstmate Claude setup tests passed."
