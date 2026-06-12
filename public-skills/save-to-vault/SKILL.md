---
name: save-to-vault
description: Bank a lesson, decision, or gotcha into Bryan's second brain so it's never re-solved. Two modes — (1) save one thing on demand, (2) distill whole sessions into notes. Use whenever Bryan says 'save this to the vault', 'remember this', 'remember how this works', 'log this decision', "don't let me forget this", 'add this to my brain', or right after something is figured out the hard way. ALSO use for 'distill my sessions', 'process my recent sessions', 'update my brain', 'catch up the vault', or to turn archived session transcripts into notes. Be picky — only what was expensive to learn or costly to forget.
---

# save-to-vault

**Automation:** LOCAL ROUTINE (and on-demand)

Something just got figured out — a lesson, a decision, a gotcha that cost real time. If it lives only in a chat, it's gone the moment the session ends and Bryan pays for it again next month. This skill turns those moments into clean, linked notes in the vault so the second brain actually compounds. The bar: a future Bryan (or a future Claude) should read the note cold and not redo the work.

**Be picky.** A vault full of junk is as useless as an empty one. Save what was expensive to learn or will be costly to forget. Skip the obvious, the one-off, and the trivia. One sharp note beats five forgettable ones. If nothing in a session clears the bar, save nothing and say so — that's a valid, good outcome.

## Where everything lives (use absolute paths — this skill runs from any folder)

The vault is at `/Users/jeun/Desktop/agentic-os`. Always write with the full path; `~` will not expand in file tools.

- Notes → `/Users/jeun/Desktop/agentic-os/wiki/<kebab-topic>.md`
- Hub note (everything connects back here) → `/Users/jeun/Desktop/agentic-os/wiki/agentos-map.md`
- Decision log → `/Users/jeun/Desktop/agentic-os/decisions/decision-log.md`
- Daily log → `/Users/jeun/Desktop/agentic-os/logs/<YYYY-MM-DD>.md`
- Archived session transcripts (for distill mode) → `/Users/jeun/Desktop/agentic-os/raw/sessions/`

## Two modes

**Mode A — Save one thing (on demand).** Bryan points at a specific lesson/decision/gotcha ("save this…"). Write one note. Fast.

**Mode B — Distill sessions (the routine).** Bryan says "distill my sessions" / "update my brain", or this runs as a catch-up. Read the unprocessed transcripts in `raw/sessions/`, mine each for what clears the bar, write notes, then mark the transcripts processed so they're never mined twice. See "Distill mode" below.

## What you produce

A markdown note named for its *topic*, not its date — `telnyx-balance-never-zero.md`, never `note-2026-06-05.md`. Search-first naming is what makes the vault usable later.

**Match the naming style already in the vault.** How-things-work notes are `how-<thing>-works.md` (e.g. `how-lead-flow-works`). Read the `wiki/` directory first and follow the patterns you see.

Note shape:

```markdown
---
type: lesson | decision | gotcha
created: <YYYY-MM-DD>
tags: [lead-flow, railway]
---

# <Plain-language title — what this note is>

## The short version
<1–3 sentences. The thing to remember. Readable in 5 seconds.>

## What happened
<The story in plain words — what we hit, why it mattered.>

## What to do (or what we decided)
<The reusable move, or the decision + the why behind it. The why is the expensive part.>

## Why it matters
<The cost of forgetting this — money, downtime, a drained afternoon.>

## Related
[[agentos-map]] [[other-note]]
```

Tags name the north star or system touched: `lead-flow`, `registration`, `hierarchy`, `dialer`, `stripe`, `telnyx`, `railway`.

## The picky test — is it worth a note?

Save it if **any** of these is true:
- It cost real time or money to learn (a gotcha that already bit).
- It's a decision where the *reasoning* is the valuable, forgettable part.
- It's how a load-bearing part of the system actually works (and isn't obvious from the code).
- Future-Bryan would waste an afternoon rediscovering it.

Skip it if:
- It's obvious, generic, or googleable in 10 seconds.
- It's a one-off with no reuse.
- It's already captured — in which case **update the existing note**, don't make a second one (see below).

## Don't duplicate — update instead

Before writing, check `wiki/` for an existing note on the topic (scan filenames and grep a keyword). If one exists, **open it and sharpen it** — tighten the short version, add the new wrinkle, update the date. A second near-duplicate note splits the knowledge and rots the graph. Updating is usually the right move for an established topic.

## Always link — no orphans

A note with no links is invisible in the graph and easy to lose. Every note links to **at least** `[[agentos-map]]` (the hub) plus any specific related notes. When it's cheap, add a link *back* from the related note too, so the connection runs both ways. If you genuinely can't find one thing to link, that's a strong sign the content belongs *inside* an existing note, not in a new one.

## Step-by-step (Mode A — save one thing)

