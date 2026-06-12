---
name: jarvis-builder
description: >
  Delegate a build task to the Jarvis builder daemon running on the VPS, over
  Tailscale, via its REST API. Use when you want a build to run remotely and
  detached on the VPS (registered project repos, branch + commit + push +
  GitHub Issue + optional CI-gated merge) instead of building locally — or to
  check the status of an in-flight or past VPS build. Kicks off builds, polls
  status, reads PR/CI state, lists registered projects. This is the REST-wrapper
  alternative being spike-tested against an MCP server (Jarvis v6 Phase 0).
---

# Jarvis Builder — REST delegation skill

This skill lets you (an AI agent on the Mac) hand a build task to the
**jarvis-builder daemon** on the VPS. The daemon runs the build to completion in
a sandboxed workspace and reports back. You poll for the result; you do not hold
a connection open.

This file is the **Phase 0 spike deliverable** for Jarvis v6. It is a genuine
best-effort wrapper — if it turns out the MCP SDK does this meaningfully better,
that is what the spike is for. If it doesn't, this file *is* the delegation story.

---

## When to use this — and when NOT to

**Use this skill when:**
- You want a build to run **detached on the VPS** — long builds, or work you
  want to walk away from. The daemon keeps going whether or not your session is alive.
- The task targets a **registered project repo** (the daemon branches, commits,
  pushes, opens a GitHub Issue, and optionally CI-gate-merges).
- You need to **check on a build** you or Jarvis kicked off — in-flight or done.

**Do NOT use this skill when:**
- The change is small and local — just build it yourself on the Mac. The VPS
  builder is for *delegation*, not a remote compiler.
- You want to register a new project, change project config, or merge a PR by
  hand on a whim. Project CRUD and `/merge` are admin-secret operations — the
  human (Bryan) or the Telegram bot owns those. Do not register repos.
- You'd be racing the Telegram bot. If Jarvis is already running this task from
  Telegram, don't kick a duplicate. Check `/build-status` or `/pr-status` first.
- The builder is busy. It runs **one build at a time** (HTTP 503 if busy). Back
  off and retry, don't hammer it.

**Telegram vs this skill:** Telegram is Bryan's interactive control surface
(`/status`, `/cancel`, conversational builds). This skill is for an *agent* to
delegate a discrete build. They hit the same daemon; don't do both for one task.

---

## Prerequisites (one-time setup)

1. **Tailscale.** The Mac must be on the same tailnet as the VPS. Verify:
   ```bash
   tailscale status | grep -i jarvis-builder
   ```
   You should see the builder host. If not, the daemon is unreachable from here —
   stop, this skill cannot work.

2. **Base URL.** The daemon listens on port `8765`. Over the tailnet it is
   reachable at `http://jarvis-builder:8765` (MagicDNS) — confirm the exact host
   name from `tailscale status` above; use the Tailscale IP if MagicDNS is off.

3. **Two secrets.** The daemon has a 3-mode auth model (see the table below).
   You need both secrets. Get their values from the VPS file
   `/var/lib/jarvis-builder/.env` (keys `BUILDER_SECRET` and `ADMIN_SECRET`), or
   from the orchestrator's Railway env (`VPS_BUILDER_SECRET` and
   `VPS_BUILDER_ADMIN_SECRET` — same values). Export them in your shell:
   ```bash
   export JARVIS_BUILDER_URL="http://jarvis-builder:8765"
   export JARVIS_BUILDER_SECRET="…"        # = daemon BUILDER_SECRET
   export JARVIS_BUILDER_ADMIN_SECRET="…"  # = daemon ADMIN_SECRET
   ```
   Never paste secret values into a chat, a commit, or this file.

4. **Sanity check** — `/health` needs no auth:
   ```bash
   curl -s "$JARVIS_BUILDER_URL/health" | python3 -m json.tool
   ```
   Expect: `{"status":"ok","version":"0.7.0","builds_in_flight":0,"busy":false,…}`.
   If this hangs or refuses the connection, the tailnet path is down — fix that
   before anything else.

---

## Auth model — THREE modes (this is the error-prone part, read carefully)

The daemon does NOT use one uniform auth scheme. Each endpoint group differs:

| Endpoint(s) | Auth | How |
|---|---|---|
| `POST /build` | `BUILDER_SECRET` | in the **JSON body** as `"secret"` |
| `GET /build-status/{id}` | `BUILDER_SECRET` | **`Authorization: Bearer <BUILDER_SECRET>`** header |
| `GET /projects`, `GET /projects/{name}`, `POST /projects`, `DELETE /projects/{name}` | `ADMIN_SECRET` | `Authorization: Bearer <ADMIN_SECRET>` header |
| `GET /pr-status/{name}/{pr}`, `POST /merge/{name}/{pr}` | `ADMIN_SECRET` | `Authorization: Bearer <ADMIN_SECRET>` header |
| `POST /sentinel/{name}`, `POST /sentinel/run-all` | `ADMIN_SECRET` | `Authorization: Bearer <ADMIN_SECRET>` header |
| `GET /health`, `GET /builds/{id}/log` | none | — |

