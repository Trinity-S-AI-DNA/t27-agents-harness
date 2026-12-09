---
name: t27-agents-harness
description: "Setup and verify the T27 999-agent harness repo."
version: 1.0.0
author: Hermes Agent
license: Apache-2.0
platforms: [macos]
metadata:
  hermes:
    tags: [t27, agents, harness, registry, discovery, mcp, .t27, capacity, 999, tests]
---

# t27-agents-harness — setup and verification

This skill covers the complete build-and-verify workflow for the
`t27-agents-harness` repository: the 999-agent registry, discovery indexes,
MCP tool catalog with least-privilege policies, runtime policy specs, and the
consistent test suite.

## Capacity invariants (fixed)

```text
HOUSE_TOTAL_CAPACITY: 999
CORE_AGENTS: 27
SUB_AGENTS_TOTAL: 972
SUB_AGENTS_PER_CORE: 36
TEAM_SIZE_INCLUDING_CORE: 37

INVARIANT: 27 + (27 * 36) == 999
CAPACITY_POLICY: registry capacity, not concurrent runtime processes
```

## AUTO FREE model routing (models/routing/)

See skill `t27-auto-free-routing` for full details. Key rules:

- **Preferred tiers** (in order): local > free > cached > open_weights > paid_api.
- `MAX_AUTO_PAID_CALLS = 0`; `PAID_CALL_REQUIRES_OWNER_APPROVAL = true`.
- **MoE dispatch**: select experts by capability, never one universal agent.
- **Privacy**: `DEFAULT_PRIVACY_TIER = local_first`; sensitive tasks use local only.
- **Invariants**: expert.tool_scope <= dispatcher.tool_scope, expert.data_scope <=
  task.data_scope, expert.budget <= task.budget, expert.privacy_class >= task.privacy_class.

## Coder T27 sync (Coder T27 external actor)

See skill `t27-coder-t27-sync` for full details. Key rules:

- **Output contract**: claim without reproducible artifact is NOT done. Every claim
  MUST include claim_id, statement, artifact_path, artifact_hash, verification_command,
  verification_result, scope, t27l_ref.
- **T27L JSON is mandatory**: written to declared evidence path, repeated in full in
  handoff message, hash-recorded in verification report.
- **Handoff package** — the only acceptable end-of-iteration artifact:
  run_record, task_id, milestone_ids, test_report, t27l_json, artifact_manifest,
  changed_files, verification_commands, open_blockers, next_owner_action.
- **Registration** (T27B house):
  `0xBuilder@build.t27` | role: Builder | capabilities: implement_spec, run_tests,
  generate_artifacts, prepare_handoff | mcp_tools: [] | status: waiting_on_artifacts |
  external_actor: true | external_actor_id: Coder T27 | handoff_channel: T27L.
- **Forbidden**: publish_without_approval, modify_history, claim_unverified_artifact,
  use_python_source.

- 27 houses: `T27A`..`T27Z` + `T27#` (kernel), each with 1 core + 36 subagents = 37 agents.
- Agent id convention: `0x<role>@<domain>.t27`. First char after `0x` MUST equal the
  house code (e.g. `0xBCore@build.t27` -> house `T27B`; `0x#Core@kernel.t27` -> `T27#`).

## Layout

```text
t27-agents-harness/
├── README.md, AGENTS.md, LICENSE, .gitignore
├── .github/workflows/registry-validation.yml, mcp-policy-tests.yml
├── docs/architecture.md, agent-search.md, mcp-integration.md, security-policy.md
├── registry/houses/T27A..Z.agents.json (27), core/core_agents.json (27),
│   subagents/subagents.json (972), indexes/{by_house,by_capability,by_tool,
│   by_status,by_risk,by_budget}.json, schema/{agent,delegation,tool}.schema.json
├── mcp/servers/{filesystem,git,browser,search}.mcp.json
├── mcp/policies/{tool_scopes,risk_classes,approval_rules}.json
├── mcp/adapters/{filesystem,git,browser}_adapter.md
├── runtime/*/*.t27            # dispatcher, budget guard, approval middleware
├── tests/*.t27                # 7 test specs
├── tools/*.t27 + tools/README.md
└── specs/README.md            # pointer to canonical t27 specs
```

## Rules

1. **`.t27` is the only source language of this repo — no `.py` files.** JSON is data
   (registry, schemas, MCP manifests), YAML for CI, Markdown for docs.
2. Canonical t27 specs live in `t27/specs/agents/<role>.t27` (upstream
   `Trinity-S-AI-DNA/t27`). The harness is an executory layer: it references the
   canonical paths and never holds a second source of truth.
3. Evaluate every t27 spec with `t27c test-report` (from a clean checkout):
   - `t27c test-report tests/*.t27`  → 7 tests (capacity, letter alignment, least privilege,
     allowlist, approval flow, cross-house guard, budget limits)
   - `t27c test-report tools/*.t27`  → 4 tools (search contract, registry validation,
     index generation, MCP policy check)
   Exit codes: **0 = all pass**, 1 = a test failed, 2 = BLOCKED (does not compile).
