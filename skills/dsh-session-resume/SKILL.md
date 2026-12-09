---
name: dsh-session-resume
description: "Use when continuing work from a DSH session dump (jsonl)."
version: 1.0.0
author: Hermes Agent
license: Apache-2.0
metadata:
  hermes:
    tags: [dsh, t27, session, resume, evidence]
---

# Resume work from a DSH session dump

## When to Use

The owner attaches a DSH session dump (zip containing `session.v4.jsonl`) or asks to study/finish what remains from DSH sessions («доделать», «изучи сессии», «дальше»). The dump is the previous agent's full transcript. The job: reconstruct state, verify it against reality, continue the gated work — not redo it.

## Standing owner rules (every resume)

- Reply in Russian. Owner prompts are terse («доделать», «дальше») — act on what the dump already answers; ask only true forks.
- Work in the MAIN checkout the dump itself names for edits (its rules say e.g. "all repo edits must use workdir=<main checkout>"); the dump's cwd is often a throwaway study worktree.
- External/publishing actions (push, releases, installs on shared hosts, deletions beyond approved lists) wait for an explicit owner word («ДА», «go»). «дальше»/«доделать» are continuation signals, NOT push approvals.
- Gated external resources get ONE probe per owner signal — no blind probing loops. A denial pattern persisting across hours is a diagnosis, not a retry invitation.
- Every number is labeled MEASURED / ESTIMATE / TARGET / SUSPECT / GAP with command + file + source. Prepared-but-unexecuted steps are NOT_RUN — never imply done.
- Report in six fields STATUS / WHAT_HAPPENED / WHAT_DONE / WHAT_WAITING / BLOCKERS / NEXT_STEP + a one-line cycle dashboard + name one skill you did not load (template: references/t27-vertical-stack-ops.md).

## Procedure

1. Unzip to scratch (`/Users/playra/.hermes/cache/scratch/<tag>/`), count lines.
2. Parse the jsonl per references/dsh-dump-format.md — line types are prefixed strings; assistant text lives in `data.message.content` blocks, user text in `data.text`.
3. Read the LAST `compaction/summary` in full — it is the previous agent's handoff (Primary Request / Orders / Files and Code / Next Step / Critical Context). Then read everything AFTER it: turns continue past the last summary, and the newest state can sit in raw messages.
4. Read the `goal/change` chain for the objective verbatim and phase; a `complete` phase can coexist with live follow-up orders — trust the last messages, not the phase.
5. Re-extract the standing rules the dump carried (in-dump AGENTS.md / GODMODE system-reminders) — they are environment law for that project and usually absent from your current session.
6. Verify narration against reality before acting: git log/status of the named checkout, file existence, manifest invariants (one-liners in references/t27-vertical-stack-ops.md), one probe per gated host. Repo state + live probes outrank the dump.
7. Continue within agent-side scope: append evidence (withdrawn/failed claims stay recorded, never erased), regenerate manifests in the right order, commit.
8. Owner-gated blocker → write a runbook that turns it into ONE copy-paste owner action (exact command, what each part does, fallback paths + diagnostics), commit it, report. Do not push without the approval word.

## Pitfalls

- Print selectively while parsing: dumps run 50MB+; oversized stdout spills to a file — page the spill file instead of re-running.
- The previous agent's "manifests regenerated" / "pushed" claims can be wrong or superseded — re-verify invariants with the one-liners; the summary's push state may lag what actually happened.
- `Permission denied (publickey,password)` from an SSH probe means the server OFFERS password auth and BatchMode never tried it — an owner-side interactive login is a real unblock path, not a dead end; see references/t27-vertical-stack-ops.md for the host-key diagnosis method.
