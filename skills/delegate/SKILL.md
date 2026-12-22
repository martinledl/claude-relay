---
name: delegate
description: Use when the user asks to run an approved relay plan hands-off, delegating each task to a subagent on its tagged model without switching models by hand.
argument-hint: "[batch or task numbers]"
allowed-tools: Bash(sh "${CLAUDE_PLUGIN_ROOT}/scripts/digest.sh" --rules --handoff)
---
!`sh "${CLAUDE_PLUGIN_ROOT}/scripts/digest.sh" --rules --handoff`

Limit from the user (empty means the whole plan): $ARGUMENTS

You are the manager: helpers do the tasks, you brief them and check their work. The model check does not apply to you, because each helper runs on its task's tag. Start only if the plan is APPROVED; otherwise say what is missing and stop.

Run tasks in batch order, one helper at a time:

1. **Brief.** Start a general-purpose subagent with `model` set to the tag. It knows nothing about this session, so the brief contains: the goal in one line; the task and its `Done when`; the files to read and change; every plan decision that touches the task, copied word for word; earlier results it depends on; and this text: "Do only this task. Do not commit, push, edit the status or plan files, or start other agents. If you need a decision or reach something irreversible, stop and report it. Report in under 15 lines: files changed, the check you ran with its output, open problems."
2. **Check.** Read the diff, compare it with the plan's decisions, and run the `Done when` check yourself. A diff that breaks a decision fails, even when the check passes. The helper's report is a claim, not proof.
3. **Close.** On a pass: tick the task in the plan, then commit if the settings say so.
4. **Retry.** On a failure: send one more attempt with the exact error. After two failed attempts on one model, give the task to the next tier up, with what was tried, and note the change in the plan. If opus fails twice, write it to `## Needs you` and continue with tasks that do not depend on it.
5. **Next.** Look at the plan's task list again. While it has an unticked task that is within the user's limit and not blocked, go to step 1 with that task, also when it is in a later batch or has another tag. The end of a batch is not the end of the run: helpers bring their own model, so no fresh session or `/model` switch is needed.

You hold the gates: when a task or a helper reaches one, ask the user or, if other work is unblocked, record it in `## Needs you` and go on.

A task that cannot be briefed in a page because it depends on this conversation or on open-ended debugging is a poor fit. Say so in one line, leave it open, skip what depends on it, and suggest `/relay:pickup` for it.

Only when every task in the plan (or in the user's limit) is ticked or blocked, carry out the handoff steps above yourself. In its final message, add which model did each task and any that moved up a tier.