**The trap:** `/build` puts the builder secret in the *body*, but
`/build-status` puts the *same* secret in a *Bearer header*. And `/pr-status`
uses the *admin* secret, not the builder secret. Get this wrong and you get a
401 that looks like a bad secret when it's actually the wrong secret in the
wrong place.

---

## Python helper (copy-paste-complete)

Drop this at the top of any script that talks to the builder. It encodes the
3-mode auth so you don't have to think about it per-call.

```python
import os, time, httpx

BASE  = os.environ["JARVIS_BUILDER_URL"]
BSEC  = os.environ["JARVIS_BUILDER_SECRET"]        # builder secret
ASEC  = os.environ["JARVIS_BUILDER_ADMIN_SECRET"]  # admin secret

# short timeouts — the tailnet proxy can be flaky; fail fast, don't hang
_T = httpx.Timeout(10.0, read=15.0)

def _builder_hdr(): return {"Authorization": f"Bearer {BSEC}"}
def _admin_hdr():   return {"Authorization": f"Bearer {ASEC}"}

def health() -> dict:
    return httpx.get(f"{BASE}/health", timeout=_T).raise_for_status().json()

def list_projects() -> list[dict]:
    r = httpx.get(f"{BASE}/projects", headers=_admin_hdr(), timeout=_T)
    r.raise_for_status()
    return r.json()["projects"]

def start_build(task: str, *, project: str | None = None,
                branch_name: str | None = None, skills: list[str] | None = None) -> dict:
    body = {"task": task, "secret": BSEC}
    if project:     body["project"] = project
    if branch_name: body["branch_name"] = branch_name
    if skills:      body["skills"] = skills
    r = httpx.post(f"{BASE}/build", json=body, timeout=_T)
    r.raise_for_status()
    return r.json()  # {"build_id": ..., "status": "running", "log_url": ...}

def build_status(build_id: str) -> dict:
    r = httpx.get(f"{BASE}/build-status/{build_id}", headers=_builder_hdr(), timeout=_T)
    r.raise_for_status()
    return r.json()

def pr_status(project: str, pr_number: int) -> dict:
    r = httpx.get(f"{BASE}/pr-status/{project}/{pr_number}", headers=_admin_hdr(), timeout=_T)
    r.raise_for_status()
    return r.json()

def poll_until_done(build_id: str, *, every_s: int = 15, ceiling_s: int = 660) -> dict:
    """Block until the build is terminal. ceiling_s > the daemon's 540s build cap."""
    waited = 0
    while waited < ceiling_s:
        st = build_status(build_id)
        if st.get("status") in ("success", "failed", "timeout"):
            return st
        time.sleep(every_s)
        waited += every_s
    raise TimeoutError(f"build {build_id} still running after {ceiling_s}s")
```

---

## Endpoint reference

### `GET /health` — no auth
Liveness + capacity check. Always call this first if anything seems off.
```bash
curl -s "$JARVIS_BUILDER_URL/health"
```
```json
{"status":"ok","version":"0.7.0","builds_in_flight":0,"builds_completed":12,
 "registered_projects":1,"busy":false}
```
`busy: true` ⇒ a build is in flight; a new `POST /build` will 503.

### `GET /projects` — Bearer ADMIN_SECRET
List registered project repos you can target with a build.
```bash
curl -s "$JARVIS_BUILDER_URL/projects" -H "Authorization: Bearer $JARVIS_BUILDER_ADMIN_SECRET"
```
```json
{"projects":[{"name":"flowagentos","git_url":"…","default_branch":"main",
  "github_owner":"bryan-flowhighlevel","github_repo":"flowhighlevel",
  "requires_ci_green":false,"sentinel_enabled":true, … }]}
```

### `POST /build` — `secret` in the JSON body
Kick off a build. Returns immediately with a `build_id`; the build runs detached.
```python
start_build("add a /healthz route that returns 200 OK", project="flowagentos")
```
```bash
curl -s -X POST "$JARVIS_BUILDER_URL/build" -H "Content-Type: application/json" \
  -d "{\"task\":\"add a /healthz route\",\"secret\":\"$JARVIS_BUILDER_SECRET\",\"project\":\"flowagentos\"}"
```
Request fields: `task` (required, 1–8000 chars), `secret` (required), `project`
(optional — omit for a throwaway tempdir build), `branch_name` (optional),
`skills` (optional list, ≤10). Response:
```json
{"build_id":"20260514-120355-a1b2c3d4","status":"running",
 "log_url":"http://jarvis-builder:8765/builds/20260514-120355-a1b2c3d4/log"}
```
**One build at a time.** If a build is already running you get `503` — back off.

