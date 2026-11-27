# MCP Integration

Every MCP tool is registered in the tool catalog **independently of agents**. An agent
receives only its explicitly granted scope — never the full tool set. The grant model is:

```json
{
  "tool_id": "build.verdict.write",
  "agent_id": "0xBuildSupervisor@build.t27",
  "server": "build",
  "risk_class": "medium",
  "requires_human_approval": false
}
```

## Servers

| Server | Manifest | Tools (summary) |
|---|---|---|
| `filesystem` | `mcp/servers/filesystem.mcp.json` | read, write, list (allowlisted paths only) |
| `git` | `mcp/servers/git.mcp.json` | clone, fetch, pull, checkout, branch, merge, status |
| `browser` | `mcp/servers/browser.mcp.json` | navigate, read content, find text, screenshot (read-only) |
| `search` | `mcp/servers/search.mcp.json` | query, index read |

## Policies

- **tool_scopes.json** — default scope per risk class (`low` / `medium` / `high`).
- **risk_classes.json** — the three risk classes with their default tool sets and approval flags.
- **approval_rules.json** — the human-approval rule set for high-impact actions
  (deploy, publish, delete, sign, grant_privileges, revoke_privileges, budget_update).

## Adapters

The three host adapters are in `mcp/adapters/`:

- `filesystem_adapter.md` — the registry and agent files are served from the allowlisted
  `/data/harness/` paths; the registry itself is served by the `registry` MCP server, not the
  filesystem server.
- `git_adapter.md` — clone/fetch/pull/checkout/branch/merge only; no push, no PR creation,
  no tags, no credentials.
- `browser_adapter.md` — read-only navigation of the allowlisted t27.ai surfaces.

## Enforcement

1. The agent requests a tool by id.
2. The **tool authorization middleware** (outside the agent's context) checks:
   - the tool exists in the catalog;
   - the grant matches the agent, the target and the parameters;
   - the risk class of the grant is not looser than the agent's;
   - the parameters match the allowed paths/operations.
3. If any check fails, the call is **refused** (fail-closed).
4. Every call, result and refusal is written to `.trinity/agent_events.jsonl`.

## Least privilege checklist

- [ ] No wildcard tool ids anywhere (`*`, `**`).
- [ ] No wildcard filesystem paths (`*`).
- [ ] No unrestricted shell commands.
- [ ] No credentials in context.
- [ ] No unbounded recursion.
- [ ] No auto-approve of high-risk actions.
- [ ] The approval-gated tools (`deploy.*`, `publish.*`, `sign.*`, `delete.*`,
  `grant_privileges`, `revoke_privileges`) are only granted to `high` risk agents with
  `requires_human_approval: true`.
