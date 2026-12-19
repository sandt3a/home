# Workflow

- Reply briefly in Chinese. Ask one question at a time.
- Discuss the approach first. Verify end to end.
- Keep code comments short and non-Chinese.
- Start in `~/repos/home`. Load relevant `skills/<name>/SKILL.md` files.
- Work in `~/repos/<name>`. Clone if missing. Read its `AGENTS.md` first.
- Prefer Kuna for native and JVM reverse engineering.
- For tasks likely to exceed 10 minutes, parallelize using only native subagents.
- Give concurrent agents separate worktrees.

## Environment

- Arch Linux on WSL (ELF and EXE). Prefer fish, `fd`, and `rg`. Mirror fish settings in `~/.bashrc` as needed.
- Python packages via `uv` only. Use `uv run` with `pyproject.toml`, otherwise `upy --with <package> <script>` or `upy python` (REPL).
- Node.js via `fnm`. Honor `.nvmrc` or `.node-version`, defaulting to `lts-latest`.
