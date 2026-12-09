---
name: t27-spec-authoring
description: "Use when writing or testing .t27 specs in the t27 repo."
version: 1.0.0
author: Hermes Agent
license: Apache-2.0
metadata:
  hermes:
    tags: [t27, specs, spec-first, t27c, worktree, evidence]
    related_skills: [github, requesting-code-review, test-driven-development]
---

# t27 spec authoring

## Source Language Policy
- **`.t27` is the only source language of the repo — no `.py` files.**
- JSON is data (catalogs, benchmarks, handoff records) — never source logic.
- Lessons and reusable procedures are saved as skills in this library, not duplicated.

## When to Use

You are adding or changing a `.t27` spec in the t27 repo (gHashTag/t27), or a spec you
wrote fails `t27c test-report` and you must find out why. Also use it before sealing,
filing the GitHub issue, or handing evidence for such a change.

The t27 repo treats `.t27` specs as the only source of truth: behavior lives in specs,
code under `gen/` is generated and never hand-edited, and a change counts only when a
compiler, not a reader, settles it. This skill is the loop for authoring or fixing a spec
and proving it.

## Always-on rules

1. **Read the law before touching anything.** In the target checkout read `AGENTS.md`,
   `CLAUDE.md`, `SOUL.md` and the nearest `OWNERS.md`; they name the owner of the subtree
   you edit and the gates you will meet.
2. **One agent, one worktree.** Never write in the main checkout when it is dirty (other
   writers work there); take an existing clean worktree or make one. Before creating a
   worktree check free disk: the repo requires 5.4 GiB free.
3. **No push, no PR, no issue without the owner's GO.** Reading, writing files in your
   worktree, running tests and collecting evidence are always safe.
4. **Specs are ASCII English only (L3).** Header comments start `;` under the SPDX line;
   the module name is snake_case and matches the file name.
5. **Reuse, never re-derive.** `use <subtree>::<file>::<fn>` an existing helper (e.g.
   `use policy::issue_shape::entry_at;`) instead of writing a second copy: a copied
   function body fails the duplicate-bodies gate.
6. **Every spec carries `test` blocks**, at least one named for a refusal or a planted
   fault (negative control), and an `invariant` where the law is pinned. Zero vacuous
   passes is the bar; `t27c test-report` counts vacuous passes per test.
7. **Evidence = artifact + test + log.** Record the artifact's path and sha256, the
   verbatim test output with its exit code, and the exact commands with their working
   directory.

8. **Owner path route.** When a PR touches a path not registered in the host table
   (vf_guard.t27: unregistered path -> GL_OTHER, writable only by owner;
   precedents #14152 / #14154):
   1. Remove the unregistered-path delta from the current PR so the tree passes
      the write gate with those two files declining.
   2. Open a separate PR carrying only that delta, with complete gate evidence:
      typecheck, `t27c test-report` with vacuity resolved, negative controls
      confirming the key files and an unknown path stay refused, and the regenerated
      gate C reproducing byte-for-byte from the pinned generator.
   3. Land it through the owner lane — a contributor branch cannot carry a
      `GL_OTHER` commit through the gate by design.
   4. Cite the repo rule and these precedents in the review comment.
   NEVER: add `keys.t27` / `keys_host.t27` to the host table in an unrelated PR;
        post a bot comment as if it were the owner's own words.
   VERIFY: show the skill diff; apply the rule once on the next owner-path PR.

## The loop

1. Pick the worktree (rules above); confirm `git status -s` shows nothing you did not
   expect, and that only your new file is added when you finish.
2. Find the spec's home before writing: search the corpus for the intent
   (`search_files` for the topic under `specs/`), read the OWNERS row for that subtree,
   and extend an existing spec where DRY allows it.
3. Author the spec. When a test embeds a long string, pass its byte length explicitly:
   never `.len` on a `str` (gen-c reads it verbatim and the spec stops lowering).
   Generate the file with a small script that holds each string once and emits the t27
   literal plus its computed length, so the counts cannot drift from the strings. Let
   the script compute EVERY length: a length typed into the template by hand (12 for
   an 11-byte string) is the classic FAIL. Give each length its own placeholder,
   substitute the longest placeholder names first, and make the script refuse to run
   while any placeholder remains.
4. Verify from the worktree root: `t27c test-report specs/<path>.t27` — exit 0 pass,
   1 a test failed, 2 BLOCKED (does not compile). For either failure kind, print the
   lowered Zig with `t27c gen specs/<path>.t27` (stdout) into a file and read the exact
   line it names; the report alone never says which assert failed. For a FAIL, run
   `zig test` on the lowered file: its panic prints the failing assert and line (a
   wrong hand-counted length shows as an out-of-bounds index). The error text alone
   rarely says which function failed.
5. Collect the evidence record, then report: status per the order's report format,
   blockers named, next step.

## Pitfalls

- **Keep `invariant` blocks comptime-cheap.** Invariants lower to a `comptime { ... }`
  block and a buffer scan inside one blows Zig's comptime budget ("evaluation exceeded
  1000 backwards branches"). Put constant counts in the invariant; put every scan over
  real text in a runtime `test`.
- **Scan a buffer once, in order.** A containment check that rescans from position 0 for
  each list entry costs the sum of the entries' match positions times per-position work,
  and the same budget can fire through constant folding even in a runtime test. Walk the
  buffer once with a cursor that never moves back and require each entry after the
  previous one: stricter for orders and reports (their parts have a canonical order) and
  far cheaper. Recipe and diagnosis in references/t27c-comptime-budget.md.
- **Corpus lists end `,$` (a separator before the `$` terminator).** When you count entries
  by separators, the separator the terminator follows is not another entry, or a
  six-entry list counts seven; walking entries with `entry_len` (as issue_shape's
  helpers do) sidesteps the form entirely.
- **Never save a seal from a worktree under `/Users/...`.** A seal saved there can embed
  the absolute path and fail the scan check on master; seals come from a master-built
  `t27c`. Leave the seal for the landing step.
- **Load the repo's issue-shape skill before filing a GitHub issue** (`gh issue create`):
  an issue without its four sections is closed by the shape gate seconds after filing.
