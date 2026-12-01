#!/usr/bin/env bash
set -euo pipefail
H="${HOME:-/root}"

mkdir -p "$H/.claude"
mkdir -p "$H/.config/monetization-summary"

cat > "$H/.claude/CLAUDE.md" <<'CLOUD_ENV_EOF'
CLOUD_ENV_EOF

cat > "$H/.claude/settings.json" <<'CLOUD_ENV_EOF'
{
  "permissions": {
    "allow": [
      "mcp__Slack__slack_read_channel",
      "mcp__Slack__slack_read_thread",
      "mcp__Slack__slack_read_canvas",
      "mcp__Slack__slack_search_public_and_private",
      "mcp__Slack__slack_search_channels",
      "mcp__Slack__slack_search_users",
      "mcp__Slack__slack_send_message",
      "mcp__Atlassian__searchJiraIssuesUsingJql",
      "mcp__Atlassian__getJiraIssue",
      "mcp__Atlassian__searchConfluenceUsingCql",
      "mcp__Atlassian__getConfluencePage",
      "mcp__Atlassian__lookupJiraAccountId",
      "Bash(jq:*)"
    ]
  }
}
CLOUD_ENV_EOF

cat > "$H/.config/monetization-summary/monde-claude-updates.yaml" <<'CLOUD_ENV_EOF'
destination_channel:
  id: "C0BN96UFWDD"
  name: "monde-claude-updates"

monitored_channels:
  - id: "C08DET0LGNL"
    name: "pod-engagement-analytics-eng"
  - id: "C037D3Y3MJB"
    name: "monetization-consent-safety"
  - id: "C05EK8K04AK"
    name: "domain-monetization-video"
  - id: "C024ZQSKG0Z"
    name: "team-data"
  - id: "C046LAUUA14"
    name: "team-data-engineering"
  - id: "C04KM9BN5TM"
    name: "de-mle-internal"
  - id: "C09J6P1JNF8"
    name: "ofmwg"
  - id: "C06CJ382DQF"
    name: "data-owners"
  - id: "C07U4QWJNTX"
    name: "databeat-fandom"
  - id: "C0552TUN6V7"
    name: "monetization-stakeholders"
  - id: "C0BKSR4UP44"
    name: "domain-monetization-internal"

confluence_spaces:
  - key: "DE"
    name: "Data Engineering"
  - key: "Snowflake"
    name: "Snowflake"
  - key: "MonDE"
    name: "Monetization Data Engineering"
  - key: "ADEN"
    name: "Monetization Domain"
  - key: "MUSE"
    name: "Monetization US Engineering (MUSE)"
  - key: "Viz"
    name: "Visualization"

team_members:
  - slack_id: "U070TKK1S3C"
    name: "Adam Zuzo"
  - slack_id: "U0B76S22ANP"
    name: "Samuel Geron"
  - slack_id: "ULZUQ8QVC"
    name: "Jacek Bera"
  - slack_id: "U5NPSNMRA"
    name: "Martyna Urbanek-Trzeciak"

config_canvas_id: "F0BUKR3ENMP"
CLOUD_ENV_EOF

cat > "$H/.mcp.json" <<'CLOUD_ENV_EOF'
{
  "mcpServers": {
    "aws-documentation": {
      "type": "stdio",
      "command": "uvx",
      "args": [
        "awslabs.aws-documentation-mcp-server@latest"
      ]
    }
  }
}
CLOUD_ENV_EOF

# User-level MCP servers live in ~/.claude.json.
[ -s "$H/.claude.json" ] || echo '{}' > "$H/.claude.json"
jq -s '.[0] * {mcpServers: ((.[0].mcpServers // {}) + .[1].mcpServers)}' "$H/.claude.json" "$H/.mcp.json" \
  > "$H/.claude.json.tmp" && mv "$H/.claude.json.tmp" "$H/.claude.json"

echo "monde-cloud-env setup: done"
