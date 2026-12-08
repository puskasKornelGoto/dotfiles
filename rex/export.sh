#!/bin/sh
# Export the Rex for Mac app settings into rex/settings.plist.
#
# Rex stores its app settings in macOS preferences (domain com.superlogical.rex),
# not in a file. This keeps only real user settings and drops window frames,
# session IDs, activity history, update timestamps and other internal state.
set -eu

DIR="$(cd "$(dirname "$0")" && pwd)"
DOMAIN="${REX_DEFAULTS_DOMAIN:-com.superlogical.rex}"  # override only for testing
TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

defaults export "$DOMAIN" "$TMP"

python3 -I - "$TMP" "$DIR/settings.plist" <<'PY'
import plistlib, sys

src, dst = sys.argv[1], sys.argv[2]
with open(src, "rb") as f:
    prefs = plistlib.load(f)

# keys (or key prefixes) that are settings
keep_prefixes = (
    "Workspace.",
    "rex.agents.",
    "rex.developer-mode-enabled",
    "rex.server.automatic-restart-enabled",
    "rex.server.block-plugin-reload-enabled",
    "SUAutomaticallyUpdate",
    "SUEnableAutomaticChecks",
)
# internal state, never exported
drop_prefixes = (
    "Workspace.launchKey",
    "Workspace.lastFocusedSession",
    "Workspace.programActivitySeen",
    "Workspace.activityGroupingResetToPriority",
)

out = {
    k: v
    for k, v in prefs.items()
    if k.startswith(keep_prefixes) and not k.startswith(drop_prefixes)
}
with open(dst, "wb") as f:
    plistlib.dump(out, f, fmt=plistlib.FMT_XML, sort_keys=True)
print(f"exported {len(out)} settings -> {dst}")
PY
