---
name: pickup
description: Use when the user asks to pick up, resume or continue project work from the last relay handoff in a fresh session.
allowed-tools: Bash(sh "${CLAUDE_PLUGIN_ROOT}/scripts/digest.sh" --rules --handoff)
---
!`sh "${CLAUDE_PLUGIN_ROOT}/scripts/digest.sh" --rules --handoff`

Continue the project from the digest above. It is enough to start: open other documents only when a task needs them, and leave the log alone unless you need to know why something happened.

1. Relay not set up: say so and stop. No plan: follow STATUS `## Next actions`. Plan still DRAFT: ask the user to approve it, and stop.
2. Do the model check against the next batch.
3. If you are opus tier and `## Needs Opus` has items, decide those first, record them in the plan under `## Decisions`, and remove the lines.
4. Say in two lines at most which batch and task you start.
5. Work through the batch. For each task: read its `### Task N` brief in the plan if it has one, do it within the plan's decisions, run its `Done when` check, tick it in the plan only if the check passed, then commit if the settings say so.
6. A small, self-contained job for a cheaper tier (a lookup, a long check to summarise) may go to a subagent with that `model`. Check its result yourself.
7. Two failed fixes of the same problem: stop retrying. Below opus, write it to `## Needs Opus` and go on with unblocked work. On opus, write it to `## Needs you`.
8. When the batch is done, or context runs low, carry out the handoff steps above yourself.
