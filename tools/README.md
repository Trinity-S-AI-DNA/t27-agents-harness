# Tools — t27-agents-harness

The four tools are `.t27` specs (source language of this repo), evaluated by
`t27c test-report`. Each tool spec asserts the contract of the tool as verified constants
drawn from the registry.

## tools_search_agents

Searches the 999-agent registry on several dimensions at once (house, capability, tool,
risk, status, budget) and returns a structured response:

```json
{
  "query": "build supervisor with registry.read",
  "matches": [{"agent_id": "0xBuildSupervisor@build.t27", "house": "T27B", "score": 1.0,
               "capabilities": ["delegate_build"], "allowed_tools": ["registry.read"]}],
  "policy": {"max_parallel_subagents": 8, "require_approval_for_deploy": true}
}
```

The spec asserts the response contract (4 response fields) and the policy envelope
(`max_parallel_subagents = 8`, `require_approval_for_deploy = true`).

## tools_validate_registry

Validates the registry against the capacity contract: 999 agents = 27 core + 972 subagents,
one house file per house (27), one schema per record kind (6 schema files).

## tools_generate_indexes

Rebuilds the six discovery indexes (`by_house`, `by_capability`, `by_tool`, `by_status`,
`by_risk`, `by_budget`) and asserts their internal consistency (totals == 999, every agent
present, no unknown tool ids).

## tools_check_mcp_policy

Checks the MCP policy surface: no wildcard grants (0), no unknown tool ids (0),
`grant_privileges`/`revoke_privileges` present (10 approval-gated tool ids), high-risk
agents flagged, approval rules complete.

## Canonical invocation

```bash
t27c test-report tools/*     # all tools (exit 0 = all pass, 1 = a tool failed, 2 = BLOCKED)
t27c test-report tools/search_agents.t27
```

Compiling the spec IS the check (the tools assert the exact registry values the generator
wrote).
