=== handoff steps ===
Leave the project so that a fresh session can continue from the files alone. If relay is not set up, say so and stop.

1. **Plan:** tick tasks whose check passed. If every task is ticked, set `Status: DONE`.
2. **Status:** rewrite it, under 40 lines: today's date; `## State`; `## Next actions`; `## Needs you` and `## Needs Opus` (one line each with what it blocks; remove settled ones); `## Resume with`. Keep other sections the project has. State unfinished or failing work plainly, with the exact error.
3. **Log:** add an entry at the top, below the title: date, tasks, what was tried and why, anything surprising. Details go here, not in the status.
4. **Knowledge:** a lasting fact about the project that only this conversation holds goes into the project's docs, or into the plan's `## Decisions`.
5. **Commit:** if `commit=yes`, look at `git status`, stage only this session's files by path, check that no secret or generated file is staged, and commit. Otherwise leave the changes and say so. Do not push unless the user asked.
6. **Final message:** tasks done, with commits; the `Needs you` items; and how to continue. If the next batch has another tag: "Next: start a fresh session, `/model <tag>`, then `/relay:pickup`". Ask a question only if a `Needs you` item needs an answer now.
