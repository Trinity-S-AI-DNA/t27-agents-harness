# ECSM — the state machine under agent collaboration

Collaboration in this harness is modelled as **ECSM state machines**, not ad-hoc
flags. The machine layer comes from
[`Trinity-S-AI-DNA/t27-ecsm-core`](https://github.com/Trinity-S-AI-DNA/t27-ecsm-core)
(pinned at `3bfdbf9` when this page was written). The grammar is the ECSM one:

```text
machine <name> {
  initial <state>;
  state <s> {
    on <event> when <guard> do <action> within <bound> goto <target>;
    terminal;
  }
}
```

## Machines in this repo

| Machine | File | States |
|---|---|---|
| Presence | `specs/mesh/presence.ecsm.t27` | Idle → Working → Blocked → Done; Offline (stale) |
| Task lifecycle | `specs/mesh/task_lifecycle.ecsm.t27` | Pending → Assigned → Working → Blocked → Done/Failed |

The live presence file is a *view* of the presence machine: `STATE` must be one
of `IDLE`, `WORKING`, `BLOCKED`, `DONE`; a file older than 300 s is `Offline`.
The task record is a view of the task machine: `task_status` follows
`TS_PENDING..TS_FAILED`.

## What is generated, what is authored

- Authored: the `.t27` machines and the templates. No hand-written decision
  logic outside the machine; guards and transitions are the only place where a
  state changes.
- Data: presence files, task records, registry JSON. They carry values, not
  decisions.
- Evidence: command output + `sha256`, marked `measured` or `claimed`.

## Compiler status (measured 2026-12-14)

`t27c 0.5.2` cannot parse the `machine` keyword yet:

```text
--- test report: business_logic.t27 ---
  BLOCKED  codegen failed: parse error at module level near line 11:
  unexpected token after expression statement: Ident
```

That is the upstream ECSM compiler base (t27 PR #14341), not a defect in these
specs. The machines stay in the repo as the SSOT; codegen is gated on a t27c
build that carries the machine base. Do not translate them into hand-written
JSON logic to "make it run" — that would create a second source of truth.

## Boundaries

- The harness references the ECSM core; it does not vendor or modify it.
- A machine change is a spec change plus evidence, never a template-only tweak.
- Physical actions still require `requires_owner_go: true` and explicit owner GO.
- Secrets never enter machines, presence, task records or evidence.
