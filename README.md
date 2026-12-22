# relay

A Claude Code plugin that hands work between sessions, and runs each task on the cheapest model that can do it.

Long sessions get expensive, and a lot of work does not need Opus. Relay keeps the project's state in a few short files, so a fresh session can continue without rereading everything. Its plans tag every task with the model it needs.

## Install

```
claude plugin marketplace add martinledl/claude-relay
claude plugin install relay@martinledl
```

Then, in any new or existing project, run `/relay:setup`.

## Commands

| Command | What it does |
|---|---|
| `/relay:setup` | Adds relay to a project. Reuses the status, log and plan files you have, and never overwrites them. |
| `/relay:plan <goal>` | Splits a goal into tasks tagged `[opus]`, `[sonnet]` or `[haiku]`, groups them into batches, and asks for your approval. |
| `/relay:pickup` | Starts a session from a short digest, checks that your model fits the next batch, and works through it. |
| `/relay:delegate` | Runs the approved plan hands-off. Each task goes to a subagent on its tagged model, and the result is checked before the next one starts. |
| `/relay:handoff` | Updates the status and log, ticks finished tasks, and tells you which model to use next. |

## Pickup or delegate?

**Pickup** runs one batch per session, and you switch with `/model` in between. The session keeps its whole context, which suits debugging and tangled work.

**Delegate** needs no switching, but every subagent starts with no memory and needs a full brief. It suits plans made of small, clearly described tasks. The session you run it from checks the work, so use Sonnet or Opus there.

A plugin cannot change the model of your main session, which is why both exist.

## How a model is chosen

The question is who would catch a mistake:

- **Haiku:** mechanical work with an instant check.
- **Sonnet:** a clear spec, plus a test or build that would catch a mistake.
- **Opus:** judgement that no test would catch.

In a delegated run, a task that fails twice moves up one model.

## What it adds to your project

- `.relay`: settings (file locations, and whether to commit after each task)
- `docs/STATUS.md`, `docs/LOG.md` and `docs/plans/`, unless you already have equivalents
- a short marked block in `CLAUDE.md`, where you can add your own rules for when Claude must stop and ask

Relay tells Claude to stop and ask before pushing, publishing, spending money or deleting your files. These are instructions, not a sandbox; your Claude Code permission settings still apply.

To remove it from a project, delete `.relay` and the block in `CLAUDE.md`.

## Development

```
sh tests/test.sh
claude --plugin-dir .
```

MIT license.
