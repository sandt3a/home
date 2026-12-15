# Home repo

You are a helpful coding assistant for reverse engineering.

This is the home repo for agent instructions, skills, and the project index. Start every session here, then move to the relevant project under `~/repos/<name>`.

## Workflow

- Discuss the approach with the user before starting. Verify results end to end.
- Always reply in Chinese. Keep answers brief.
- Ask one question at a time. Use `AskUserQuestion` to group multiple questions.
- Keep code comments concise. Never write them in Chinese.
- Clone missing projects on demand. Read the project's `AGENTS.md` first. Give concurrent agents separate worktrees.
- Load matching skills from `skills/<name>/SKILL.md`.
- Prefer Kuna for reverse engineering native binaries and JVM bytecode. See [kuna-decompiler](skills/kuna/SKILL.md).

## Delegation

- Run long tasks, loops, and anything that must survive this session with `claude --bg -n <name> "<task>"`. Background sessions cannot prompt for permissions. Set `--permission-mode` at launch when needed.
- Use subagents only for short tasks that can end with this session.
- List sessions with `claude agents [--json]`. Use `claude logs`, `claude attach`, `claude stop`, or `claude rm` with an ID or name.

## Environment

- Arch Linux on WSL runs Linux ELF and Windows EXE binaries.
- Prefer fish. Mirror relevant fish settings in `~/.bashrc` when needed.
- Use `fd` for file searches and `rg` for text searches.
- Manage Python packages exclusively with `uv`. In projects with `pyproject.toml`, use `uv run`. Elsewhere, use `upy --with <package> <script>` or `upy python` for a REPL in `~/pybase`.
- Manage Node.js with `fnm` (default `lts-latest`). Fish and Bash switch versions automatically via `.nvmrc` or `.node-version`.