4. JSON data must validate against `registry/schema/*.schema.json`. Fail-closed:
   no wildcards in grants, `default_deny: true`, `wildcard_forbidden: true`.
5. MCP policy surface: `mcp/policies/{tool_scopes,risk_classes,approval_rules}.json`
   drive `tools_check_mcp_policy.t27`; the 6 server manifests must be fail-closed.
6. Regenerate the discovery indexes after any registry edit:
   `t27c test-report tools/tools_generate_indexes.t27` (asserts 999/27/972/4455/36).

## Verification (one command, Node.js only — no Python)

```bash
cd t27-agents-harness
t27c test-report --all --specs-dir tests        # 7 test specs (capacity, letter alignment, least privilege, allowlist, approval flow, cross-house guard, budget limits)
t27c test-report --all --specs-dir tools        # 4 tool specs (MCP policy, index generation, search agents, registry validation)
# all must exit 0
```

JSON sanity (node, stdlib only):

```bash
node -e '
const fs=require("fs"),path=require("path");
const files=[];const walk=d=>fs.readdirSync(d).forEach(f=>{const p=path.join(d,f);
if(fs.statSync(p).isDirectory())walk(p);else if(f.endsWith(".json"))files.push(p)});
walk(".");let errs=0;
for(const f of files){try{fs.readFileSync(f,"utf8");}catch(e){errs++;console.log("parse:",f,e.message);}}
console.log("parsed:",files.length,"| errors:",errs);
'
```

Registry counts (node, stdlib only):

```bash
node -e '
const fs=require("fs"),path=require("path")
const a=JSON.parse(fs.readFileSync("registry/registry.json","utf8"))
const h=Object.create(null);for(const f of fs.readdirSync("registry/houses"))
  if(f.endsWith(".agents.json"))h[f.replace(".agents.json","")]=JSON.parse(fs.readFileSync(path.join("registry/houses",f),"utf8")).length
const core=JSON.parse(fs.readFileSync("registry/core/core_agents.json","utf8")).length
const sub=JSON.parse(fs.readFileSync("registry/subagents/subagents.json","utf8")).length
console.log("registry=",a.length,"| core=",core,"| sub=",sub)
console.log("houses=",Object.keys(h).length,"| per house=",Object.values(h).every(v=>v===37)?"37 each":h)
'
```

## Adding an agent

1. Edit the canonical spec in `t27/specs/agents/<role>.t27`.
2. Regenerate the registry (the generator lives in `~/.hermes/cache/scratch`, NOT in the repo).
3. Re-run the tests and the 6-index generator; CI gates cover it.

## GitHub CI

- `registry-validation.yml` — gate on `registry/`, `tests/`, `tools/`, `registry/schema/`.
- `mcp-policy-tests.yml` — gate on `mcp/`, asserting fail-closed policies and no `.py` files.

## Git Operations

When starting a fresh `t27-agents-harness` clone or after pulling updates, ensure the repo is connected to GitHub:

```bash
# Initialize git if not already done
git init

# Stage and commit all changes
git add -A
git commit -m "descriptive message"

# If this is a new GitHub repo, create it and push
gh repo create t27-agents-harness --public --source=. --remote=origin
git push -u origin main
```

**Pitfall:** The repo was not initially a git repository — `git init` must be the first step after clone.

**Note:** The user prefers concise responses — no filler, no restating requests, no narrating tool calls.

## Skill safety

- Never commit secrets; `.trinity/` is gitignored. The audit log
  (`.trinity/agent_events.jsonl`) is the single source of truth for tool
  authorization decisions; append-only.
- If a test fails, fix the spec, regenerate, re-run — never hand-edit generated JSON.
- The router guarantees exactly one writer; never mix work in the main checkout.

---
## Device and multi-device synchronization

This repo is designed for use across multiple devices. Key policies:

- **Two device types**: This work is split between a macOS desktop (Hermes desktop) and a Linux VPS (`givel-vps` at `130.17.9.230`). ORCA runtime operates on the Mac; the VPS is used for git/registry operations via SSH. **Do not assume ORCA is available on the VPS at `127.0.0.1`** — that address is always local to the connecting machine.

- **Evidence append-only**: All evidence files in `evidence/` must be append-only. New run records are added as new files (e.g., `model_route_selected-20261127T201935.json`, `paid-guard-probe-20261127T204900.json`). Never overwrite existing evidence files. Each record includes `evidence_hash_sha256_of_route_event` for verification.

- **Relative paths**: All repository paths must be relative to `T27_HARNESS_ROOT` (or the clone root). Absolute `/Users/playra/...` paths do not work on other devices. The `TOOLCHAIN` file pins `t27c 0.5.2`; the `sync_policy.t27` enforces path rules.

- **Toolchain pinning**: Create a `TOOLCHAIN` file in the repo root with the `t27c` version (e.g., `t27c 0.5.2`). Regenerate or verify before each CI run.

- **Skills in repo**: Copy skills from `~/.hermes/skills/` into the repo's `skills/` directory (via `cp -r`). Do not rely on `~/.hermes/skills/` being present on every device — the repo is the single source of truth for skill definitions.
