#!/usr/bin/env bash
# Prints "true" if the Claude login email (CLAUDE_CODE_USER_EMAIL, set in cloud sessions) is a
# line in CODEOWNERS, else "false". Case is ignored.
email="${CLAUDE_CODE_USER_EMAIL:-}"
[ -n "$email" ] && grep -qixF -- "$email" "${CLAUDE_PROJECT_DIR:-.}/CODEOWNERS" 2>/dev/null && echo true || echo false
