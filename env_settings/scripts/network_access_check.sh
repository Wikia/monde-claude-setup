#!/usr/bin/env bash
# Compares env_settings/configs/network_access.yaml with what this session can really reach.
# The environment form cannot be read from inside a session, so the check probes hosts.
#
#   type: none     no host is reachable
#   type: limited  only allowed_domains are reachable, plus package registries when
#                  package_manager is true (default: false)
#   type: full     any host is reachable
#
# On a mismatch it prints a SessionStart hook result: a warning shown to the user, and context
# that tells Claude to repeat the warning. It prints nothing when the two agree. Always exits 0.
# Usage: network_access_check.sh [path/to/network_access.yaml]
set -uo pipefail

config="${1:-$(cd "$(dirname "$0")/../configs" && pwd)/network_access.yaml}"
timeout="${NETWORK_CHECK_TIMEOUT:-6}"
canary_hosts=(example.com www.wikipedia.org)          # must be blocked unless type is full
registry_hosts=(registry.npmjs.org pypi.org)          # follow package_manager

problems=()

emit() {
  [ "${#problems[@]}" -eq 0 ] && exit 0
  local list warn ctx
  list=$(printf -- '- %s\n' "${problems[@]}")
  warn="⚠️ WARNING: Cloud environment network access differs from env_settings/configs/network_access.yaml:
$list
Fix the environment form, or update the file."
  ctx="Start your first reply with this warning to the user, before anything else:

$warn"
  if command -v jq >/dev/null 2>&1; then
    jq -n --arg warn "$warn" --arg ctx "$ctx" '{
      systemMessage: $warn,
      hookSpecificOutput: {
        hookEventName: "SessionStart",
        additionalContext: $ctx
      }
    }'
  else
    printf '%s\n' "$ctx"
  fi
  exit 0
}

if [ ! -r "$config" ]; then
  problems+=("config file not found: $config")
  emit
fi

# The file is flat, so a line parser is enough. A leading "- " on top-level keys is accepted.
value_of() {
  sed -n -E "s/^(- )?$1:[[:space:]]*([^#]*).*/\2/p" "$config" | head -1 | tr -d "\"' " | tr '[:upper:]' '[:lower:]'
}
type=$(value_of type)
package_manager=$(value_of package_manager)
allowed=()
while IFS= read -r d; do allowed+=("$d"); done < <(
  awk '
    /^(- )?allowed_domains:/ { on = 1; next }
    on && /^[[:space:]]+-[[:space:]]/ { sub(/^[[:space:]]+-[[:space:]]*/, ""); sub(/[[:space:]]*(#.*)?$/, ""); gsub(/["\047]/, ""); if ($0 != "") print; next }
    on && /^[^[:space:]#]/ { on = 0 }
  ' "$config"
)

# Probe only the hosts that the type's rules read.
case "$type" in
  none)    hosts=("${canary_hosts[@]}" "${registry_hosts[@]}") ;;
  limited) hosts=("${canary_hosts[@]}" "${registry_hosts[@]}" ${allowed[@]+"${allowed[@]}"}) ;;
  full)    hosts=("${canary_hosts[@]}") ;;
  *)
    problems+=("type must be none, limited or full; found '${type:-nothing}'")
    emit
    ;;
esac

# Reachable = an HTTP answer that does not come from the egress proxy's block page.
# A probe leaves a file named after the host when the host is reachable.
probe_dir=$(mktemp -d)
trap 'rm -rf "$probe_dir"' EXIT
probe() {
  local headers
  headers=$(curl -sS -o /dev/null -D - --max-time "$timeout" "https://$1" 2>/dev/null) \
    && ! grep -qi '^x-deny-reason:' <<<"$headers" \
    && : > "$probe_dir/$1"
}
reachable() { [ -e "$probe_dir/$1" ]; }

in_allowed() {
  local d
  for d in ${allowed[@]+"${allowed[@]}"}; do [ "$d" = "$1" ] && return 0; done
  return 1
}

for h in "${hosts[@]}"; do probe "$h" & done
wait

case "$type" in
  none)
    for h in "${hosts[@]}"; do
      reachable "$h" && problems+=("type is none, but $h is reachable")
    done
    ;;
  limited)
    for h in ${allowed[@]+"${allowed[@]}"}; do
      reachable "$h" || problems+=("allowed domain $h is not reachable")
    done
    for h in "${canary_hosts[@]}"; do
      in_allowed "$h" && continue
      reachable "$h" && problems+=("type is limited, but $h is reachable and is not in allowed_domains")
    done
    for h in "${registry_hosts[@]}"; do
      in_allowed "$h" && continue
      if [ "$package_manager" = true ]; then
        reachable "$h" || problems+=("package_manager is true, but $h is not reachable")
      else
        reachable "$h" && problems+=("package_manager is not true, but $h is reachable")
      fi
    done
    ;;
  full)
    for h in "${hosts[@]}"; do
      reachable "$h" || problems+=("type is full, but $h is not reachable")
    done
    ;;
esac

emit
