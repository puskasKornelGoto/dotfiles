#!/bin/sh
# Import rex/settings.plist into the Rex for Mac app settings.
#
# The settings are merged into the current preferences (other keys are kept).
# Quit Rex before running this from another terminal, or restart Rex afterwards:
# a running Rex may write its in-memory settings back over the imported ones.
set -eu

DIR="$(cd "$(dirname "$0")" && pwd)"
DOMAIN="${REX_DEFAULTS_DOMAIN:-com.superlogical.rex}"  # override only for testing
TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

defaults export "$DOMAIN" "$TMP" 2>/dev/null || printf '%s' '<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict/></plist>' > "$TMP"

python3 -I - "$TMP" "$DIR/settings.plist" <<'PY'
import plistlib, sys

current_path, settings_path = sys.argv[1], sys.argv[2]
with open(current_path, "rb") as f:
    current = plistlib.load(f)
with open(settings_path, "rb") as f:
    settings = plistlib.load(f)

changed = [k for k, v in settings.items() if current.get(k) != v]
current.update(settings)
with open(current_path, "wb") as f:
    plistlib.dump(current, f)
print(f"{len(settings)} settings, {len(changed)} changed")
for k in changed:
    print(f"  {k} = {settings[k]!r}")
PY

defaults import "$DOMAIN" "$TMP"
echo "done - restart Rex to apply"
