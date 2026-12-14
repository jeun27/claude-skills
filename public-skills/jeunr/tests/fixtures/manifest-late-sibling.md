# jeunr — widget-sync
## Intentional second pass
Boundary status: NOT_READY
Capture status: NOT_CAPTURED
Preparation id: cc44dd55ee66
Reason not ready: required check missing or never ran
### Revisions (one row per participating repository)
| Repository | Feature base SHA | Final merged SHA | Expected PRs | All PRs in history? | Required CI | Local verification | Unknown/unresolved |
|---|---|---|---|---|---|---|---|
| demo (primary) | aaa1111 | ccc3333 | #11,#12 | yes | passed | npm test PASS | none |
| demo-sdk (sibling, joined at Run 2, SHA recorded before any work) | bbb2222 | ddd4444 | #7 | yes | passed | none | none |
| demo-infra (sibling, joined at Run 3, work already landed before recording) | unknown | eee5555 | #4 | yes | NOT RUN | none | base unrecoverable; required CI never ran |
