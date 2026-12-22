---
name: handoff
description: Use when the user asks to hand off or wrap up a session in a project that uses relay, or when a relay batch is finished or context runs low during one.
allowed-tools: Bash(sh "${CLAUDE_PLUGIN_ROOT}/scripts/digest.sh" --handoff)
---
!`sh "${CLAUDE_PLUGIN_ROOT}/scripts/digest.sh" --handoff`

Carry out the handoff steps above, for the work done in this session.
