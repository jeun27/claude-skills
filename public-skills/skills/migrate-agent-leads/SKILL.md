---
name: migrate-agent-leads
description: Use when onboarding an agent who is bringing leads from an old CRM; trigger on 'migrate this agent's leads', 'import leads for X', 'help me bring over their book', 'this agent has a lead export', or whenever a new agent hands over a contacts/leads file to load into AgentOS.
---

# migrate-agent-leads

**Automation:** ON-DEMAND

A new agent's leads are their livelihood. Drop one, double one, or import them to the wrong owner and you've burned trust on day one — the opposite of what onboarding (north star 1) is for. This is a one-agent-at-a-time runbook: prep the file, validate it, import, then confirm the agent actually sees their leads before you call it done. Slow and exact beats fast and lossy.

## What you produce

```
LEAD MIGRATION — <agent name> — <date>

Source file:     <filename> — <row count> rows
Owner in system: <agent's account / id — confirmed real & paying>

[ ] Prep:     headers mapped, junk rows removed → <clean count> rows
[ ] Validate: dupes/blanks/bad phones flagged → <issues found>
[ ] Import:   ran <importer> → system reports <imported count>
[ ] Verify:   agent's account shows <count> leads, assigned to them
[ ] Confirm:  agent told "start dialing"

Counts:  file <N> → clean <N> → imported <N> → visible to agent <N>
Bottom line: <one plain sentence — clean migration yes/no, any leads dropped>
```

## How to do it

1. **Prep.** Open the agent's export. Map their columns to the system's lead fields — confirm the exact importer and the required fields in the repo before mapping, don't assume field names. Strip obvious junk (empty rows, headers-as-data, test contacts).
2. **Validate before importing.** Count rows. Flag duplicates, blank names, and bad/missing phone numbers — a lead with no phone can't be dialed, so it's dead weight. Get the clean count and write down what you dropped and why.
3. **Confirm the owner.** Make sure the agent's account is real and paying (Stripe truth) and that the import will assign these leads to *them*, not the general pool or round-robin. Wrong owner = leads vanish into someone else's queue.
4. **Import.** Run the existing CRM-transition importer for this one agent. Capture the count the system says it imported.
5. **Verify in the agent's view.** Log into (or query) the agent's account and confirm they actually see the leads, count matches, assigned to them. This step is the whole point — "imported" is not "visible."
6. **Confirm.** Reconcile the count chain: file → clean → imported → visible. If those don't line up, find the gap before telling the agent anything. When they match, send the agent a plain "your leads are in, start dialing" message in Bryan's voice.

## Examples

**Example — clean run**

Input: "migrate this agent's leads, Carla sent her export, 312 rows"

```
LEAD MIGRATION — Carla D. — 2026-06-05

Source file: carla_export.csv — 312 rows
Owner in system: Carla D. (paying, confirmed)

[x] Prep:     mapped 9 columns, dropped 4 header/test rows → 308
[x] Validate: 6 dupes, 2 no-phone removed → 300 dialable
[x] Import:   ran importer → system reports 300
[x] Verify:   Carla's account shows 300 leads, all assigned to her
[x] Confirm:  sent "your leads are in, start dialing"

Counts: file 312 → clean 300 → imported 300 → visible 300
Bottom line: Clean migration, 12 junk/dupe/no-phone rows dropped (logged), zero real leads lost.
```

**Example — count gap caught before telling the agent**

Input: "import leads for Reggie"

```
LEAD MIGRATION — Reggie T. — 2026-06-05

Counts: file 540 → clean 528 → imported 528 → visible 0  ← STOP

Bottom line: NOT done. Import succeeded but Reggie sees 0 — leads likely landed in the
general pool, not his account. Do not tell him to dial yet.
Next move: Check the owner-assignment field on the importer, re-run scoped to Reggie's id.
```

## Don'ts

- Don't import before validating. Bad phones and dupes pollute the agent's queue and waste dials.
- Don't skip the verify-in-agent-view step. "The importer said 528" is not proof the agent can see them.
- Don't tell the agent to start dialing until the count chain lines up end to end.
- Don't batch multiple agents in one run. One agent at a time keeps ownership clean and mistakes contained.
- Don't guess importer field names — confirm them in the repo, since misassigned leads are nearly invisible to find later.
