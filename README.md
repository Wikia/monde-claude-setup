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
  .claude/
    settings.json                 # pre-approved tools and the session hooks
    skills/create-routines/       # /create-routines: syncs routines/ with cloud scheduled tasks
  .config/<plugin>/               # config files a plugin reads
  .mcp.json                       # project MCP servers
  CLAUDE.md                       # notes every session in this repo must know
  Makefile                        # the targets the hooks call
  env_settings/
    configs/
      network_access.yaml         # the network access the environment form must have
      network_secrets.yaml.example
      secrets.env.example
    scripts/
      network_access_check.sh     # compares network_access.yaml with what the session can reach
      sync_routines.sh            # tells the session to run the routines sync
  routines/<routine>/ROUTINE.md   # one scheduled task per folder
```

The repository is the configuration. A cloud session that has this repository as its working
directory loads these files as project-level settings. There is no setup script and no build step.

| Path | Purpose |
|---|---|
| `.claude/settings.json` | Pre-approved Slack, Atlassian and `jq` tools, and the hooks below |
| `.claude/skills/create-routines/` | The skill that makes the user's cloud scheduled tasks match `routines/` |
| `.claude/skills/slack-report/`, `.claude/skills/bi-weekly-reporter/` | Copies of the two MonDE plugins' skills from `Wikia/fandom_plugins_marketplace`. A cloud session cannot clone that repository, so the routines use these copies. Change the original first, then copy it here again |
| `.config/<plugin>/` | Config files a plugin reads from `$HOME/.config/<plugin>/` |
| `.mcp.json` | MCP servers definitions |
| `CLAUDE.md` | Notes every session must know |
| `Makefile` | `set_cloud_env`, `check_env_settings` and `sync_routines`, called by the hooks |
| `env_settings/configs/` | What the environment form must contain. The form cannot be read or set from a session, so these files are the record |
| `env_settings/scripts/` | The scripts behind the Makefile targets |
| `routines/` | The scheduled tasks, one folder each |

Do not put tokens or passwords in this repository. Copy the `.example` files and keep the real
values out of git.

## Hooks

All hooks run only when `CLAUDE_CODE_REMOTE` is `true`, so opening this repository on a laptop
changes nothing there.

| Event | Target | What it does |
|---|---|---|
| SessionStart | `make set_cloud_env` | Appends a line to `/tmp/monde-session-start-hook.log`, then copies `.config/` to `$HOME/.config/` |
| SessionStart | `make check_env_settings` | Runs `network_access_check.sh`. If the session's network access differs from `network_access.yaml`, the user gets a `⚠️ WARNING` that lists each difference |
| SessionStart | `make sync_routines` | Tells the session to invoke `/create-routines` at the start of its first turn |

Settings are read at session start. A session that started before a change does not see it.

## Environment settings

`env_settings/configs/network_access.yaml`:

| Key | Meaning |
|---|---|
| `type` | `none`, `limited` or `full` |
| `allowed_domains` | The extra domains of a `limited` environment |
| `package_manager` | Whether package registries are reachable. Default: false |

The check probes hosts, because the form itself cannot be read. It sees a missing allowed domain
and a wrong `type`. It does not see an extra domain that the form allows and the file does not.

## Routines

Each folder `routines/<routine>/` is one cloud scheduled task. The folder name is the task name.
`ROUTINE.md` holds the settings in its front matter and the prompt in its body:

```markdown
---
schedule: 0 7 * * 1-5   # 5-field cron
cet_tz: true            # true: Europe/Warsaw time. false or missing: UTC
enabled: true           # missing: false
connectors: [Slack]     # claude.ai connectors the run needs. missing: none
owner: you@fandom.com   # Claude login email of the one person who runs the routine. missing: nobody syncs it
---

The prompt of the scheduled task.
```

`/create-routines` syncs the folders with the user's scheduled tasks:

| Situation | Action |
|---|---|
| The routine has another owner, or none | Skip. Nothing is created, changed or removed |
| No task has the folder name | Create it, with the `monde-claude-setup` environment |
| One task has the folder name and is equal to `ROUTINE.md` | Skip |
| One task has the folder name and differs from `ROUTINE.md` | Update the task: prompt, schedule, enabled state, connectors |
| Two or more tasks have the folder name | Update one, leave the others, report their links |
| A task of this repository has no folder | Remove it |

The rows below the first one apply to the owner's session only.

**Ownership.** A scheduled task belongs to one account and posts as that person. `owner` is the
shared state that keeps a routine on one account: only the owner's session creates or updates the
task, and every other session skips it. The sync identifies the person by the email of their Claude
login (`claude auth status`, or `oauthAccount.emailAddress` in `.claude.json`, which also works in a
cloud session), not by the git email, which can differ. If it cannot find that
email, it changes nothing.

To hand a routine over, change `owner` in a commit. The new owner's next session creates the
task. The previous owner deletes their own task at https://claude.ai/code/routines; the sync
reports it but does not remove it.

**Repositories and connectors.** The scheduled-task tools cannot attach a repository, and in this
organisation they refuse connectors. After the sync creates a task, open its link from the report
and add the repositories `Wikia/monde-claude-setup` and `Wikia/fandom_plugins_marketplace`, and
the connectors the report names. The report repeats the reminder until they are attached.

**Removal.** The sync never removes, disables or renames a task that you set up by hand. It
removes only a task of this repository whose folder is gone. A session cannot delete a task, so
"remove" disables it and renames it to `<name> (removed - delete me)`.

To change a plugin's config or a routine, edit the file and merge to the branch the sessions use.
The next session picks it up and updates the task.

## One-time setup (per person)

1. In Claude, connect **Slack** and **Atlassian** (Customize > Connectors).
2. In Claude's plugin settings, enable the team's plugins from the
   `Wikia/fandom_plugins_marketplace` organisation marketplace.
3. Create a cloud environment:

   | Field | Value |
   |---|---|
   | Name | `monde-claude-setup` |
   | Network access | As in `env_settings/configs/network_access.yaml`: Limited, package managers on, extra domains `docs.aws.amazon.com` and `knowledge-mcp.global.api.aws` |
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
- A scheduled task cannot be deleted from a session. Delete it at https://claude.ai/code/routines.
- A cloud session has no storage that survives the session. The routine name is the only link
  between a folder and its task.
