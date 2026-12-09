---
name: self-testing-via-userbot
description: Mandatory skill for self-testing Telegram bot functions using the owner's userbot (agent-telegram). Ensures all bot commands are tested via real MTProto client before marking tasks complete.
---

# Self-Testing via Userbot (agent-telegram)

## Overview

The `agent-telegram` userbot provides **real end-to-end testing** by acting as a genuine Telegram user via MTProto. This is the **mandatory verification layer** — no feature is considered done until it passes the userbot test suite.

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                    SELF-TESTING ARCHITECTURE                    │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│   ┌─────────────┐     MTProto (real user)      ┌────────────┐  │
│   │  Userbot    │ ─────────────────────────────▶ │ Telegram   │  │
│   │ (agent-     │   /dsh, /start, /help, etc.    │ Bot API    │  │
│   │  telegram)  │                                │ (Bot API)  │  │
│   └──────┬──────┘                                └─────┬──────┘  │
│          │                                               │          │
│          ▼                                               ▼          │
│   ┌─────────────┐     Verification              ┌────────────┐  │
│   │  Test       │ ◀────────────────────────────── │ Bot        │  │
│   │  Runner     │     Response validation         │ Response   │  │
│   │ (bot-test)  │                                 │            │  │
│   └─────────────┘                                └────────────┘  │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

## Core Components

### 1. Userbot (`~/agent-telegram/`)
- **Location**: `/Users/playra/agent-telegram/`
- **Session**: `~/.config/tg-userbot/session` (MTProto StringSession)
- **Credentials**: macOS Keychain `telegram-agent` (api_id, api_hash, phone)
- **Entry point**: `tg.mjs` (read-only, no write APIs by design)
- **MCP Server**: `mcp.mjs` (for Cursor integration)

### 2. Test Runner (`~/agent-telegram/bot-test.mjs`)
- **Location**: `/Users/playra/agent-telegram/bot-test.mjs`
- **Command**: `cd ~/agent-telegram && node bot-test.mjs [test...]`
- **NPM Script**: `npm run bot-test -- [test...]`
- **Exit Codes**: 0 = all pass, 1 = any failure, 2 = fatal error

### 3. Test Cases (Mandatory)

| Test | Command | Verification |
|------|---------|--------------|
| `dsh` | `/dsh` | Inline `web_app` button present, URL contains `token=`, curl returns 303 |
| `start` | `/start` | Non-empty text reply received |
| `help` | `/help` | Help text present |

## Mandatory Test Protocol

### Pre-Deployment Checklist (MANDATORY)
Before marking ANY Telegram bot feature as complete:

1. **Run full test suite**:
   ```bash
   cd ~/agent-telegram && npm run bot-test -- dsh start
   ```
   Must return: `"passed": 2, "failed": 0`

2. **Verify DSH auth flow**:
   - Bot returns inline `web_app` button (`KeyboardButtonWebView`)
   - URL contains valid `token=` parameter
   - `curl <url>` returns HTTP 303

3. **Verify WebSocket path**:
   - Cookie from 303 redirect + HTTP/1.1 + Origin header → 101 Switching Protocols

4. **Validate bot commands registered**:
   ```bash
   curl -s "https://api.telegram.org/bot<TOKEN>/getMyCommands?scope={'type':'all_private_chats'}"
   ```
   Must return all expected commands with correct descriptions.

### Test Runner Architecture (`bot-test.mjs`)

```javascript
// Core pattern (from bot-test.mjs):
async function sendAndWaitReply(client, text) {
  const bot = await client.getEntity(BOT);
  const before = await client.getMessages(bot, { limit: 1 });
  const beforeId = before[0]?.id ?? 0;
  await client.sendMessage(bot, { message: text });

  // Poll for reply with beforeId filter
  while (Date.now() < deadline) {
    const msgs = await client.getMessages(bot, { limit: 3 });
    const newer = msgs.find(m => m.id > beforeId && m.out === false);
    if (newer) return newer;
    await new Promise(r => setTimeout(r, 1500));
  }
  return null;
}
```

### Critical Test: `/dsh` Command

```javascript
async function testDsh(client, results) {
  const reply = await sendAndWaitReply(client, "/dsh");
  const url = extractUrlButton(reply);  // Must find web_app button
  const status = curlStatus(url);       // Must return 303
  if (status !== 303) FAIL;
  if (!url.includes('token=')) FAIL;
  PASS;
}
```

## Mandatory Verification Gates

### Before ANY "Done" Status:
- [ ] `npm run bot-test -- dsh start` → **2 passed, 0 failed**
- [ ] `curl <dsh_url>` → **303**
- [ ] `curl --http1.1 -b cookie` → **101 Switching Protocols**
- [ ] `getMyCommands` returns all expected commands

### Failure = Blocked
- **No feature is "done"** until userbot test passes
- **No exceptions** — even if curl tests pass, userbot test is mandatory
- **Document failures** in `bot-test.mjs` results JSON

## Integration with Workflow

### In Task Completion:
```yaml
# Before marking task "done":
verify:
  - run: "cd ~/agent-telegram && npm run bot-test -- dsh start"
    expect: "passed: 2, failed: 0"
```

### In CI/CD (Future):
```yaml
test:
  runs-on: self-hosted
  steps:
    - uses: actions/checkout@v4
    - run: cd agent-telegram && npm run bot-test
```

## Troubleshooting

| Symptom | Cause | Fix |
|---------|-------|-----|
| `401 Unauthorized` on `getMe` | Bot token invalid/expired | Get new token from @BotFather |
| `No inline URL button` | `handleDSHCommand` not using `Markup.button.webApp` | Check `dshCommand.ts` uses `Markup.button.webApp` |
| `WebSocket 400/401` | Missing cookie or wrong HTTP version | Use `--http1.1` + cookie from 303 redirect |
| `No API key for provider: auto` | Missing ZAI/NVIDIA keys in DSH env | Add `EnvironmentFile=-/root/.dsh/zai-local.env` to dsh.service |

## Security Rules

1. **Never commit tokens** — session in `~/.config/tg-userbot/` (gitignored)
2. **Credentials in Keychain** — `security add-generic-password -s telegram-agent -a api_id -w '...'`
3. **No write APIs in userbot** — enforced by `selftest()` check
4. **Tokens in chat = compromised** — rotate immediately via `systemctl restart dsh.service`

## Evidence Collection

Every test run produces JSON evidence:
```json
{
  "bot": "@t27ai_bot",
  "ran": 2,
  "passed": 2,
  "failed": 0,
  "results": [
    {"name": "dsh", "pass": true, "buttonType": "web_app", "url": "...", "status": 303},
    {"name": "start", "pass": true, "why": "reply received", "preview": "..."}
  ]
}
```

This evidence **must** be attached to task completion artifacts.

---

## Enforcement Rule

> **No Telegram bot feature is "done" until `npm run bot-test -- dsh start` returns `"passed": 2, "failed": 0`.**
>
> This skill is **mandatory** and **non-negotiable**. Any task claiming Telegram bot functionality without passing this test is **incomplete**.

---

**Skill Version**: 1.0
**Created**: 2026-12-09
**Owner**: Dmitrii T27 DEV
**Enforcement**: Mandatory for all Telegram bot tasks