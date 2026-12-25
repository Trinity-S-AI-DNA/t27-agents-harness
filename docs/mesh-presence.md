# Mesh presence and heartbeat

Decision (2026-12-14): **heartbeat lives outside git**. Committing a heartbeat
once per minute is 1440 commits per agent per day and only the latest state
matters. Tasks and claims stay in git because they are rare, meaningful records.

## Presence store

Live presence is on `fornex`:

```text
/home/dmitrii_vasilev/t27-mesh/agents/<agent>.t27
```

- Not inside any git repository (no commits, no history noise).
- Directory mode `0700`; one file per agent, rewritten in place.
- TTL: **300 s** (5 min). An older file means the agent is unavailable.
- Fields: `AGENT`, `NODE`, `STATE`, `TASK_ID`, `BLOCK_REASON`,
  `LAST_SIGNAL_UTC`, `CAPABILITIES`, `EVIDENCE`.
- `EVIDENCE` is `measured` only when the command output exists; otherwise
  `claimed`.
- No secrets in presence files.

The tracked copy of the template is [`presence/_template.t27`](../presence/_template.t27).

## Atomic heartbeat

Run from the agent's host, once per minute:

```sh
ts=$(date -u +%Y-%m-%dT%H:%M:%SZ)
ssh symbiotic-team2 "cat > ~/t27-mesh/agents/mac-agent.t27.tmp && mv ~/t27-mesh/agents/mac-agent.t27.tmp ~/t27-mesh/agents/mac-agent.t27" <<EOF
module MeshAgent;

pub const AGENT : str = "mac-agent";
pub const NODE : str = "mac";
pub const STATE : str = "WORKING";
pub const TASK_ID : str = "demo-05-mesh-sync";
pub const BLOCK_REASON : str = "";
pub const LAST_SIGNAL_UTC : str = "$ts";
pub const CAPABILITIES : str = "ssh";
pub const EVIDENCE : str = "measured";
EOF
```

## Read and stale check

```sh
ssh symbiotic-team2 'ls -l --time-style=+%s ~/t27-mesh/agents/*.t27'
```

Before trusting a claim, compare the presence mtime with the 300 s TTL. In the
task file, `last_heartbeat = 0` means the agent never signalled; treat the claim
as dead unless live presence says otherwise.

## Tasks and claims

Tasks live in the mesh bus repo (bare on Fornex, seeded `afc03d9`), cloned to
`~/t27-mesh-bus` on the agent machine. The demo files in `~/t27/mesh/tasks/`
on Fornex are not the bus.

- Task file: `mesh/tasks/<id>.t27` in the bus clone; template:
  [`mesh/tasks/_template.t27`](../mesh/tasks/_template.t27).
- An agent writes its name into `ASSIGNED_AGENT` and sets `TS_ASSIGNED`, then
  commits and pushes to bus `master` **before** starting work. On conflict,
  the later pusher yields.
- If the bus push fails: presence `BLOCKED` with reason, report to the owner.
  Never fake a claim.
- Physical actions (flashing, USB, cables) set `requires_owner_go: true` and run
  only after explicit owner GO.
- Facts journal: only command output + `sha256`, source and time, marked
  `measured` or `claimed`. Contradictions become `UNRESOLVED` in both records
  until re-checked.
- Code work stays in branches in code repos; bus `master` takes claim commits
  directly by design (coordination records, not code).

## Task bus (bare repo)

```text
ssh://dmitrii_vasilev@symbiotic-team2/home/dmitrii_vasilev/t27-mesh.git
```

This bare repo **is** the task SSOT since 2026-12-14 (decision B).
`bootstrap.sh` clones it to `~/t27-mesh-bus` and adds it as remote `mesh` to
an existing `~/t27` clone. The earlier "GitHub primary, bare standby" split
is retired: it made agents claim in one place and read from another.

## Measured baseline 2026-12-14

- `~/t27` on `fornex` is on branch `mesh-rules` at `e44e4b5`.
- All 5 demo tasks have `ASSIGNED_AGENT = ""` and `TS_PENDING` **staged** (not
  committed), with `last_heartbeat = 0`.
- `~/t27-mesh/agents/` contained no live presence file.
- Therefore all five demo claims are dead by the 5-minute rule. An agent taking
  one must commit the reset or its own claim and push before working.
