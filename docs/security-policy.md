# Security Policy — T27 Agents Harness

The harness applies **fail-closed** controls: unknown tools, missing policies, expired or
mismatched permissions, and out-of-parameter requests are refused before execution.

## Core controls

1. **Least privilege.** Every agent receives only the minimum MCP tool set; the grant is
   per-agent, per-tool, per-target. No agent holds the full tool set.
2. **Tool authorization middleware.** Authorization is evaluated outside the agent's context,
   bound to actor, tool, target and parameters. If any check fails, the call is refused.
3. **Human approval.** High-impact actions — deploy, publish, delete, sign, grant and revoke
   privileges, budget updates — require a human sign-off. Approval is granted per actor +
   tool + target.
4. **Structured outputs.** Tool call and results are validated against the schemas
   (`agent.schema.json`, `tool.schema.json`, `delegation.schema.json`); sensitive data is
   masked in logs.
5. **Audit log.** Every decision, tool call, refusal and result is appended to
   `.trinity/agent_events.jsonl` via `RuntimeEvents` (append-only).
6. **Budget guard.** Per-agent and per-task limits on tool calls (`max_tool_calls_per_task`),
   tokens, cost (`max_cost_usd_per_task`) and chain depth (`max_depth`).
7. **Circuit breaker.** On cascade failure, a delegation chain stops — it does not auto-repeat.

## Server defaults (fail-closed)

The MCP servers ship with the following default-deny settings:

| Setting | Default |
|---|---|
| `default_deny` (tool scope) | `true` |
| wildcard tool ids | forbidden |
| wildcard filesystem paths | forbidden |
| unrestricted shell commands | forbidden |
| credentials in context | forbidden |
| unbounded recursion | forbidden |
| auto-approve of high-risk actions | forbidden |

## Agent id invariant

For every agent in house `T27X` (X = A..Z) the first character after `0x` in `agent_id` MUST
be `X`; the kernel house `T27#` uses ids `0x#...`. Any violation is a test failure
(`test_agent_house_letter_alignment`).

## Secrets and data

- Never commit secrets, tokens or keys. The `.gitignore` covers `.trinity/` and
  `.trinity/seals/`.
- The audit log masks sensitive fields; the generator verifies no credential-like fields
  leak into the registry.
- The browser server cannot enter credentials and cannot return DOM snapshots.

## Audit

Every event line carries: `ts`, `actor` (agent id), `event` (one of the `RuntimeEvents`
codes), `tool` (or `action`), `target`, `result` (approved/refused/passed/failed), and the
sha256 of the request payload, where applicable.
