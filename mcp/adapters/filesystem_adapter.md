# Filesystem Adapter

Adapter for the **filesystem** MCP server. It exposes only the agent-owned working files inside
`/data/harness/`:

| Allowed path | Purpose |
|---|---|
| `/data/harness/registry` | the 999-agent registry and indexes |
| `/data/harness/tests` | the test suite and tool specs |
| `/data/harness/docs` | this harness's documentation |

**Denied by default:** everything else. In particular `*.env`, `*.key`, `*.pem`, `*secret*`,
`*.token` and the `.trinity/` audit directory are blocked patterns on this server.

The adapter maps the MCP tool ids to host operations:

| MCP tool | Host operation |
|---|---|
| `filesystem.read` | read-only open of the allowlisted paths |
| `filesystem.write` | write to the allowlisted dirs, never outside them |
| `filesystem.list` | directory listing of the allowlisted dirs |

No command execution, no shell, no raw file handles. The adapter is driven by the runtime
`RuntimeSandbox` (default `READ_ONLY`).

## Governance

- The adapter is configured by the server manifest, not by the agent.
- Every read/write is logged to `.trinity/agent_events.jsonl` via `RuntimeEvents`.
- The sandbox enforces the max file size (default 8 MiB).
