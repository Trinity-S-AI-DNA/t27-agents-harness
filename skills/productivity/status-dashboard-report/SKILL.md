---
name: status-dashboard-report
description: "Use when reporting status: one dashboard per iteration."
version: 1.0.0
author: Coder T27
license: Apache-2.0
metadata:
  hermes:
    tags: [t27, reporting, status, evidence, dashboard]
---

# status_dashboard_report

## When to Use

An iteration ends, or the owner asks where something stands. Use it for the item comment and the chat report, so every status has the same shape and can be skimmed.

## Rules

- One dashboard per iteration, in the order's own report fields (NEXT REPORT block) - never a free-form essay when the order named its fields.
- Every status line names its evidence: artifact path + sha256, test output verbatim + exit code, commands + working directory. A status without a pointer to an artifact is an opinion.
- Lead with what changed or what you need; blockers and the next step come last and short.
- Decision points are marked, not buried: after M0, after M3, and before any push, PR or deploy, say plainly that the owner's signal is the gate.
- Keep the long report on the item (file attached), and the chat version to the few lines the owner needs to decide.

## Lessons

- "6/6 pass, 0 FAIL, 1 invariant proved, 0 vacuous, exit 0" is a status; "tests pass" is not.
- Write the report file first, then the comment with --text-file, so the comment and the evidence cannot drift apart.
