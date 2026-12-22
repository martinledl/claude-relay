# relay: design

Approved 2026-12-22.

**Why:** starting a fresh session should be cheap, and a task should not run on Opus when Sonnet or Haiku can do it. The workflow grew inside one project; this makes it reusable and shareable.

**Goals:** works in new and existing projects; state lives in plain files in the repo; one install for everyone.
**Non-goals:** switching the main session's model (plugins cannot), parallel helpers, replacing an issue tracker.
**Failure would be:** overwriting a user's docs, acting past a gate, or costing more context than it saves.

## Approaches
1. Manual: one session per batch, the user runs `/model` between them. Keeps context; the user does the switching.
2. Automatic: one session sends each task to a subagent on the tagged model. No switching; every helper starts cold.
3. **Both (chosen):** manual by default, `/relay:delegate` for hands-off runs.

## Parts
- `scripts/setup.sh`: creates missing files only, writes `.relay`, appends one marked block to `CLAUDE.md`.
- `scripts/digest.sh`: read-only. Prints status, open tasks and the next batch; `--rules` and `--handoff` add the files of that name in `references/`. Always exits 0 so skill loading never breaks.
- `references/rules.md`: tiers, model check, gates, commits. Single source for all skills.
- `references/handoff.md`: the handoff steps. `pickup` and `delegate` load them up front, because a skill's `allowed-tools` lasts one turn and a background helper starts a new one, so calling the handoff skill later would prompt.
- `skills/`: `setup`, `plan`, `pickup`, `delegate`, `handoff`.
- `.relay`: `key=value` settings, parsed as text and never executed. Paths must stay inside the project.

## Build order
Scripts with `tests/test.sh`, then skills, then README and manifests, then end-to-end runs on a new and an existing scratch project.
