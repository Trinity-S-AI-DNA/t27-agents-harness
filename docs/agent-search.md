# Agent Search

`tools/search_agents.t27` (plus the `search.query` MCP tool) searches across the 999-agent
registry on several dimensions at once. The response shape is structured JSON:

```json
{
  "query": "build supervisor with registry.read",
  "matches": [
    {
      "agent_id": "0xBuildSupervisor@build.t27",
      "house": "T27B",
      "score": 1.0,
      "capabilities": ["delegate_build"],
      "allowed_tools": ["registry.read", "build.plan.read"]
    }
  ],
  "policy": {
    "max_parallel_subagents": 8,
    "require_approval_for_deploy": true
  }
}
```

## Dimensions

- **house** — `T27B` (or `#` for the kernel house). Quick team selection.
- **capability** — `delegate_build`, `compile_code`, `deploy_artifacts`, `query_logs`, …
- **tool** — which agents may call a specific MCP tool, e.g. `registry.read`.
- **risk** — `low` / `medium` / `high`.
- **status** — `active` (default), `dormant`, `blocked`, `deprecated`.
- **budget** — max tool calls, max cost (USD), max chain depth.

## Indexes used

| Index | Key |
|---|---|
| `by_house.json` | house → agent ids |
| `by_capability.json` | capability → agent ids |
| `by_tool.json` | tool id → agent ids |
| `by_status.json` | status → agent ids |
| `by_risk.json` | risk class → agent ids |
| `by_budget.json` | budget dimension → agent ids |

The generator (`tools/generate_indexes.t27`) rebuilds all six indexes after registry edits.

## Search rules

1. At least one dimension is required.
2. A result always carries `agent_id`, `house`, `score`, `capabilities`, `allowed_tools`.
3. `allowed_tools` is the intersection of the agent's `mcp_tools` with the request scope.
4. The search never leaks `requires_human_approval` of other agents, and never returns
   agents whose `status` is not in the requested status set.
5. The policy envelope is fixed: `max_parallel_subagents = 8`, `require_approval_for_deploy = true`.
