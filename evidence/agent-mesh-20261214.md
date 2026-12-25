# Evidence — agent mesh baseline, 2026-12-14

All commands were read-only unless a line says otherwise. Times are UTC unless
the command output shows otherwise.

## Toolchain

| Item | Value |
|---|---|
| `t27c` | `0.5.2`, build 7553, commit `f71c9a9e294559f3cc32d5d42feba07840354598` |
| `t27-ecsm-core` | `main` at `3bfdbf95810b3ecd33e057317b366bdbbd21a04b` |
| `t27-agents-harness` base | `a11568f` (before this change) |

## t27c reports

- `mesh/tasks/_template.t27` — 1 test, 1 pass, 0 FAIL; **VACUOUS** (0 runtime
  asserts executed; the repo's own tests have the same t27c 0.5.2 behaviour).
- `specs/mesh/presence.ecsm.t27` — **BLOCKED**: parse error at module level near
  line 16, `unexpected token after expression statement: Ident`.
- `specs/mesh/task_lifecycle.ecsm.t27` — **BLOCKED**: same class of error near
  line 15.
- The `machine` keyword is the upstream ECSM compiler base (t27 PR #14341), not
  a defect in these specs. No hand-written replacement is committed.

## SSH and network

- `ssh -o BatchMode=yes symbiotic-team2 hostname` → `symbiotic-team2.symbioticeda.com`.
- `fornex`: `git 2.43.0`; no `node`, no `gh`, no `tailscale`; SSH key-only access
  with `~/.ssh/id_ed25519_symbiotic_team2` on the Mac.
- Mac tailnet: `gaia-macbook-air` at `100.64.130.57`; peers do **not** include
  `fornex` or `w3070`.
- `w3070`: public SSH `pangolin.reactotron.ru:22022`, user `t27ssh`.
- Mac Remote Login is off (`:22` has no listener).

## Mesh state on fornex

- `~/t27` is on branch `mesh-rules` at `e44e4b5`.
- All 5 demo tasks: `ASSIGNED_AGENT = ""`, `TS_PENDING` staged, not committed;
  `last_heartbeat = 0`.
- `~/t27-mesh/agents/` contained no live presence file.
- By the 300 s rule, all five demo claims are dead.

## Presence and fallback bus

- `~/t27-mesh/agents/_template.t27` created (840 bytes); directory `0700`.
- `~/t27-mesh.git` created bare; smoke push reached `5a49b1e`, then the test ref
  was deleted. The bare repository is empty and is a standby bus only.
- Presence files are outside git; no heartbeat commits.

## Secret scan

`git log -p` over the fetched `t27os-ladder` refs: 0 matches for
`(api[_-]?key|token|secret)\s*[:=]` and 0 for the key shapes `nvapi-`, `sk-…`,
`ghp_…`, `github_pat_…`, `AIza…`. No `dsh.json` in that history.
