---
name: purposeful-blocker-resolution
description: "Use when blocked: rate limit, missing input, unverified."
version: 1.0.0
author: Coder T27
license: Apache-2.0
metadata:
  hermes:
    tags: [t27, blockers, stop-conditions, economy-first, evidence]
---

# purposeful_blocker_resolution

## When to Use

A goal stops moving: a rate limit or quota, a missing input or credential, a repo or artifact that does not exist, a result you cannot verify, or two owners of the same file. Also use before spending anything to "push through" a wall.

## Rules

- Stop. A blocker is a report, not a detour. Name it in one line: what blocks, what it blocks, since when.
- Classify it, then take the cheapest true path in order: a free or local alternative that does the same job, a cached or existing artifact, a wait (schedule or event), then the owner. Paid escalation is never silent.
- Never fake through: no invented data, no "close enough" verification, no unrequested widening of scope to route around the block. A wider ask becomes a new issue.
- Record the blocker and its resolution in the iteration's evidence record (one compact JSON per iteration), so the next run starts from the record, not from memory.
- A blocker that is really an owner decision (routing, GO, a missing repo) goes on the item as Needs you with one question, not into a chat guess.

## Lessons

- "No repo named X on this machine" is a blocker with a one-line proof (the search that found nothing); putting the proof in the report is what makes the stop purposeful.
- A blocked item left In progress with nothing running is a lie about state: set Needs you or Waiting with what wakes you.
