# Architecture — T27 Agents Harness

`t27-agents-harness` is the **executory layer** for the T27 999-agent ecosystem. It is not
a second source of truth: canonical `.t27` contracts, tests and golden artefacts live in
`gHashTag/t27` (`specs/`, `tools/`, `schemas/`). The harness references the canonical paths
and adds: the agent registry, discovery indexes, MCP tool catalog and policy, runtime
guards, and the integration test suite.

```
t27-agents-harness/
├── registry/           data layer — 27 house files, core, subagents, indexes, schema
├── mcp/                MCP catalog — servers, policies, adapters
├── runtime/            policy specs — dispatcher, budget, approval, observability, sandbox
├── tests/              t27c test-report suite (alignment, capacity, cross-house, least privilege, allowlist, approval, budget)
├── tools/              t27 spec tools — search, validate, index, policy check
├── docs/               architecture, search, mcp integration, security policy
├── .github/workflows/  registry validation and MCP policy tests
└── specs/              pointer to the canonical t27 agent specs
```

## Data model

- **27 houses** `T27A..T27Z` + `T27#` (kernel) — one house file per house, 37 agents each
  (1 core + 36 subagents) = **999 agents**.
- **Core** agents carry the house letter in their id (`0xBuildSupervisor@build.t27` for
  `T27B`) — the invariant `agent_house_letter_alignment` is enforced by the test suite.
- **Subagents** are task-driven; activation is budget-controlled, never a requirement to
  hold 999 processes or models.
- **Capacity is registry capacity only** — the registry holds the full 999; nothing requires
  999 concurrent runtimes.

## Layers

| Layer | Location | Contents |
|---|---|---|
| Agent contract | `t27/specs/agents/` | canonical `.t27` specs |
| Registry view | `registry/` | house files, core/subagents, indexes, schema |
| Discovery | `registry/indexes/` | by_house, by_capability, by_tool, by_status, by_risk, by_budget |
| MCP catalog | `mcp/servers`, `mcp/policies` | tool manifests, scopes, risk classes, approval rules |
| Runtime | `runtime/` | dispatcher, budget guard, approval middleware, events, sandbox |
| Tests | `tests/`, `tools/` | consistent checks + tool specs |

## Reference

- Canonical t27: https://github.com/Trinity-S-AI-DNA/t27
- MCP server reference: `gHashTag/t27-mcp`
- Agent search is executed by the `tools/*` specs (t27c test-report) and by the `search.query`
  MCP tool (see `mcp-integration.md`).