### `GET /build-status/{build_id}` — Bearer BUILDER_SECRET
Poll target. Minimal `{build_id, status}` while running; the full payload once terminal.
```bash
curl -s "$JARVIS_BUILDER_URL/build-status/20260514-120355-a1b2c3d4" \
  -H "Authorization: Bearer $JARVIS_BUILDER_SECRET"
```
While running: `{"build_id":"…","status":"running"}`. Terminal:
```json
{"build_id":"…","status":"success","message":"Added /healthz route, tests pass.",
 "preview_url":null,"duration_s":142.3,"cost_usd":0.0834,"num_turns":12,
 "log_url":"…","project":"flowagentos","branch_name":"jarvis/abc123",
 "commit_sha":"…","issue_url":"https://github.com/…/issues/47","pr_url":null,
 "merged":true,"ci_required":false,"ci_outcome":null,"via":"ff-merge"}
```
`status` is `running` | `success` | `failed` | `timeout`. `404` ⇒ unknown build_id.

### `GET /builds/{build_id}/log` — no auth
Raw `stream-json` agent log for a build. For debugging a failed build.
```bash
curl -s "$JARVIS_BUILDER_URL/builds/20260514-120355-a1b2c3d4/log"
```

### `GET /pr-status/{project}/{pr_number}` — Bearer ADMIN_SECRET
One-shot PR + aggregated CI snapshot.
```bash
curl -s "$JARVIS_BUILDER_URL/pr-status/flowagentos/123" \
  -H "Authorization: Bearer $JARVIS_BUILDER_ADMIN_SECRET"
```
```json
{"name":"flowagentos","pr_number":123,"merged":false,"state":"open",
 "ci":"pending","head_sha":"…","pr_url":"https://github.com/…/pull/123"}
```
`ci` is `green` | `failed` | `pending` | `none`.

### Endpoints you should NOT call from this skill
- `POST /projects`, `DELETE /projects/{name}` — registering/removing repos is the
  human's job. Don't.
- `POST /merge/{project}/{pr}` — merging is the human's / Telegram bot's call.
- `POST /sentinel/*` — health-check runs are scheduled; don't trigger them ad hoc.
`GET /projects/{name}` (single project) is fine to read if you need its config.

---

## Worked walkthrough — delegate one build, end to end

```python
# 0. Is the builder up and free?
h = health()
assert h["status"] == "ok", h
if h["busy"]:
    print("builder is busy with another build — back off and retry later")
    raise SystemExit

# 1. What can I target?
projects = list_projects()
print("registered projects:", [p["name"] for p in projects])
# -> ['flowagentos']

# 2. Kick off the build (detached — returns immediately)
kick = start_build(
    "add a CONTRIBUTING.md with a Local Setup section",
    project="flowagentos",
)
build_id = kick["build_id"]
print("build started:", build_id, "— log:", kick["log_url"])

# 3. Poll until terminal (the daemon caps builds at 540s)
result = poll_until_done(build_id)
print("build", result["status"], "in", result["duration_s"], "s —", result["message"])

# 4. If it opened a PR, check CI
if result.get("pr_url"):
    pr_num = int(result["pr_url"].rstrip("/").split("/")[-1])
    pr = pr_status("flowagentos", pr_num)
    print(f"PR #{pr_num}: state={pr['state']} ci={pr['ci']} merged={pr['merged']}")
    # Do NOT call /merge — report the PR back to the human and let them decide.
```

That is the whole delegation loop: `health` → `list_projects` → `start_build` →
`poll_until_done` → `pr_status`. Report the result back; don't merge.

---

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `httpx.ConnectError` / connection refused / hang | Tailnet path down, or wrong host/port | `tailscale status` — is the builder listed? Is the Mac connected? Re-check `JARVIS_BUILDER_URL`. |
| `401` on `POST /build` | `secret` missing/wrong in the **body** | The builder secret goes in the JSON body as `"secret"`, not a header. |
| `401` on `GET /build-status` | Used admin secret, or no header | `/build-status` uses **`Bearer <BUILDER_SECRET>`** — the builder secret, in a header. |
| `401` on `/projects` or `/pr-status` | Used builder secret | These use **`Bearer <ADMIN_SECRET>`** — the *admin* secret. |
| `503` on `POST /build` | A build is already running (one at a time) | Wait and retry; check `/health` `busy` first. Don't hammer it. |
| `404` on `POST /build` | `project` name not registered | `list_projects()` for valid names. Don't register one yourself. |
| `404` on `GET /build-status` | Unknown `build_id` | Typo, or the daemon restarted and lost it (in-memory registry — a known v6 fix). |
| `502` on `/pr-status` or `/merge` | GitHub API error upstream | Transient; retry. If it persists, the daemon's `GITHUB_TOKEN` may be bad. |
| Build `status: "timeout"` | Build exceeded the daemon's 540s cap | The task was too big for one build. Split it, or run it interactively. |

---

## Notes for the spike (Jarvis v6 Phase 0)

If you are evaluating this skill against the MCP-server alternative, the
decision criteria are in the v6 plan
(`~/.gstack/projects/bryan-flowhighlevel-jarvis-orchestrator/main-jarvis-v6-plan-20260514.md`,
Phase 0.3). Note for the comparison: setup friction (the 3-mode auth above),
whether the request shapes drifted from the daemon during real use, the quality
of failure diagnostics, and whether not having tool-schema discovery cost time.
