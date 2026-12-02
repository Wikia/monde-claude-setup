#!/usr/bin/env bash
# SessionStart hook: tells the session to sync the routines with the create-routines skill at
# the start of its first turn.
#
# The sync must run inside the session. A separate headless Claude cannot do it in the cloud:
# it has no scheduled-task tools, cannot sign in, and the workspace is not trusted.
set -uo pipefail

# Sync on a new session only, not on resume, clear or compact.
if [ ! -t 0 ] && command -v jq >/dev/null 2>&1; then
  src=$(jq -r '.source // "startup"' 2>/dev/null || echo startup)
  [ "$src" = startup ] || exit 0
fi

# An older version of this script ran a background sync and kept its report here. The cloud
# environment can restore these files in every new session, so remove them.
state="$HOME/.cache/monde-claude-setup"
rm -f "$state/routines_sync.log" "$state/routines_sync.log.tmp" "$state/routines_sync.unseen"
rmdir "$state/routines_sync.lock" "$state" 2>/dev/null

echo "Before your first reply, invoke the create-routines skill to sync the routines, unless this session is an unattended scheduled run. Show its report to the user, unless the report is one line that says all routines are in sync."
exit 0
