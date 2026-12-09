---
name: good-time-agency-site-ops
description: "Use when deploying or verifying the Good Time Agency site."
version: 1.0.0
author: Hermes Agent
license: MIT
metadata:
  hermes:
    tags: [deployment, telegram-mini-app, dioxus, rust, axum, vps]
    related_skills: [self-hosted-s3-media]
---

# Good Time Agency site operations

## When to Use

Any session that edits, builds, deploys, or verifies the Good Time Agency site (woody-weed-bot repo, Telegram Mini App, Rust/Axum backend + Dioxus WASM frontend on the VPS). Load before touching code, assets, routes, or media for this project.

Standing workflow for the Good Time Agency project. This bot runs this project — treat these as always-on rules.

## Owner's hard rules (every instance of this task)

- Reply in Russian; lead every report with the live link `https://good-time-agency-130-17-9-230.sslip.io`; the phrase "Good Time Agency" appears in the final answer.
- Reports use the fixed field set: `THEME_TOGGLE_STATUS: / AUTO_THEME_STATUS: / E2E_STATUS: / ROUTES_STATUS: / DEPLOY_STATUS: / TOKEN_STATUS: / BLOCKERS: / NEXT_STEP:`.
- Build and deploy only after gates. "HTTP 200" is never "visual e2e passed" — the owner distinguishes the two and expects you to.
- Never touch `TELEGRAM_BOT_TOKEN` (owner's secret; the env value is empty on the VPS by design) and never publish anything without an explicit owner GO.
- Brand rename: user-facing strings say `Good Time Agency Bot` (service) and `Good Time Agency` (brand); `Woody Weedpecker` stays as one venue of the agency, never renamed. Technical identifiers keep the old name: the binary `woody-weed-bot-server`, asset filename pattern `woody-weed-bot-<hash>.js` in build.rs and Trunk output, the Railway URL `woody-weed-bot-production-370f.up.railway.app`, and the repo name `woody-weed-bot`. Only rename the systemd unit (`woody-weed-bot.service` → `good-time-agency.service`) when separately approved.
- No fake verification: every status line names the command/URL it rests on.

## Procedure

1. Work in the dedicated worktree (`.agents/worktrees/dsh-*` branch), never the primary tree — parallel work dirties it and a checkout/stash there loses someone else's work.
2. Read the exact file regions before patching — edits fail on unread files, and re-reading after a failed edit is mandatory.
3. Gates: `cargo fmt --check`, `cargo check --features backend`, `env -u NO_COLOR trunk build --release`. Commit (lefthook runs on commit).
4. Deploy: `rsync -az --delete dist/ givel-vps:/opt/good-time-agency/dist/`, rebuild the backend on the VPS (`export PATH=/root/.cargo/bin:$PATH && cargo build --release --features backend` from `/opt/good-time-agency/`), then `systemctl restart good-time-agency.service`. The systemd unit was renamed from `woody-weed-bot.service` to `good-time-agency.service` — update any scripts referencing the old name.
5. Verify: run `scripts/verify-prod.sh [BASE_URL] [DIST_DIR]` (served index -> asset names -> sha256 equality -> routes -> API), then the specific UI change in a browser. Never call step 5 done on the script alone.

## Admin Ops v1 (command center tab)

Added in worktree `dsh-bc36c142-97cf`, commit `6c4a343` — deployed live on VPS without GitHub push (server-side hooks block push: clippy `-D warnings` on pre-existing warnings, integration tests need `DATABASE_URL`).

Backend (`src/api/admin_ops.rs`, gated by `check_admin`, never exposes `TELEGRAM_BOT_TOKEN`):
- `GET /api/admin/system-health` — release version, 7-route health list, storage mode, Telegram flags, audit-record count
- `GET/POST /api/admin/audit` — append-only evidence log (actor/action/target/before/after/result/channels/ip)
- `GET/POST /api/admin/media/status`, `POST /api/admin/media/retry-s3`, `GET /api/admin/media/uploads` — honest S3 probe (TCP connect; DEGRADED when refused, never "S3 active" on a dead endpoint), fallback `/data/uploads` listing

Frontend (`src/ui/screens/admin_ops_screen.rs`, `OpsTab` component wired into `Tab::Ops` in `admin_screen.rs`):
- APP / DEPLOY / MEDIA / TELEGRAM clickable status chips answering what works, what is degraded, what to do
- Release Integrity card: compares live `index.html` asset names vs build-time `ASSET_MANIFEST` (server cannot hash in-memory chunks; build.rs embeds `BUILD_TIMESTAMP` and `ASSET_MANIFEST`)
- Media Storage card: honest DEGRADED/FALLBACK status for S3
- Telegram Mini App diagnostics card with owner checklist posted to audit log
- Audit Log table + JSON export button

## Pitfalls

- **The backend serves `dist/` from memory**: files rsynced to disk are NOT live until the service restarts. A deploy without a restart serves old asset hashes (new ones then 404). Confirm by checking which hash `/quests` HTML references vs what's on disk.
- **Never copy the repo-root `index.html` over `dist/index.html`** — it drops trunk's injected asset tags and the Mini App goes blank. Sync `dist/` only.
- **rsync flattening pitfall**: `rsync -az src/file givel-vps:/path/` flattens — a single file lands as just the filename at dest, *not* preserving directory structure. Use `rsync -az src/ givel-vps:/path/src/` with trailing slashes on both sides to preserve structure. If `src/api/admin_ops.rs` lands as `/opt/good-time-agency/admin_ops.rs` instead of `/opt/good-time-agency/src/api/admin_ops.rs`, the backend build will not see it.
- **Caddy reverse proxy**: `good-time-agency-*` domains proxy all paths to the Rust server on `127.0.0.1:3000`. Admin endpoints (`/api/admin/system-health`, `/api/admin/media/status`, `/api/admin/audit`) return **401 without auth** — that is expected and means the routes are registered, not missing. A 404 means the new binary is not running.
- **Server-side GitHub hooks block push**: `clippy -- -D warnings` fails on pre-existing codebase warnings, and integration tests require `DATABASE_URL`. Neither is caused by your changes. The VPS deploy does not depend on GitHub — deploy the worktree directly; push only when the owner separately approves clearing the hook failures.
- **lefthook's commit-time `cargo check` outruns short terminal timeouts** (a cold check took ~51s+) — give commits 300s+, or run the check in the background. A timed-out commit leaves changes staged but uncommitted; re-verify with `git log`/`git status` before re-running.
- **When GitHub push is blocked by server-side hooks**, back up the worktree instead of force-pushing or bypassing hooks with `--no-verify`: `tar czf /tmp/<project>-<commit>.tar.gz -C <worktree> .git src migrations build.rs Cargo.toml Cargo.lock`. The VPS deploy does not depend on GitHub — deploy the worktree directly (`rsync dist/`, rebuild backend on VPS, `systemctl restart good-time-agency.service`). Push only on a separate owner GO after hook failures are cleared.
- **The VPS dir is not a git repo** and non-interactive SSH has no cargo in PATH — run `export PATH=/root/.cargo/bin:$PATH` before any build there, and `cargo build --release --features backend` from `/opt/good-time-agency/` to rebuild the backend after rsyncing source.
- **Verifying this Dioxus WASM SPA with a browser**: after navigation, wait in a bounded loop for the target DOM node before reading it; `getComputedStyle(querySelector(...))` throws on null when WASM hasn't rendered yet. Outside Telegram the booking CTA reads "Откройте через Telegram" — expected, not a bug.
- Theme state persists through `localStorage` markers `wwb_theme` + `wwb_theme_explicit`; the admin entry gesture is 3 rapid logo taps (800ms window) → `/admin`. Verify both from the live URL after deploy. The click-through e2e that proves them: read `data-theme` + `localStorage` before any click (a bare legacy `wwb_theme` WITHOUT the explicit marker must NOT freeze auto-theme), click the 🌓 toggle once (theme flips, `wwb_theme_explicit=1` appears, body `background-color` changes), click again (round-trips back), then triple-tap the "Good Time Agency" logo and read `location.pathname` (`/` → `/admin`).
- **Driving BrowserOS neo when the session's toolset has no neo MCP tools:** the neo server's HTTP MCP endpoint (`http://127.0.0.1:9211/mcp`, the BrowserClaw main profile holding the live logins) is stateful — `initialize` first, then send the returned `mcp-session-id` header on every later POST. `orca bot tools add` cannot probe it (its health check hits the session-id wall), so keep a stdio bridge that opens the session and forwards stdin JSON-RPC lines to POSTs, and call tools through it. More than one claw-server can be running on different ports; confirm the one you picked actually has a browser behind it (a server whose browser is gone answers every call "browser link lost" forever, while its port still accepts connections).
- Media images come from S3-compatible storage now — see the `self-hosted-s3-media` skill. When storage moves, DB `image_url` rows (quests/events) must be re-pointed and re-verified, not just the upload path.
- Deploy evidence goes into the worktree's `build/theme-e2e/report.md` as a dated round (root cause, commands with their real results, what is NOT yet proven) and is committed in the worktree — local only; push only on a separate GO.
- **Truncated error checks miss real compile errors** — always read the FULL build output (it auto-saves to a file past the inline limit) and scan every line for `^error`, never rely on a truncated tail.
- **MCP bridge down, CDP still alive** — when the neo MCP bridge reports "browser link lost" forever and its port still accepts connections but every tool call fails, the raw CDP endpoint on port 9333 usually still works: `curl http://127.0.0.1:9333/json/list` lists open tabs with `webSocketDebuggerUrl` handles; connect via `ws://127.0.0.1:9333/devtools/page/<id>` and run `Page.navigate`, `Emulation.setDeviceMetricsOverride` (375x667 mobile), `Page.captureScreenshot`. Use this as a fallback for navigation+screenshot verification when the MCP bridge is unusable — do not relaunch the browser, do not fall back to another browser tool.
- **SPA 404 with HTTP 200 means a route-name mismatch** — when curl returns 200 for a path but the browser shows "Page not found", the server is serving index.html (SPA fallback) and the Dioxus router enum in `src/ui/routes.rs` does not contain that exact path. Check `#[route(...)]` on the Route variants — e.g. `/bookings` 404ed while `/my-bookings` worked. Fix: add `#[route("/bookings")]` alias and a matching `fn Bookings()` component rendering the same screen, then rebuild frontend (`trunk build --release`) + backend (`cargo build --release --features backend`), rsync `dist/`, restart `good-time-agency.service`. Never declare a route "broken" from curl alone; confirm with a browser screenshot that the page title/heading is not "404".
