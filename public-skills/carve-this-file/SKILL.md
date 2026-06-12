---
name: carve-this-file
description: Use when one file is too big and should be split; trigger on 'carve this', 'split this file', "this file's too big", 'break this up', or when find-bloated-files hands me a target to split.
---

# carve-this-file

**Automation:** ON-DEMAND

Take one monster file and split it into smaller, cohesive pieces — without changing what the app does. This is surgery, not a rewrite: the behavior must come out identical, just organized into files a human can actually read. It pairs with `find-bloated-files`, which picks the target. The non-negotiable: build + lint stay green, or the split gets reverted.

## What you produce

The actual split (new files + updated imports), plus a plain-English summary:

```
CARVED: <path> (<old line count> lines) -> <N> files

New shape:
- <new file>  — <what job it now owns>
- <new file>  — <what job it now owns>
- <original file>  — <what's left / now just wires the pieces together>

Behavior changed? NO — same inputs, same outputs, nothing renamed for callers.
Build + lint: GREEN (ran <repo's build + lint command>)

Spot-check in prod:
- <exact thing to click/look at to confirm the feature still works>
```

## How to do it

1. **Split by job, not by line count.** Group code that shares one responsibility into one new file. The goal is each file does one clear thing. Don't just cut the file in half at line 400.
2. **Preserve behavior — extract, don't rewrite.** Move code as-is. Keep the same function signatures, same exports, same names callers use. If you find yourself "improving" logic mid-carve, stop — that's a separate change.
3. **Stay immutable-safe.** Don't introduce shared mutable state between the new files. If a value was passed in before, keep passing it in; don't reach for a new global. Extracting should not change who owns what data.
4. **Update every import.** Find all references to what you moved (repo-wide search) and repoint them. A carve that leaves a dangling import isn't done.
5. **Verify green — this is the gate.** Confirm the real build + lint commands from `package.json` / CI (don't guess them), then run them. If red, revert the whole carve and report what blocked it. Done = identical behavior + green build + lint.
6. **Keep each new file sane.** Aim for Bryan's 200-400 line norm, 800 ceiling. If a piece is still huge after splitting, say so and suggest a follow-up carve rather than forcing it.

## Examples

**Example — clean split of a hierarchy file**

```
CARVED: src/hierarchy/tree.ts (840 lines) -> 3 files

New shape:
- src/hierarchy/buildTree.ts  — builds the downline tree from agent data
- src/hierarchy/formatTree.ts — formats the tree for display
- src/hierarchy/tree.ts       — now just imports both and exposes the same exports as before

Behavior changed? NO — same exports, callers didn't change.
Build + lint: GREEN (ran npm run build && npm run lint)

Spot-check in prod:
- Open the downline view and confirm the tree shows the same agents in the same order.
```

**Example — carve hit a snag, reverted**

```
CARVED: nothing — reverted

Tried splitting src/lead-flow/intake.ts. Pulling out the round-robin piece turned the build red because it shared a counter with the parser through a module-level variable. Splitting it cleanly means untangling that shared state first, which changes behavior.

Behavior changed? NO — reverted to original.
Build + lint: GREEN (back on the original file)

Next step: this one needs the shared counter refactored first. Want me to plan that as its own small change before we carve?
```

## Don'ts

- Don't rewrite or "improve" logic while carving. Move it as-is; behavior must be identical. Improvements are a separate, deliberate change.
- Don't introduce shared mutable state to make the split easier — that's a hidden behavior change.
- Don't leave dangling imports. Repoint every reference, repo-wide.
- Don't claim done without a green build + lint run. Red means revert the whole carve and report, never ship a half-split file.
