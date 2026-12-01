Run the MonDE monetization activity summary and post it to Slack. This is an unattended scheduled run: do not ask questions. If something blocks the run, post nothing and report the failure in the run notification.

SCOPE LIMIT: the only thing this task sends or publishes is ONE Slack message to the destination channel. Do not create or update any artifact. Do not send DMs. Do not write to Confluence or Jira. Do not create or update any Slack canvas.

KNOWN LIMITS OF THIS RUN (expected, not errors to fix):

    - Slack tools are named `mcp__Slack__*`. Only read channel, read thread, search channels and send message exist. There is no canvas-read tool and no message-search tool. Scan each monitored channel with the read-channel tool for the time window, and read threads where needed
    - No Confluence or Jira tools exist in unattended runs. Skip the Confluence scan. Do not treat this as a blocker.

Steps checklist:

1. [ ] Read config from `@monde-claude-setup/.config/monetization-summary/monde-claude-updates.yaml` and use it for step 2

2. [ ] Invoke the `monetization-summary:slack-report` skill from monde plugins for #monde-claude-updates channel and follow its SKILL.md and rules. do not try to read the config canvas.

3. [ ] Time window: the default 1-day window. On a Monday run, cover Saturday 00:00 through the run time as one section.

4. [ ] Scan Slack as the skill describes, within the tool limits above. Never read direct messages. If a channel fails to read, continue with the rest and name the failed channels at the end of the post.

5. [ ] Write the condensed Slack version. Describe what happened, attribute each item with the person's name, give numbers context, reference tickets by title, and include a Slack permalink for every item. Never fabricate content. Max 3-4 items per channel. Omit channels with no meaningful activity. If there was no activity at all in the window, post one short line saying so.

6. [ ] Post ONE message with the Slack send-message tool to channel ID C0BN96UFWDD, in the skill's message format, without any dashboard or artifact links. Leave out the Confluence section and end the message with this line: `Confluence was not scanned: the Atlassian tools are not available in scheduled runs yet.`

7. [ ] If no channel could be read at all, post nothing and report the failure.
