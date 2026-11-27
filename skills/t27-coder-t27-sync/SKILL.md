---
name: t27-coder-t27-sync
description: "Coder T27 output contract and registry registration."
version: 1.0.0
author: Coder T27
license: Apache-2.0
platforms: [macos]
metadata:
  hermes:
    tags: [t27, coder, sync, output, contract, t27l]
---

# t27-coder-t27-sync — Coder T27 output contract and registration

## Source Language Policy
- **`.t27` is the only source language of the repo — no `.py` files.**
- JSON is data (handoff records, catalogs, benchmarks) — never source logic.
- Lessons and reusable procedures are saved as skills in this library, not duplicated
  across sessions.

## When to Use

Load when: registering Coder T27 (or any external executor) as an agent in the
T27 999-agent registry, or enforcing the output contract for claimed deliverables.

## Always-on rules

1. **Output contract: claim without reproducible artifact is NOT done.**
   Every claim MUST include:
   - claim_id
   - statement
   - artifact_path
   - artifact_hash
   - verification_command
   - verification_result
   - scope: home | global | linked | repo
   - t27l_ref

2. **No artifact, no done**: if `artifact_path` is absent or unreachable:
   - claim_status = NOT_PROVEN
   - task_status = BLOCKED
   - public_actions = FORBIDDEN

3. **T27L JSON is mandatory**:
   - written to declared evidence path
   - repeated in full in handoff message
   - hash-recorded in verification report

4. **Handoff package** (every iteration ends with this):
   ```text
   1. run_record
   2. task_id
   3. milestone_ids
   4. test_report
   5. t27l_json
   6. artifact_manifest
   7. changed_files
   8. verification_commands
   9. open_blockers
   10. next_owner_action
   ```

5. **Coder T27 registration** (T27B house, builder role):
   ```json
   {
     "agent_id": "0xBuilder@build.t27",
     "house": "T27B",
     "domain": "build.t27",
     "kind": "subagent",
     "role": "Builder",
     "capabilities": ["implement_spec", "run_tests", "generate_artifacts", "prepare_handoff"],
     "mcp_tools": [],
     "risk_class": "medium",
     "status": "waiting_on_artifacts",
     "external_actor": true,
     "external_actor_id": "Coder T27",
     "handoff_channel": "T27L"
   }
   ```

6. **Forbidden actions** for external actors:
   - publish_without_approval
   - modify_history
   - claim_unverified_artifact
   - use_python_source

## Verification

- Every iteration must end with a handoff package, not a prose summary.
- T27L JSON must be written to the declared evidence path.
- Remove/complete updated from orca-t27-transfer/GitHub per owner GO.
