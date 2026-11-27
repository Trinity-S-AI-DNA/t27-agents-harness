---
name: t27-coder-loop
description: "Run T27 coder goals: worktree, spec, test, evidence, report."
version: 1.0.0
author: Coder T27
license: Apache-2.0
metadata:
  hermes:
    tags: [t27, orca, worktree, evidence, specs]
---

# T27 coder /goal loop (Orca side)

## Source Language Policy
- **`.t27` is the only source language of the repo — no `.py` files.**
- JSON is data (catalogs, benchmarks, handoff records) — never source logic.
- Lessons and reusable procedures are saved as skills in this library, not duplicated
  across sessions.

## When to Use

You are running a T27 coder /goal cycle in Orca: picking the worktree, authoring or fixing a .t27 spec, running its tests, or handing the run's evidence to T27 Lagger. For the repo-side spec law itself, load `t27-spec-authoring` first.

The repo-side law and the spec-authoring traps live in the shared skill `t27-spec-authoring` (load it first for any .t27 work). This skill is the Orca-side loop around it.

## The loop

1. Take a clean worktree before writing: never write in the main checkout when `git status` shows other writers' changes. One agent = one worktree. Check free disk first with `df -h .` (the repo law requires 5.4 GiB free before a new worktree; 5.5 GiB total is not enough headroom).
2. Author the spec (see `t27-spec-authoring`), then `t27c test-report specs/<path>.t27` from the worktree root: exit 0 pass, 1 a test failed, 2 BLOCKED (does not compile).
3. Collect the evidence record and hand it to T27 Lagger (the evidence channel): `orca orchestration send --to bot:<lagger-uuid> --type handoff|status --subject ... --body-file ...`. Every record has four parts: artifact path + sha256, test-report output verbatim + exit code, exact commands + working directory, and proven / not-proven one line each. Lagger independently re-verifies (re-runs the tests, re-shasums) and files its own record.
4. Report in the order's format on the item (`orca bot item comment <n> --text-file ...`), one item per deliverable.
5. Nothing pushes, files a GitHub issue, or seals without the owner's GO.

## Lessons

- Generate specs that embed test strings with a small script that holds each string once and emits the t27 literal plus its exact byte length; never `.len` on a `str` (gen-c reads it verbatim). Keep the generator with the evidence (your bot home's `evidence/` dir), not in `~/.hermes/cache/scratch`: scratch is pruned after a day idle and the generator is the spec's reproducibility.
- Keep `invariant` blocks comptime-cheap: they lower to a `comptime { ... }` block and a scan over real text blows Zig's 1000-backwards-branch budget. Constant counts in the invariant; scans in runtime tests; walk a buffer once with a cursor that never moves back.
- When a spec is BLOCKED, print the lowered Zig with `t27c gen specs/<path>.t27` and read the exact line the error names; the error text alone rarely says which function failed.
- Never save a seal from a worktree under `/Users/...`: the absolute path can get embedded and fail the scan check on master. Seals wait for a master-built `t27c`.
- Load the repo's `.claude/skills/issue-shape/SKILL.md` before any `gh issue create`: an issue without its four sections is closed seconds after filing.
- `orca orchestration send` splits bot names with spaces ("T27 Lagger" becomes an unknown subcommand) - address bots by uuid (`bot:9110d7d4-...`). `--file` only works with `--item <n>` when that item belongs to the target bot.
- Pass multiline bodies with `--body-file`, never a heredoc.
- Repair a failing test-report before starting the next order: a FAIL left in the worktree is unfinished work the next cycle trips over, and evidence already handed to Lagger becomes wrong. Fix or revert first, then move on.
