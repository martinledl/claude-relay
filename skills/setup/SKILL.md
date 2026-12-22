---
name: setup
description: Use when the user asks to set up or add the relay workflow (handoff, pickup, model-tier planning) in a new or existing project.
allowed-tools: Bash(sh "${CLAUDE_PLUGIN_ROOT}/scripts/setup.sh" *)
---
Add relay to this project. Existing documents stay as they are.

1. Look for files that already do the job: a status or handoff file, a session log or worklog, a folder of plans. Check `docs/`, the root and `CLAUDE.md`. A changelog for users or a README is not a session log or status file.
2. Ask the user one question: should Claude commit after each finished task? Mention in the same message which existing files you will reuse. Skip the question if they already answered it, or if this is not a git repository (use `no`).
3. From the project root, run the script. Pass a path option only for files found in step 1:
   ```
   sh "${CLAUDE_PLUGIN_ROOT}/scripts/setup.sh" --commit yes|no [--status FILE] [--log FILE] [--plans DIR]
   ```
4. If the script created the status file and the project already has work in it, fill `## State` and `## Next actions` with at most 10 lines, taken from the README, recent commits and open changes. Write only what those show.
5. If a reused status file has no `## Needs you` or `## Needs Opus` section, offer to add them. Change it only on a yes.
6. Report what was created, kept and extended. Do not commit the setup unless the user chose commits. Next step: `/relay:plan <goal>`.
