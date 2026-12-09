---
name: vps-delegation-only
description: "Use when work needs the VPS or remote execution."
version: 1.0.0
author: Coder T27
license: Apache-2.0
metadata:
  hermes:
    tags: [t27, vps, delegation, economy-first, evidence]
---

# vps_delegation_only

## When to Use

A goal needs a build server, a remote runtime or a host that is not this Mac: a mach-O cross build, a service that must listen on the VPS, or a job the local machine cannot run. Also use when you are tempted to "just try it locally" as a fallback.

## Rules

- VPS work runs on the VPS, through the established lane (the lad-* VPS hosts the t27os swaps use); this Mac links and verifies. Do not silently downgrade to local when the VPS lane fails.
- Economy routing first (free model -> local tool -> cache -> existing artifact -> wait -> owner). A VPS call that a local cache can answer is waste.
- The remote run's own output is part of the evidence: record the command, the host, the return code and the artifact it produced, then verify the artifact locally (sha256, file type, test). A remote claim without a local check is not verified.
- If the VPS is unreachable, stop and report (stop condition); do not improvise a substitute that changes what the goal meant.
- No secret crosses the wire for this work; if a lane needs a credential the owner has not handed for this purpose, stop and ask.

## Lessons

- The t27os ladder swaps show the pattern in practice: build via VPS (t27b --macho), link on the Mac with the right stack size, then smoke and record swap by swap with the sha256 and the rollback name.
- "The VPS said rc=0" is a log line, not evidence; the local hash and the smoke result are the evidence.
