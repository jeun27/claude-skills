---
name: find-bloated-files
description: Use when I want to know what to clean next; trigger on 'what's bloated', 'what should I clean next', 'find dead code', 'what are the monster files', or when I want a short ranked list of the worst files worth carving — not the whole repo.
---

# find-bloated-files

**Automation:** ON-DEMAND

Big tangled files are where bugs hide and where a future hire gives up. This skill finds the worst offenders — the "monsters" — and hands Bryan a short ranked shortlist of what's worth carving next, with a plain why and a rough effort/risk note. It's a triage list, not a full repo audit. The output feeds straight into `carve-this-file`.

## What you produce

A ranked shortlist (top 5-7, not the whole repo):

```
BLOATED FILES — worst first

1. <path>  (<line count> lines)
   Why it's a monster: <plain reason — too long, doing too many jobs, etc.>
   Touches: registration | lead-flow | hierarchy | infra | internal
   Effort: small | medium | big    Risk: low | medium | high
   Carve idea: <one-line on how it'd split, or "look closer first">

2. <path>  (<line count> lines)
   ...

Dead code spotted (separate from size):
- <file/function nothing references> — confirm, then nightly-sweep or carve can remove it

Start here: <#1 pick> — <one sentence why this one first>
```

## How to do it

1. **Find the big files.** List files by line count (e.g. `wc -l` across source files, ignoring `node_modules`, build output, lock files, generated code). Bryan's own rule of thumb: 200-400 lines is normal, 800 is the ceiling. Anything well over 800 is a candidate.
2. **Size isn't the only signal — tangle is.** A 900-line file doing one clear thing is less urgent than a 500-line file doing five jobs. Skim each candidate: count the distinct responsibilities. More jobs = more monster.
3. **Rank by pain, not just length.** Weight files that touch the north stars (registration, lead flow, hierarchy) or money/comms infra higher — bugs there cost the most. A giant internal-only helper can wait.
4. **Estimate effort and risk honestly.** Effort = how big the split is. Risk = how likely carving it breaks something (high if it's core lead-flow or registration logic, low if it's an isolated util).
5. **Flag dead code separately.** Files or functions nothing references are a different fix (deletion, not splitting). Note them, but tell Bryan to confirm with a repo-wide search before anything is removed.
6. **Pick one starting point.** End with the single best next carve and why — usually the highest pain-to-effort file, not just the longest.

## Examples

**Example — the shortlist**

```
BLOATED FILES — worst first

1. src/lead-flow/intake.ts  (1,240 lines)
   Why it's a monster: handles webhook parsing, validation, round-robin, AND logging in one file.
   Touches: lead-flow
   Effort: big   Risk: medium
   Carve idea: split into intake/parse, intake/validate, intake/assign.

2. src/registration/signup.ts  (910 lines)
   Why it's a monster: the whole signup flow plus Stripe calls in one place.
   Touches: registration + money infra
   Effort: medium   Risk: medium
   Carve idea: pull the Stripe calls into their own module.

3. src/hierarchy/tree.ts  (840 lines)
   Why it's a monster: tree-building and the display formatting are mashed together.
   Touches: hierarchy
   Effort: medium   Risk: low
   Carve idea: separate data (tree) from presentation (format).

Dead code spotted:
- src/legacy/oldDialer.ts — nothing imports it. Confirm, then remove.

Start here: #3 hierarchy/tree.ts — medium size, low risk, clean split. Good warm-up before touching the lead-flow monster.
```

## Don'ts

- Don't dump the whole repo. A short ranked list Bryan will act on beats a giant table he won't.
- Don't recommend deleting "dead" code without a confirm step — note it, flag the search, let `carve-this-file` or the nightly sweep verify and remove.
- Don't rank by line count alone. A tangled 500-liner can be worse than a tidy 900-liner.
- Don't start carving here. This skill picks the target; `carve-this-file` does the work.
