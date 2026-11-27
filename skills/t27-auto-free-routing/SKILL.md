---
name: t27-auto-free-routing
description: "AUTO FREE model routing + MoE dispatch for the T27 harness."
version: 1.0.0
author: Coder T27
license: Apache-2.0
platforms: [macos]
metadata:
  hermes:
    tags: [t27, moe, auto-free, model routing, cost, privacy, dispatch, 999]
---

# t27-auto-free-routing — AUTO FREE model routing + MoE dispatch

## When to Use

Load when: adding model routing to a T27 harness, adding free/local model support,
adding MoE expert dispatch, or preventing silent paid-model usage.

## Always-on rules

1. **Source language policy — `.t27` only.**
   - **`.t27` is the ONLY source language of the repo — NO `.py` files, NO Python whatsoever.**
   - JSON is data (catalog, benchmarks), YAML for CI, Markdown for docs.
   - Lessons and reusable procedures are saved as skills in this library, not duplicated.
   - User preference (2026-11-27): "Python is forbidden" — do not generate, run, or reference any Python in the T27 workflow.
2. **AUTO FREE decision flow** (in order):
   ```text
   TASK RECEIVED
     -> CLASSIFY intent, risk, privacy, budget
     -> SELECT house + core agent
     -> SELECT MoE experts by capability
     -> SELECT model tier:
         local    -> use local
         free     -> use free
         cached   -> reuse verified cache
         open_weights -> fallback
         paid_api -> ONLY on owner approval (max_auto_paid_calls = 0)
   ```
3. **No silent degrade**: if the free tier cannot pass verification, escalate — never
   degrade silently to a lower-cost model.
4. **Paid calls require owner approval**: `MAX_AUTO_PAID_CALLS = 0`,
   `PAID_CALL_REQUIRES_OWNER_APPROVAL = true`.
   - Prove the guard structurally before trusting behavioral probes: `strings` the
     running binary for paid model ids (zero expected), check the source constant
     (`PAID_ENABLED = false`) and config counters (`paid_calls_made: 0`).
     Under load a behavioral probe may hang — run a CONTROL probe with a known-good
     model in the same window; identical hang = saturation, not guard behavior.
     Report `PROVEN_STRUCTURAL` and `clean_HTTP_rejection` as SEPARATE verdicts —
     never merge a hang into a pass.
7. **Config-only change is never COMPLETE.** Registration in a config file plus a
   valid manifest proves nothing at runtime. The verdict ladder is:
   config written → process reloaded → profile visible in UI → real request routed
   → route-event evidence file (JSON, with sha256). Say
   `REGISTERED_NOT_RUNTIME_VERIFIED` until every rung is climbed; the owner rejects
   premature COMPLETE claims and blocks the loop until evidence exists.
5. **MoE dispatch**: select experts by capability, not one universal agent. Every expert
   must have explicit capability and tool scope.
6. **Privacy**: `DEFAULT_PRIVACY_TIER = local_first`.
   Sensitive tasks (personal data, credentials, secrets, PHI, financial data) use
   local model only — no external transmission without explicit policy and approval.

## MoE invariants

```text
expert.tool_scope    <= dispatcher.tool_scope
expert.data_scope    <= task.data_scope
expert.budget        <= task.budget
expert.privacy_class >= task.privacy_class
```

Forbidden:
- wildcard tool grants
- privilege escalation through delegation
- paid model auto-call
- cross-house identity spoofing
- unbounded expert fan-out

## Agent registry fields (models/routing/moe_router.t27)

```json
{
  "model_preferences": {
    "auto_free": true,
    "preferred_tiers": ["local", "free", "cached"],
    "max_context_tokens": 16000,
    "quality_floor": "verified",
    "privacy_class": "local_first"
  },
  "moe_role": {
    "expertise": ["build_planning", "delegation"],
    "can_lead": true,
    "can_review": false,
    "max_parallel_experts": 4
  }
}
```

## Model catalog (models/catalog/)

- `free_models.json` — free (no-cost) models, public/open-weight
- `local_models.json` — local/host offline models
- `paid_models.json` — paid APIs, `requires_owner_approval: true`

Each entry: model_id, provider, tier, size_bytes, context_tokens, pricing, capabilities,
privacy, verified, requires_owner_approval.

## Benchmarks (models/benchmarks/)

- `task_quality.json` — per-capability quality thresholds
- `latency.json` — expected latency per tier
- `cost.json` — cost budget per task tier

## Tests (models/tests/)

- `auto_free_selection.t27` — default tier is local or free; paid requires approval
- `moe_expert_match.t27` — every expert has required capability; count <= limit
- `paid_call_approval.t27` — no paid call without owner approval
- `privacy_local_first.t27` — sensitive task uses local model only

## Verification

```bash
t27c test-report models/tests/*.t27
node -e \"... no .py files, no wildcard grants, paid blocked without approval, registry 999/27/972 ...\
```

Runtime surfacing and probe discipline (DSH patch-layer editing, port-probe
pitfalls, structural paid-guard proof, evidence files):
see `references/runtime-verification.md`.