# Agent connectivity — mac, Fornex, w3070

Measured 2026-12-14. Any agent with a shell can connect; there is no separate
connector, daemon or MCP server for SSH. The agent runs `ssh` like any other
command.

## Nodes

| Node | SSH endpoint | User | Key | Role |
|---|---|---|---|---|
| `mac` (`gaia-macbook-air`) | tailnet `100.64.130.57`; Remote Login **off** | `playom` | — | DSH on `127.0.0.1:3080`, git, `t27c` |
| `fornex` (`symbiotic-team2`) | `symbiotic-team2.symbioticeda.com:22` | `dmitrii_vasilev` | `~/.ssh/id_ed25519_symbiotic_team2` | git + mesh coordination; no node/gh/dsh |
| `w3070` | `pangolin.reactotron.ru:22022` | `t27ssh` | `~/.ssh/id_ed25519` | AX7203 build host (WSL2) |

## One-shot commands

```sh
ssh symbiotic-team2 'cd ~/t27 && git status --short --branch'
ssh w3070 'uname -a'
```

`BatchMode=yes` works on `fornex` (the key is in `authorized_keys`), so agents can
use it non-interactively. Interactive work uses plain `ssh symbiotic-team2`.
For long jobs, run inside `tmux`/`screen` on the remote host.

## DSH

DSH binds `127.0.0.1:3080` and must not be exposed directly. From another device,
tunnel to the host where DSH runs:

```sh
ssh -L 3080:127.0.0.1:3080 <host-that-runs-dsh>
```

`fornex` has no `node` and no `dsh`, so DSH runs on `mac` or `w3070`. Remote
Login on `mac` is currently **off** (`:22` has no listener); do not enable it
just for agents until the tailnet path is verified.

## Measured vs documented

`AGENTS.md` §17 of the VPS mesh says "only Tailscale (MagicDNS), do not open
ports". Measured on 2026-12-14:

- `fornex` is **not** in the Mac tailnet (`tailscale status` does not list it);
- the VPS has no `tailscale` binary;
- SSH `:22` listens on `0.0.0.0` and the hostname resolves over public DNS;
- the actual protection is key-only SSH (password policy not verified; needs root).

Fix order: install Tailscale on `fornex` and `w3070`, verify login over the
tailnet from two machines, then close public SSH. Before closing, verify
`PasswordAuthentication no` and `PermitRootLogin no` as root.

## GitHub deploy keys (measured 2026-12-14)

- Org `Trinity-S-AI-DNA` had `deploy_keys_enabled_for_repositories: false`
  (measured); the org admin enabled it (verified by GET). The flag is
  org-wide; no keys are registered anywhere except `t27` (below).
- `t27` (private, default branch `master`): both onboarding keys are
  registered **write** deploy keys, one per computer, revocable by id.
  Test-branch push + delete verified with each key on 2026-12-14.
- Branch protection is unavailable (API 403, private repo on free plan),
  so `master` is protected by policy only: agents push `agent/*` branches,
  never `master`, merges by PR after owner review.
- No deploy keys on `t27os-ladder`, `t27-ecsm-core`, `t27-agents-harness`.

## Security

- No tokens, keys or passwords in `mesh/`, presence files, reports or chat.
- The repository is public: treat every committed host fact as public.
- Public SSH stays key-only; do not add password auth or root login.
