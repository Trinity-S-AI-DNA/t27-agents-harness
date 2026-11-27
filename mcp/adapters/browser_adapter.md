# Browser Adapter

Adapter for the **browser** MCP server. Headless browsing for the agent-search surfaces with
read-only inspection. No form filling, no credentials, no DOM snapshots that could carry secrets.

| Allowed URL | Purpose |
|---|---|
| `https://t27.ai` | canonical product surfaces |
| `https://agent-search.t27.ai` | the agent catalog search surface |

**Blocked patterns:** `*.local` loopbacks, iframes, password fields, autofill.

| MCP tool | Host operation |
|---|---|
| `browser.navigate` | navigate to an allowlisted URL |
| `browser.read_content` | extract the visible, text-only content |
| `browser.find_text` | search the visible text for a query |
| `browser.screenshot` | screenshot of the visible viewport only |

## Governance

- The browser adapter never fills forms and never enters credentials.
- Page content is scrubbed of secrets before it is handed to an agent.
- Screenshots are limited to the visible viewport and are not stored long-term.
- Every navigation and read is logged to `.trinity/agent_events.jsonl` via `RuntimeEvents`.

## Governance

- The browser adapter cannot drive the Trinity automation server; that is out of scope.
- DOM snapshots are never returned to the agent.
