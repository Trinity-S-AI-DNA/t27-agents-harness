# Mesh — task records and claims

Tasks are rare, meaningful records, so they stay in git. Presence is live
telemetry and stays outside git (see [`presence/README.md`](../presence/README.md)).

- Task file: `mesh/tasks/<id>.t27`; tracked template:
  [`mesh/tasks/_template.t27`](tasks/_template.t27).
- Claim before work: set `ASSIGNED_AGENT`, `task_status = TS_ASSIGNED`, push.
  On conflict, the later pusher yields.
- Physical actions set `requires_owner_go : bool = true` and run only after
  explicit owner GO.
- Evidence: command output + `sha256`, source and time, marked `measured` or
  `claimed`. Contradictions become UNRESOLVED in both records until re-checked.
- Work in a branch; merge only after owner review.

The task lifecycle is the ECSM machine
[`specs/mesh/task_lifecycle.ecsm.t27`](../specs/mesh/task_lifecycle.ecsm.t27)
(Pending → Assigned → Working → Blocked → Done/Failed).
