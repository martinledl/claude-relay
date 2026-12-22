---
name: plan
description: Use when the user asks for a relay plan, or wants work split into tasks tagged by the cheapest suitable model (opus, sonnet, haiku) and grouped into batches.
argument-hint: <goal>
allowed-tools: Bash(sh "${CLAUDE_PLUGIN_ROOT}/scripts/digest.sh" --rules)
---
!`sh "${CLAUDE_PLUGIN_ROOT}/scripts/digest.sh" --rules`

Goal from the user: $ARGUMENTS

Write a plan that other sessions and models can carry out without this conversation. If relay is not set up, say so and stop. If the goal is empty, ask for it. Planning is opus-tier work: if you are weaker, say so in one line and continue only if the user agrees.

1. Read the code the goal touches. Ask the user only what changes the plan and cannot be found there.
2. Write `<plans>/NN-<topic>.md`, with NN the next free number, in exactly this shape (the digest script parses it):

   ```markdown
   # <Topic>

   Status: DRAFT

   Goal: <what is true when this is done, and why the user wants it>

   ## Decisions
   - <choice>: <reason>

   ## Batches
   1. [opus] task 1: design
   2. [sonnet] tasks 2, 3: build

   ## Tasks
   - [ ] 1. [opus] <title>. Files: `<paths>`. Done when: <command and its result, or what a reader checks>
   - [ ] 2. [sonnet] <title>. Files: `<paths>`. Done when: `<test command>` passes
   - [ ] 3. [sonnet] <title>. Files: `<paths>`. Done when: `<test command>` passes
   ```

3. Tag each task by the rules above. Split a task that mixes tiers: the judgement goes to one task, the mechanical rest to another. An opus task that comes before cheaper ones also writes down what they need to know.
4. Batches run in order, one model each. Switching models costs a fresh start, so merge neighbours with the same tag, and leave a tiny cheap task in a stronger batch when it would otherwise force a switch.
5. Each task stays on one line and has a `Done when` that someone else can check. Put longer briefs under a `### Task N` heading below the list.
6. Show the user the batches and any decision they should check, then ask for approval. On a yes, set `Status: APPROVED` and update STATUS (`## Next actions`, `## Resume with`). Do not start the tasks in the same breath: name the two ways to run it, `/relay:pickup` (with the model for batch 1) or `/relay:delegate`.
