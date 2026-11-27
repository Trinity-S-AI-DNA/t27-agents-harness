# Git Adapter

Adapter for the **git** MCP server. The harness clones and reads canonical t27 sources, and
the dispatcher merges approved changes; the agent itself never pushes.

| Allowed path | Purpose |
|---|---|
| `/data/harness/repos/t27-agents-harness` | the harness being built (this repo) |
| `/data/harness/repos/t27` | the canonical t27 source tree |

**Denied by default:** push, pull-request creation, tag operations, force-push, credential
access, `.git/hooks` and private keys.

| MCP tool | Host operation |
|---|---|
| `git.clone` | shallow clone of an allowlisted repo |
| `git.fetch` | fetch updates for an allowlisted repo |
| `git.pull` | fast-forward pull |
| `git.checkout` | branch checkout (allowlisted branches only) |
| `git.branch` | create/read local branches |
| `git.merge` | merge a reviewed branch into the worktree |
| `git.status` | worktree status summary |

## Governance

- The repository parent of the harness is `Trinity-S-AI-DNA`; the canonical t27 repo is
  `gHashTag/t27`. Agents may read both; only the owner may push.
- Merge is only allowed for reviewed, sealed changes (golden chain).
- Every git operation is logged to `.trinity/agent_events.jsonl` via `RuntimeEvents`.

## Governance

- `git push` is not part of this server and is refused.
- `git commit` is not part of this server and is refused.
