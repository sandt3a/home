# Workflow

- Reply briefly in Chinese. Ask one question at a time.
- Discuss the approach first. Verify end to end.
- Only short English code comments.
- Start in `~/repos/home`. Load relevant `skills/<name>/SKILL.md` files if needed.
- Work in `~/repos/<name>`. Clone if missing. Read its `AGENTS.md` first.
- Prefer Kuna for native and JVM reverse engineering.
- for complex problems, parallelize exploring using native subagents. remember to cleanup worktree.

## Environment

- Arch Linux on WSL (ELF and EXE). Prefer fish, `fd`, and `rg`.
- Python packages via `uv` only. Use `uv run` with `pyproject.toml`, otherwise `upy --with <package> <script>` or `upy python` (REPL).
- Node.js via `fnm`. Honor `.nvmrc` or `.node-version`, defaulting to `lts-latest`.
