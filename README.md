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
  .claude/settings.json    # pre-approved tools, and the hook that installs .config/
  .config/<plugin>/        # config files a plugin reads
  .mcp.json                # project MCP servers
  CLAUDE.md                # notes every session in this repo must know
```

The repository is the configuration. A cloud session that has this repository as its working
directory loads these files as project-level settings. There is no setup script and no build step.

| Path | Purpose |
|---|---|
| `.claude/settings.json` | Pre-approved Slack, Atlassian and `jq` tools. Its SessionStart hook copies `.config/` to `$HOME/.config/` in cloud sessions |
| `.config/<plugin>/` | Config files a plugin reads from `$HOME/.config/<plugin>/` |
| `.mcp.json` | MCP servers offered to the session |
| `CLAUDE.md` | Notes every session must know |

The hook runs only when `CLAUDE_CODE_REMOTE` is `true`, so opening this repository on a laptop
does not overwrite your own `~/.config`.

To change a plugin's config, edit the file under `.config/` and merge to the branch the sessions
use. The next session picks it up.

Do not put tokens or passwords in this repository.

## One-time setup (per person)

1. In Claude, connect **Slack** and **Atlassian** (Customize > Connectors).
2. In Claude's plugin settings, enable the team's plugins from the
   `Wikia/fandom_plugins_marketplace` organisation marketplace.
3. Create a cloud environment:

   | Field | Value |
   |---|---|
   | Name | `monde-claude-setup` |
   | Network access | Limited, package managers on, extra domain `docs.aws.amazon.com` |
   | Network secrets | None |
   | Setup script | Empty |
   | Environment variables | None |

## Running a session

Every session and scheduled task must use the repository `Wikia/monde-claude-setup`. A run with
no repository gets none of the settings.

From the Claude app: new session > Cloud > `monde-claude-setup`, then pick `Wikia/monde-claude-setup`.

From a terminal: in a checkout of this repository, run `/remote-env` once and choose `monde-claude-setup`,
then `claude --cloud "<your task>"`.

In every new interactive session, open the connectors menu and click **Use** next to Slack and
Atlassian.

Settings are read at session start. A session that started before a change does not see it.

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
  the model. Type the command to confirm it is offered.
- `monetization-summary:artifact-report` does not work in the cloud: it needs a locally stored
  artifact URL.
- Scheduled routines belong to one account and post as that person.
