---
name: verify-nlg-data
description: Use when I need to confirm an agent's National Life Group (NLG) carrier data is accurate, or to clean stale junk out of what the system holds; trigger on 'check NLG data for X', 'are this agent's NLG stats right', 'verify NLG numbers', 'why does NLG show different than our app', or before sending any agent or meeting numbers that come from NLG.
---

# verify-nlg-data

**Automation:** ON-DEMAND

NLG is the carrier, and their data drives real money math — commissions, production, who's actually selling. The SFTP feed and what an agent sees in the NLG portal can drift, and stale records (old policies, 10-year-dead accounts, duplicates) make the system lie. Before any of this data leaves the building, confirm it matches reality. The goal: a short diff Bryan can trust and act on, plus an exact list of what to strip.

## What you produce

```
NLG CHECK: <agent name / NPN> — pulled <date>

Source of truth: NLG portal (what the agent sees)
Compared against: NLG SFTP CLI feed (what our system ingests)

Matches:     <count> records line up clean
Mismatches:  <count> — listed below
Stale/junk:  <count> flagged to strip

MISMATCHES
- <field/record>: portal says X, feed says Y → likely cause + which to trust

STRIP THESE (stale/junk)
- <record id / policy>: <why — dead 10yr-old, duplicate, inactive>

Bottom line: <one plain sentence — is this agent's NLG data safe to use yes/no>
Next move: <fix the feed / re-pull / safe to send>
```

## How to do it

1. Pull the agent's records from the NLG SFTP CLI. Confirm the exact command and the column names in the CLI/repo before trusting any field — don't guess what a column means, money rides on it.
2. Get the same agent's view from the NLG carrier portal. The portal is the carrier's own word, so treat it as the source of truth when the two disagree.
3. Line them up record by record. Flag three buckets: clean matches, real mismatches (same record, different numbers), and stale junk (policies a decade dead, duplicates, accounts long inactive).
4. For each mismatch, give the most likely cause in plain words — feed lag, a record the portal dropped, a duplicate inflating a count — and say which side to trust.
5. List exactly what to strip so the system reflects reality. Don't delete anything yourself; hand Bryan the list and let him pull the trigger, because carrier data is unforgiving.

## Examples

**Example — production count looks too high**

Input: "check NLG data for Marcus, his dashboard says 14 policies but that feels high"

```
NLG CHECK: Marcus R. (NPN ...) — pulled 2026-06-05

Matches:     11 records line up clean
Mismatches:  0
Stale/junk:  3 flagged to strip

STRIP THESE (stale/junk)
- Policy ...A: lapsed 2019, still counting in the feed
- Policy ...B: duplicate of ...A from a re-import
- Policy ...C: inactive shell, no premium ever

Bottom line: His real number is 11, not 14 — three dead/dupe records inflated it.
Next move: Strip the 3, re-pull, then the dashboard will match the portal.
```

**Example — feed and portal disagree on a live number**

Input: "are Tina's NLG stats right? she says her commission number is off"

```
NLG CHECK: Tina M. — pulled 2026-06-05

Matches:     8 clean
Mismatches:  1
Stale/junk:  0

MISMATCHES
- Commission YTD: portal says $4,210, feed says $3,980 → feed is one cycle behind;
  trust the portal.

Bottom line: Data's basically right, the feed is just lagging one pay cycle.
Next move: Re-pull after the next feed drop; tell Tina the portal number is correct.
```

## Don'ts

- Don't trust the SFTP feed over the portal. The carrier's portal wins; the feed is a copy that can drift.
- Don't delete carrier records yourself — produce the strip list and let Bryan act.
- Don't invent column meanings or commands. If you're unsure what a field is, say "confirm in the CLI" rather than guess on money data.
- Don't ship a number Bryan asked about until the bottom line says it's safe.
