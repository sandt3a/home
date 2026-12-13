---
name: gemini
description: Talk to Gemini through the user's logged-in Chrome browser via the gemini-bridge MCP tools (gemini_ask / gemini_history / gemini_status). Use when the user asks to consult Gemini, get a second opinion, cross-check an answer, read their Gemini conversation, or send files to Gemini. Also use to diagnose those tools when they fail.
---

# Gemini Bridge

Claude Code / Codex talk to Gemini running in the user's Chrome browser:
MCP server `gemini-bridge` ↔ WebSocket `ws://127.0.0.1:8765` ↔ extension ↔ the `gemini.google.com` tab.
This uses the user's logged-in web session, not an API key. The tab may sit in the
background, but it must exist and be signed in; a fresh tab is opened when none exists.

Repo: `/home/dorabit/repos/gemini-bridge` (GitHub: `sandt3a/gemini-bridge`; README + AGENTS.md).
Extension source is `extension/`; the loaded copy on Windows is `C:\Users\lyxin\gemini-bridge-extension`.

## Registration

The same stdio MCP server serves both clients, so the tools work from Codex too.
To register on a new machine:

```bash
claude mcp add --scope user gemini-bridge -- /home/dorabit/.local/bin/uv run /home/dorabit/repos/gemini-bridge/server/mcp_server.py
codex mcp add gemini-bridge -- /home/dorabit/.local/bin/uv run /home/dorabit/repos/gemini-bridge/server/mcp_server.py
```

## Tools

- `gemini_ask(prompt, timeout_seconds=300, files=None)` — type a prompt into the tab,
  click send, wait for the reply, return its text. The call continues the SAME
  conversation already open in that tab. Replies take 5–120s; raise
  `timeout_seconds` (max 3600) for long tasks. `files` takes absolute local paths
  readable by the server (WSL paths or `/mnt/c/...`), ≤10 MB per file, ≤20 MB total;
  the bytes are uploaded through Gemini's web upload input.
- `gemini_history()` — every user prompt and Gemini reply in the open conversation,
  oldest first.
- `gemini_status()` — extension connection plus tab state (editor ready, generating,
  busy). Call it first when something fails.

## How to use

- Make the prompt self-contained: Gemini does not see this agent session, the repo,
  or earlier tool results unless you say so in the prompt.
- The prompt is typed into the user's real Gemini chat and stays in their history.
  Do not paste secrets the user has not already shared with Gemini.
- If the user references earlier Gemini discussion, call `gemini_history` before
  composing the new prompt, or let the tab's context carry it.
- Convert Windows paths (`C:\Users\...`) to `/mnt/c/Users/...` before passing `files`.
- Relay Gemini's answer as Gemini's, especially when it disagrees with you;
  do not silently merge it into your own claims.

## Failure handling

- `extension is not connected` — Chrome closed, or the extension is not loaded/enabled.
  Tell the user: `chrome://extensions` → enable "Gemini Bridge" → open
  `https://gemini.google.com` signed in.
- `tab_not_ready` / `editor_not_found` — page not signed in, or the UI changed.
  Reload the Gemini tab; if it persists, repair selectors (see below).
- `timeout` — hidden tabs get their timers throttled, or Gemini is slow; retry or
  raise the timeout. The error carries any partial reply.
- `upload_input_not_found` — Gemini's upload UI changed, or the account cannot upload.
- `websocket bridge failed to start` / `address in use` — another Claude Code / Codex
  session owns port 8765; it acts as owner and peers relay through it automatically,
  no need to free the port.
- The MCP server is spawned per session: after changing server code, a new Claude
  Code / Codex session is required.

## Self-test and repair

Run from the repo while no other session owns port 8765:

```bash
uv run server/ask_cli.py "ping"                    # end-to-end ask
uv run server/ask_cli.py --history                 # conversation dump
uv run server/ask_cli.py "summarize" --file a.txt  # attachment
uv run server/ask_cli.py --dom                     # page diagnostics (selector + HTML)
```

After editing `extension/`, re-sync and reload:

```bash
rm -rf /mnt/c/Users/lyxin/gemini-bridge-extension
cp -r extension /mnt/c/Users/lyxin/gemini-bridge-extension
# then click "重新加载" on the extension card in chrome://extensions
```

DOM anchors used by `content.js`: `rich-textarea .ql-editor[contenteditable=true]`
(input), `user-query .query-text-line` (prompts), `model-response message-content
.markdown[aria-busy]` (answers), `input[type=file]` (uploads), send/stop buttons via
`aria-label` or `mat-icon[fonticon]`. `--dom` prints the matched selector and HTML
snippets to guide repairs. Tests: `uv run tests/test_bridge_protocol.py`,
`uv run tests/test_mcp_stdio.py`.
