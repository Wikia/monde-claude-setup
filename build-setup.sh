#!/usr/bin/env bash
# Builds <env-dir>/output_script/setup-script.sh from <env-dir>/environment, a mirror of $HOME on the
# cloud machine. Every file is written to the same path under $HOME.
# Claude Code does not read ~/.mcp.json, so its servers are also added to ~/.claude.json.
# Usage: build-setup.sh <env-dir>
set -euo pipefail

env_dir="$(cd "${1:?usage: build-setup.sh <env-dir>}" && pwd)"
name="$(basename "$env_dir")"
out="$env_dir/output_script/setup-script.sh"
mkdir -p "$(dirname "$out")"
eof=CLOUD_ENV_EOF

{
  cat <<HEAD
#!/usr/bin/env bash
set -euo pipefail
H="\${HOME:-/root}"

HEAD
  cd "$env_dir/environment"
  files=$(find . -type f ! -name .DS_Store | LC_ALL=C sort | sed 's|^\./||')
  echo "$files" | xargs -n1 dirname | sort -u | grep -vx "\." | sed 's|.*|mkdir -p "$H/&"|'
  echo
  echo "$files" | while IFS= read -r f; do
    if grep -qx "$eof" "$f"; then echo "build-setup: $f contains the line $eof" >&2; exit 1; fi
    printf "cat > \"\$H/%s\" <<'%s'\n" "$f" "$eof"
    cat "$f"
    printf "%s\n\n" "$eof"
  done
  if [ -s .mcp.json ]; then
    cat <<'MCP'
# User-level MCP servers live in ~/.claude.json.
[ -s "$H/.claude.json" ] || echo '{}' > "$H/.claude.json"
jq -s '.[0] * {mcpServers: ((.[0].mcpServers // {}) + .[1].mcpServers)}' "$H/.claude.json" "$H/.mcp.json" \
  > "$H/.claude.json.tmp" && mv "$H/.claude.json.tmp" "$H/.claude.json"

MCP
  fi
  echo "echo \"$name setup: done\""
} > "$out"

size=$(wc -c < "$out" | tr -d ' ')
[ "$size" -le 65536 ] || { echo "build-setup: $out is $size bytes; the field limit is 65536" >&2; exit 1; }
echo "wrote $out ($size bytes; limit 65536)"
