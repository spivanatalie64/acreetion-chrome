#!/usr/bin/env bash
# Deploys the AcreetionOS Fast Chrome config on this machine:
#   user flags  -> ~/.config/chrome-flags.conf     (no root)
#   policy      -> /etc/opt/chrome/policies/managed/acreetion-fast.json (root)
#   theme       -> packs theme/theme.crx            (install once, see below)
# Flags and policy take effect on Chrome's next launch; this script never
# restarts a running Chrome.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MARKER='# acreetion-chrome'
FLAGS_DST="${XDG_CONFIG_HOME:-$HOME/.config}/chrome-flags.conf"
POLICY_DST="/etc/opt/chrome/policies/managed/acreetion-fast.json"

# --- user flags -------------------------------------------------------------
# Refuse to clobber a flags file we don't manage: someone else's flags are
# load-bearing for their setup, and silently replacing them is not our call.
if [[ -f "$FLAGS_DST" ]] && ! grep -q "$MARKER" "$FLAGS_DST"; then
    echo "ERROR: $FLAGS_DST exists but is not managed by acreetion-chrome." >&2
    echo "Merge flags/chrome-flags.conf into it by hand, then rerun." >&2
    exit 1
fi
install -m 644 "$REPO_DIR/flags/chrome-flags.conf" "$FLAGS_DST"
echo "flags  -> $FLAGS_DST"

# --- managed policy ---------------------------------------------------------
# Written as a separate file next to acreetion-sync-lock.json: Chrome reads
# every *.json in managed/, so there is no need to touch the existing one.
if [[ ${EUID} -eq 0 ]]; then
    install -m 644 "$REPO_DIR/policies/acreetion-fast.json" "$POLICY_DST"
    echo "policy -> $POLICY_DST"
else
    echo "policy -> skipped (needs root): sudo $0"
fi

# --- theme ------------------------------------------------------------------
# Pack into ./theme.crx + ./theme.pem (Chrome writes them next to the dir);
# the .pem is the signing key and is gitignored, same convention as
# ~/acreetion-ext-pack.
if command -v google-chrome-stable >/dev/null 2>&1; then
    pack_args=(--pack-extension="$REPO_DIR/theme")
    # Chrome refuses to repack once theme.pem exists unless the key is passed
    # explicitly — pass it so install.sh stays idempotent.
    if [[ -f "$REPO_DIR/theme.pem" ]]; then
        pack_args+=(--pack-extension-key="$REPO_DIR/theme.pem")
    fi
    google-chrome-stable "${pack_args[@]}" >/dev/null
    echo "theme  -> $REPO_DIR/theme.crx"
    echo
    echo "One-time manual step: open chrome://themes and drag theme.crx"
    echo "onto the page (Chrome does not allow programmatic crx installs)."
else
    echo "theme  -> google-chrome-stable not found, skipped"
fi

echo
echo "Restart Chrome to pick up flags + policy, then check chrome://version"
echo "(command line) and chrome://policy (applied policies)."
