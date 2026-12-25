# Presence — tracked template only

Live presence is **not** in git. It lives on `fornex`:

```text
/home/dmitrii_vasilev/t27-mesh/agents/<agent>.t27
```

One file per agent, rewritten in place, TTL **300 s**. A heartbeat committed to
git would be 1440 commits per agent per day; only the latest state matters.

This directory holds the tracked template [`_template.t27`](_template.t27) and
nothing live. The policy and the write command are in
[`docs/mesh-presence.md`](../docs/mesh-presence.md). The presence machine is
[`specs/mesh/presence.ecsm.t27`](../specs/mesh/presence.ecsm.t27).
