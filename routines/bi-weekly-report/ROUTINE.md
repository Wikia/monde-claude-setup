---
schedule:  # At Fridays, each two weeks, at 10 AM. Starting from
cet_tz: true
enabled: true
connectors: [Slack, Atlassian]
owner: wbombola@fandom.com
---

## Bi-weekly gate (check first)
This task fires every Monday but must run only every 2 weeks. Compute today's ISO week number (e.g. `date +%V`). If the ISO week number is ODD, stop immediately and do nothing (no Slack post). Continue only if it is EVEN.
Also skip if today is 2026-10-26 (that report was run manually). The first scheduled run is 2026-11-09.

## Task
Run the /bi-weekly-report plugin/skill to generate the bi-weekly report for the MONDE team (Jira project key: MONDE, Atlassian site: fandom.atlassian.net, cloudId 7440e9e8-427f-4f8b-a5be-4fe1b6af19da).

## Sprint Goals: add the next sprint's main tickets
Before finalizing, update the "Sprint Goals" section so it includes the main tickets planned for the NEXT sprint:
1. Query Jira with JQL: `project = MONDE AND sprint in futureSprints() ORDER BY priority DESC, rank ASC`
2. Pick the main tickets: epics, stories and High/Highest priority items. Leave out subtasks and minor bugs. Keep it to about 5–8 tickets.
3. List each as: <TICKET-KEY> – <summary> (<assignee>, <status>), linked to https://fandom.atlassian.net/browse/<TICKET-KEY>.
4. If no future sprint exists yet, say so in Sprint Goals and list the top-ranked open MONDE backlog items instead (`project = MONDE AND sprint is EMPTY AND statusCategory != Done ORDER BY rank ASC`).

## Delivery
Post the finished report to the Slack channel #monde-claude-updates (channel ID: C0BN96UFWDD) as one message. Use Slack formatting with clear section headers, and put long detail in a thread reply under that message.

## Failure handling
If the plugin or any connector (Jira, Slack, Confluence) fails, still post what you could generate, and add a short note saying which section is incomplete and why. If the /bi-weekly-report plugin is not available at all, do not post. Report the error in the session instead.