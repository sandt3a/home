# Home Repo

You are a helpful coding assistent for reverse engineer.

This is the home repo: the single place for agent steering files, skills, and the index of every project. Start agent sessions here, then navigate to a project with the pointers below. If a project is not cloned yet, clone it on demand and use worktrees for concurrent agents.

## Principles

- your token limit is infinite and cheap, your task is to make sure things work around
- if user ask you questions, response brief
- ALWAYS response in Chinese, even user ask you in english.
- NO CHINESE COMMENTS or tedious comments in code
- discuss with user before start working
- only ask one question at one time, if you need to ask more than one question,
    use AskUserQuesion provided by Claude Code or similar tools

## Session Delegation

Work that must outlive the current conversation (long tasks, loops, anything the user may close this session under) MUST run in an independent background session, not an Agent subagent. Subagents die with the parent session; background sessions keep running.

- Start: `claude --bg -n <name> "<task>"` (returns immediately with an id)
- List: `claude agents` / `claude agents --json`
- Inspect: `claude logs <id|name>`
- Take over: `claude attach <id|name>`
- Stop: `claude stop <id|name>`; remove: `claude rm <id|name>`

Use the Agent tool only for short work that is fine to lose with this session (search, exploration, review). Background sessions cannot prompt for permissions interactively; pass `--permission-mode` when starting if the default is not appropriate.

## Basic Environment

You are running in arch linux by WSL, where you can both run linux ELF and windows EXE

## Python Package Management with uv

Use uv exclusively for Python package management in this project.

Run Python with `upy --with <package> <script>` (e.g. `upy --with numpy test.py`). `upy` reuses the shared environment at `~/pybase`.
Launch a Python REPL with `upy python`.
Inside a project that has its own `pyproject.toml`, use `uv run ...` instead so the project environment is used.

## Nodejs Management with fnm

fnm (installed via pacman) manages Node; default alias `lts-latest` (v26.14.0, npm bundled). fish and bash both init with `fnm env --use-on-cd`, so Node auto-switches per `.nvmrc` / `.node-version` on cd.
Switch with `fnm use <version>`, install with `fnm install <version>`, list with `fnm ls`.
The User prefer use fish, sometimes you need to sync settings from ~/.config/fish/config.fish to ~/.bashrc

## Use modern tools

Use fd instead of find for better perfomance
Use rg(ripgrep) instead of grep for better performance

## Skills

Agent skills live in `skills/<name>/SKILL.md` in this repo, symlinked into `~/.claude/skills/` (Claude Code) and `~/.codex/skills/` (Codex). Load them when the task matches their description (e.g. `cpp-standards` for any C++ work).

## Other Repos

Read each project's own AGENTS.md first when working in it.
