# MonDE Claude Code cloud environment

Claude Cloud is a preconfigured engine that enables team run it's own set of rules in the Claude.

The key goal is to enable the team to run the scheduled tasks on the same configured environment without requester presence.

**Example:**
  
  **Situation:** Current task is scheduled on one of team members Claude Desktop that have everything setup, MCPs, plugin configs, variables etc. When we try to switch to routines in Claude Code, default cloud environment lacks permissions and configs due to changes in default connectors or if run from local user laptop it works as long as user is active

  **Task:** We need to run `monetization-summary` plugin to create daily insight into Slack and Confluence channel for MonDE. It should be user agnostic. We would like to have same configuration of environment regardless who is running it

  **Action:** We can create Claude Cloud Environment that inherits same settings across different scheduling tasks.

## Structure

```bash
monde-claude-setup/
  Makefile
  build-setup.sh           # builds the setup script
  monde-cloud-env/
    environment/           # what lands on the cloud machine: a mirror of $HOME
    output_script/
      setup-script.sh      # GENERATED from environment/; paste into the environment form
```

## What is in `environment/`

Each file goes to the same path under `$HOME` on the machine.

| Path | Purpose |
|---|---|
| `.config/<plugin>/` | Config files a plugin reads |
| `.claude/settings.json` | Pre-approved tools |
| `.claude/CLAUDE.md` | Notes every cloud session must know |
| `.mcp.json` | MCP servers. Also added to `~/.claude.json`, where Claude Code reads user-level servers |
| `.claude/skills/cloud-env-check/` | `/cloud-env-check`, which checks the environment |

Skip a step the plugin does not need. Changing an existing plugin's config is steps 4 and 5 only.

Do not put tokens or passwords in `environment/`. The setup script is readable by everyone who
uses the environment.

## One-time setup (per person)

1. In Claude, connect **Slack** and **Atlassian** (Customize > Connectors).
2. In Claude's plugin settings, enable the team's plugins from the
   `Wikia/fandom_plugins_marketplace` organisation marketplace.
3. Create a cloud environment:

   | Field | Value |
   |---|---|
   | Name | `monde` |
   | Repositories | None |
   | Network access | Limited, package managers on, extra domain `docs.aws.amazon.com` |
   | Network secrets | None |
   | Setup script | The whole content of `monde-cloud-env/output_script/setup-script.sh` |
   | Environment variables | None |

## Running a session

From the Claude app: new session > Cloud > `monde`, then pick a repository or none.

From a terminal: run `make set_cloud_env` once and choose `monde`, then
`claude --cloud "<your task>"`.

In every new interactive session, open the connectors menu and click **Use** next to Slack and
Atlassian. Then run `/cloud-env-check`: every row must be PASS, with marketplace reach `blocked`.

## Limits

- An environment cannot be created or updated from the CLI. Paste the values into the form.
- An environment is visible only to its creator, until an organisation Owner makes it
  organisation-wide. Until then each person creates their own copy.
- The CLI cannot switch the environment by name; the pick in `/remote-env` is manual. The ID of the
  picked environment is stored only in that person's `~/.claude/settings.json`.
- If a repository is not in the repository picker, the Claude GitHub App has no access to it. Ask a
  Wikia GitHub organisation owner to add it.
- Connector tools are named `mcp__Slack__*` and `mcp__Atlassian__*` in the cloud.
- Manual-only skills (`/bi-weekly-reporter`, `/monetization-summary:configure`) are hidden from
  the model, so `/cloud-env-check` cannot see them. Type the command to confirm it is offered.
- `monetization-summary:artifact-report` does not work in the cloud: it needs a locally stored
  artifact URL.
- Scheduled routines belong to one account and post as that person.
