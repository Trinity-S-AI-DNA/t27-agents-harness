# t27-agents-harness

Reusable harness for the **T27 999-agent ecosystem**. This is the executory layer, not a
second source of truth: canonical `.t27` contracts, tools, schemas and tests live in
`gHashTag/t27` (`specs/`, `tools/`, `schemas/`). The harness references the canonical paths
and adds the agent registry, discovery indexes, MCP tool catalog, policy and integration tests.

> One agent, one worktree. This is a data + policy registry, not a runtime. Nothing here runs
> 999 processes at once; the 999 is the **registry capacity**.

## Cells

| Cell | Contents |
|---|---|
| `registry/` | 27 house files (`T27A..T27Z` + `T27#`), 27 core agents, 972 subagents, indexes, JSON schemas |
| `mcp/` | MCP server manifests, tool scopes, risk classes, approval rules, host adapters |
| `runtime/` | policy specs: dispatcher, budget guard, approval middleware, events, sandbox (all `.t27`) |
| `presence/` | presence template for real agents; live heartbeats stay outside git on Fornex |
| `mesh/` | mesh task template and claim rules for real-agent collaboration |
| `specs/mesh/` | ECSM machines: presence and task lifecycle |
| `tests/` | 7 test specs run by `t27c test-report` |
| `tools/` | 4 spec tools: search, validate registry, generate indexes, check MCP policy |
| `docs/` | architecture, agent search, MCP integration, security policy, connectivity, mesh presence, ECSM collaboration |
| `specs/README.md` | pointer to the canonical t27 agent specs and the harness-local mesh machines |

## Capacity (fixed)

```text
HOUSE_TOTAL_CAPACITY: 999
CORE_AGENTS: 27
SUB_AGENTS_TOTAL: 972
SUB_AGENTS_PER_CORE: 36
TEAM_SIZE_INCLUDING_CORE: 37

INVARIANT: 27 + (27 * 36) == 999
CAPACITY_POLICY: registry capacity, not concurrent runtime processes
```

## Setup

1. `git clone <this repo>` (or `gh repo clone Trinity-S-AI-DNA/t27-agents-harness`)
2. Reference the canonical t27: `git remote add t27 <https://github.com/gHashTag/t27.git>`
3. Run the test suite from a **clean checkout**:

   ```bash
   t27c test-report tests/*.t27
   ```

   (exit 0 = all pass; 1 = a test failed; 2 = BLOCKED / does not compile)

4. Regenerate the discovery indexes after registry edits:
   `t27c test-report tools/generate_indexes.t27`

## Adding an agent

1. Edit the canonical spec in `t27/specs/agents/<role>.t27`.
2. Regenerate the registry with the generator (keep the generator in `~/.hermes/cache/scratch`).
3. Re-run `t27c test-report tests` and `t27c test-report tools`.

## Files

- **No `.py` files.** The source language is `.t27` (Compiler-as-SSOT; see the t27 repo).
- Everything generated from the registry is regenerated, never hand-edited.
- The generator lives in `~/.hermes/cache/scratch` (scratch, not the repo).