1. **Apply the picky test.** If it doesn't clear the bar, say so plainly and stop. Don't pad the vault.
2. **Check for an existing note** on the topic. If found, update it instead of creating a new one.
3. **Pick the type** — `lesson` (now we know), `decision` (a path chosen, with a why), `gotcha` (a trap that'll bite again).
4. **Name the file** for the topic, matching vault conventions.
5. **Write the short version first** — the 5-second takeaway. Everything else supports it.
6. **Link it** to `[[agentos-map]]` and any related notes (both ways when easy).
7. **Log it** (always) and **file the decision** (only if it's a decision) — see Logging below.
8. **Confirm in one line** what you saved and where, e.g. `Saved [[telnyx-balance-never-zero]] (gotcha) + logged.`

## Distill mode (Mode B — turn sessions into notes)

This is the routine that runs the second brain on autopilot. The SessionEnd hook drops raw transcripts into `raw/sessions/`. This mode mines them.

1. **List unprocessed transcripts:** the `.jsonl` files directly in `/Users/jeun/Desktop/agentic-os/raw/sessions/` (ignore anything already in `raw/sessions/processed/`).
2. **For each transcript**, read it and scan for moments that clear the picky test — decisions made, gotchas hit, "oh THAT's why" realizations, how-something-works that got pinned down. Transcripts can be long; skim for the turning points, not every message. Most sessions yield **zero or one** note worth keeping — that's expected and good.
3. **Write notes** following Mode A (including dedup and linking). Batch related findings into one strong note rather than several thin ones.
4. **Mark each transcript processed** so it's never mined again:
   `mkdir -p /Users/jeun/Desktop/agentic-os/raw/sessions/processed && mv "<transcript>" /Users/jeun/Desktop/agentic-os/raw/sessions/processed/`
5. **Report a one-line summary:** how many sessions scanned, how many notes written/updated, how many sessions had nothing worth saving. Honesty about "5 scanned, 1 note, 4 had nothing" is the point — it proves the pickiness is working.

## Logging

**Always** append to today's daily log at `/Users/jeun/Desktop/agentic-os/logs/<YYYY-MM-DD>.md` (create it if missing):

```
- Saved to vault: [[kebab-topic]] (lesson|decision|gotcha)
```

**Only for decisions**, also append one line to `/Users/jeun/Desktop/agentic-os/decisions/decision-log.md`:

```
<YYYY-MM-DD> — Chose X over Y because Z. Full note: [[kebab-topic]]
```

The daily log is how Bryan sees, at a glance, what his brain learned each day. Never skip it.

## Example — a gotcha that already cost an hour

Bryan: "save this — the Railway Postgres env vars lie, you have to use the flowhighlevel service DATABASE_URL."

File `/Users/jeun/Desktop/agentic-os/wiki/railway-postgres-real-password.md`:

```markdown
---
type: gotcha
created: 2026-06-05
tags: [railway, database]
---

# Railway Postgres env vars lie — use the flowhighlevel DATABASE_URL

## The short version
The Postgres service's own env vars show a wrong/stale password. Get the real
DATABASE_URL from the flowhighlevel service, and swap the host for the public proxy.

## What happened
Connecting with the Postgres service vars failed. Burned time before realizing the
truth lives on the app service, not the database service.

## What to do
Pull DATABASE_URL off the flowhighlevel service. For outside-Railway connections,
swap the internal host for the public proxy host.

## Why it matters
Every minute the DB is unreachable, I can't verify lead flow or real user counts.

## Related
[[agentos-map]] [[how-lead-flow-works]]
```

Then today's log gets `- Saved to vault: [[railway-postgres-real-password]] (gotcha)`. The decision log stays untouched (a gotcha isn't a decision).

## Example — a decision

Bryan: "log this — we're treating Stripe as the only real user count, not the app's 492."

This is a decision: write the note in `wiki/` (its "Why it matters" spells out that the 492 are fake shell accounts, so trusting them means planning around phantom revenue), add a line to `decisions/decision-log.md`, and add a line to today's log.

## Evidence gate — prove it before you confirm

Before the one-line confirmation, the proof must be real, not assumed (see
[[evidence-gate]]):
- The note file actually exists at the path you name (you just wrote it).
- The daily-log line was actually appended (and the decision-log line, if a decision).
- If you say you checked for an existing note to update, you actually grepped `wiki/`.

If any of those didn't happen, don't claim it did — say what you skipped. A false
"Saved + logged" means Bryan thinks the brain learned something it didn't.

## Don'ts

- Don't save the obvious or the one-off. A bloated vault hides the gold.
- Don't name files by date — name them by topic so search finds them later.
- Don't create a duplicate — update the existing note on a topic.
- Don't leave orphans — every note links to `[[agentos-map]]` at minimum.
- Don't bury the takeaway — the short version goes first, in plain words.
- Don't skip the daily log line — it's Bryan's window into what the brain learned.
- In distill mode, don't re-mine processed transcripts, and don't force a note out of a session that had nothing worth keeping.
