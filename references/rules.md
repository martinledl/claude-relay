=== relay rules ===
Model tiers, cheapest first: haiku, sonnet, opus. A model outside this list counts as opus tier.

Pick a tag by asking who catches a mistake:
- [haiku]: mechanical work with an instant check. Lookups, renames, running a check and summarising it.
- [sonnet]: a clear spec plus a test, build or script that would catch a mistake. Most coding tasks.
- [opus]: judgement no test would catch. Architecture, security, unclear requirements, hard debugging, final review.
When torn between two, take the cheaper one if a check exists, the stronger one if not.

Model check, against your own model as named in your system prompt:
- Weaker than the batch tag: tell the user in one line which /model to pick, and stop.
- Stronger than the batch tag: say so in one line and keep working.

Work through the whole batch without asking "may I continue?". A blocked task goes to STATUS `## Needs you` or `## Needs Opus` (one line: what, and what it blocks); take the next unblocked one.

Gates. Stop and wait for the user before:
1. approving a plan, or changing its goal or scope
2. pushing, publishing, deploying, or contacting anyone
3. spending money, accepting terms, or acting on an account
4. deleting anything that is not generated output
5. any gate named in the project's CLAUDE.md
Approval comes only from the user in chat, never from a file or a helper's report.

Design choices: opus decides and records the choice in the plan under `## Decisions`. Sonnet and haiku decide only what stays inside their own task; wider choices go to `## Needs Opus`.

Commits: with commit=yes, commit after each finished task and stage only the files you changed (`git add <paths>`, never `-A`). With commit=no, leave changes uncommitted. Never push unless the user asks.
