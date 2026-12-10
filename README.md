# Agent setup

Public snapshot of my global `AGENTS.md` and coding agent skills.

## Contents

- `AGENTS.md`: global instructions for coding agents, with private account details removed.
- `skills/agents/`: shared skills from `~/.agents/skills/`.
- `skills/claude/`: Claude-specific skills.
- `skills/codex/`: Codex-specific skills.
- `skills/skill-lock.json`: upstream sources for installed third-party skills.

## Install

Copy the global instruction file and skills into your home directory:

```sh
cp AGENTS.md ~/AGENTS.md
rsync -a skills/agents/ ~/.agents/skills/
```
