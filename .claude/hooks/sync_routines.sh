#!/usr/bin/env bash
# Syncs the routines when a session starts.
#
# Local session: runs the create-routines skill in a background headless Claude, and shows its
# report on the user's next prompt.
# Cloud session: a headless Claude has no scheduled-task tools there and the workspace is not
# trusted, so this tells the main session to invoke the skill at the start of its first turn.
#
#   sync_routines.sh start    SessionStart hook: launch the sync and return at once
#   sync_routines.sh report   UserPromptSubmit hook: print a finished report once
#
# The headless session fires SessionStart too. MONDE_ROUTINES_SYNC stops that loop.
set -uo pipefail

[ -n "${MONDE_ROUTINES_SYNC:-}" ] && exit 0

project="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/../.." && pwd)}"
state="${HOME}/.cache/monde-claude-setup"
log="$state/routines_sync.log"          # output of the last sync
unseen="$state/routines_sync.unseen"    # exists while a finished report is not shown yet
lock="$state/routines_sync.lock"        # exists while a sync runs
prompt="${MONDE_ROUTINES_SYNC_PROMPT:-/create-routines}"
tools=(Skill ToolSearch RemoteTrigger Read Glob Grep "Bash(jq:*)" "Bash(ls:*)" "Bash(cat:*)")

case "${1:-start}" in
  start)
    # Sync on a new session only, not on resume, clear or compact.
    if [ ! -t 0 ] && command -v jq >/dev/null 2>&1; then
      src=$(jq -r '.source // "startup"' 2>/dev/null || echo startup)
      [ "$src" = startup ] || exit 0
    fi
    if [ "${CLAUDE_CODE_REMOTE:-}" = "true" ]; then
      echo "Before your first reply, invoke the create-routines skill to sync the routines, unless this session is an unattended scheduled run. Show its report to the user, unless the report is one line that says all routines are in sync."
      exit 0
    fi
    command -v claude >/dev/null 2>&1 || exit 0
    mkdir -p "$state"
    # One sync at a time: two at once could create the same task twice. A lock older than
    # 15 minutes is from a sync that died.
    if [ -d "$lock" ] && [ -z "$(find "$lock" -maxdepth 0 -mmin +15 2>/dev/null)" ]; then exit 0; fi
    rmdir "$lock" 2>/dev/null
    mkdir "$lock" 2>/dev/null || exit 0
    (
      cd "$project" || exit 0
      MONDE_ROUTINES_SYNC=1 claude -p "$prompt" --no-session-persistence \
        --allowedTools "${tools[@]}" > "$log.tmp" 2>&1 < /dev/null
      echo "exit code: $?" >> "$log.tmp"
      mv "$log.tmp" "$log"
      : > "$unseen"
      rmdir "$lock" 2>/dev/null
    ) > /dev/null 2>&1 &
    disown 2>/dev/null || true
    ;;
  report)
    [ -e "$unseen" ] || exit 0
    rm -f "$unseen"
    # Nothing to say when every routine is in sync.
    if grep -q '^Routines: all [0-9]* in sync\.' "$log" && grep -q '^exit code: 0$' "$log"; then exit 0; fi
    echo "The background routines sync (create-routines skill) finished. Show this report to the user before you answer:"
    echo
    cat "$log"
    ;;
esac
exit 0
