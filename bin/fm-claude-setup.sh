#!/usr/bin/env bash
# Install or verify Firstmate Claude's public local defaults in one operational home.
#
# Usage: fm-claude-setup.sh [--check]
#
# The default mode creates config/ when needed and installs these gitignored files
# from docs/examples/: claude-profile, crew-harness, secondmate-harness, and
# crew-dispatch.json. It never writes credentials, data/, state/, projects/, or
# any other private operational material. Existing matching files are unchanged.
# Existing divergent files are never overwritten: the script reports them and
# exits non-zero so an operator's local choices cannot be silently replaced.
#
# --check performs the same validation without creating or changing anything.
# FM_HOME selects the operational home. FM_CONFIG_OVERRIDE selects its config dir.
set -eu

SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
FM_ROOT=${FM_ROOT_OVERRIDE:-$(CDPATH='' cd -- "$SCRIPT_DIR/.." && pwd -P)}
FM_HOME=${FM_HOME:-${FM_ROOT_OVERRIDE:-$FM_ROOT}}
CONFIG=${FM_CONFIG_OVERRIDE:-$FM_HOME/config}
EXAMPLES=$FM_ROOT/docs/examples
MODE=install

case "${1:-}" in
  '') ;;
  --check) MODE=check ;;
  -h|--help)
    sed -n '2,14p' "$0" | sed 's/^# \{0,1\}//'
    exit 0
    ;;
  *) echo "error: usage: fm-claude-setup.sh [--check]" >&2; exit 2 ;;
esac
[ "$#" -le 1 ] || { echo "error: usage: fm-claude-setup.sh [--check]" >&2; exit 2; }

case "$CONFIG" in
  ''|/) echo "error: unsafe Claude config directory: ${CONFIG:-<empty>}" >&2; exit 1 ;;
esac

if [ "$MODE" = install ]; then
  if [ -e "$CONFIG" ] || [ -L "$CONFIG" ]; then
    [ -d "$CONFIG" ] && [ ! -L "$CONFIG" ] \
      || { echo "error: Claude config path is not a safe directory: $CONFIG" >&2; exit 1; }
  else
    config_parent=$(dirname -- "$CONFIG")
    [ -d "$config_parent" ] && [ ! -L "$config_parent" ] \
      || { echo "error: Claude config parent is missing or unsafe: $config_parent" >&2; exit 1; }
    old_umask=$(umask)
    umask 077
    mkdir -- "$CONFIG"
    umask "$old_umask"
  fi
else
  [ -d "$CONFIG" ] && [ ! -L "$CONFIG" ] \
    || { echo "error: Claude config directory is missing or unsafe: $CONFIG" >&2; exit 1; }
fi

preflight_one() {
  local name=$1 source=$2 dest=$CONFIG/$1
  [ -f "$source" ] && [ ! -L "$source" ] \
    || { echo "error: missing safe Claude example: $source" >&2; return 1; }
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    [ -f "$dest" ] && [ ! -L "$dest" ] \
      || { echo "error: Claude config destination is not a regular file: $dest" >&2; return 1; }
    cmp -s "$source" "$dest" \
      || { echo "error: existing config/$name differs from the Claude default; refusing to overwrite it" >&2; return 1; }
  elif [ "$MODE" = check ]; then
    echo "error: missing Claude config file: $dest" >&2
    return 1
  fi
}

preflight_one claude-profile "$EXAMPLES/claude-profile"
preflight_one crew-harness "$EXAMPLES/crew-harness"
preflight_one secondmate-harness "$EXAMPLES/secondmate-harness"
preflight_one crew-dispatch.json "$EXAMPLES/crew-dispatch.json"

install_one() {
  local name=$1 source=$2 dest=$CONFIG/$1 tmp
  [ -f "$source" ] && [ ! -L "$source" ] \
    || { echo "error: missing safe Claude example: $source" >&2; return 1; }
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    [ -f "$dest" ] && [ ! -L "$dest" ] \
      || { echo "error: Claude config destination is not a regular file: $dest" >&2; return 1; }
    if cmp -s "$source" "$dest"; then
      printf 'unchanged: config/%s\n' "$name"
      return 0
    fi
    echo "error: existing config/$name differs from the Claude default; refusing to overwrite it" >&2
    return 1
  fi
  [ "$MODE" = install ] \
    || { echo "error: missing Claude config file: $dest" >&2; return 1; }
  tmp=$(umask 077; mktemp "$CONFIG/.fm-claude-setup.XXXXXX") || return 1
  if ! cat -- "$source" > "$tmp" || ! chmod 600 "$tmp" || ! mv -f -- "$tmp" "$dest"; then
    rm -f -- "$tmp"
    echo "error: could not install Claude config file: $dest" >&2
    return 1
  fi
  printf 'installed: config/%s\n' "$name"
}

failed=0
install_one claude-profile "$EXAMPLES/claude-profile" || failed=1
install_one crew-harness "$EXAMPLES/crew-harness" || failed=1
install_one secondmate-harness "$EXAMPLES/secondmate-harness" || failed=1
install_one crew-dispatch.json "$EXAMPLES/crew-dispatch.json" || failed=1
[ "$failed" -eq 0 ] || exit 1

if [ "$MODE" = check ]; then
  echo "Firstmate Claude local configuration is valid."
else
  echo "Firstmate Claude local configuration is ready."
fi
