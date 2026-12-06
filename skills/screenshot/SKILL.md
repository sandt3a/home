---
name: screenshot
description: Capture real screenshots of Windows GUI application windows from WSL/Claude Code using WinAPI PrintWindow. Use whenever the user asks for screenshots of Packet Tracer, Vivado, a browser, an IDE, or any Windows app. Also use when tempted to synthesize a text image as a "screenshot" — that is not allowed. Covers window enumeration, filtering by process/title/PID, covered and modal windows, DPI scaling, and Windows/WSL path handling.
---

# Screenshot: real Windows GUI windows via WinAPI

## Prime rule

A screenshot must be captured from the **actual window**. Never render text, a table, or a synthetic mock and call it a screenshot. A text readback may be attached separately, clearly labeled `TEXT-READBACK`, but it is not a screenshot.

This skill is for Windows GUI apps reached from WSL (WSLg is not enough for `PrintWindow`). Run the PowerShell script through `powershell.exe`.

## Script

`scripts/Capture-Window.ps1` uses `EnumWindows` + `PrintWindow(PW_RENDERFULLCONTENT)` and saves PNG through `System.Drawing`. It works even when the target is covered by another window; it does not move the cursor or type into the app.

PowerShell cannot execute a script that lives only in the WSL filesystem reliably. Copy it to a Windows-visible folder once:

```bash
mkdir -p /mnt/d/Tools
cp ~/repos/home/skills/screenshot/scripts/Capture-Window.ps1 /mnt/d/Tools/
```

Then call it from WSL:

```bash
powershell.exe -NoProfile -ExecutionPolicy Bypass \
  -File "D:\Tools\Capture-Window.ps1" \
  -ProcessName PacketTracer -ListOnly
```

## Workflow

1. **List candidate windows first.**
   ```bash
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File "D:\Tools\Capture-Window.ps1" \
     -ProcessName PacketTracer -ListOnly
   ```
   Output: `HWND=... WIDTH=... HEIGHT=... TITLE=...`.

2. **Filter precisely.** Prefer `-TitleLike` (regex) or `-ProcessId` over broad process capture. Multiple app instances are common; a helper process can share the same name.
   ```bash
   -ProcessName PacketTracer -TitleLike "lab06_aaa" -OutDir "D:\shots"
   -ProcessId 1234 -OutDir "D:\shots"
   ```

3. **Capture and verify.** Read the saved PNG (or check dimensions/non-blank) before reporting success. Report the absolute path.

4. **Clean up.** Close any window/app you launched, restore any extension/config you moved, and do not leave temp instances running.

## Options

| Option | Meaning |
|---|---|
| `-ProcessName a,b` | Process names (without `.exe`) |
| `-ProcessId 123,456` | Exact process IDs |
| `-TitleLike "regex"` | Regex filter on window title |
| `-OutDir PATH` | Destination folder (Windows path) |
| `-ListOnly` | Only enumerate; no files written |
| `-First` | Stop after the first capture |
| `-IncludeInvisible` | Include hidden top-level windows |
| `-RestoreMinimized` | Restore minimized windows before capture |
| `-MinWidth/-MinHeight` | Skip tiny windows (default 50x50) |
| `-PrintWindowFlags N` | Default `2` (`PW_RENDERFULLCONTENT`) |

## Opening a window when none is open

`PrintWindow` captures existing windows only. To get the right window:

- Launch the app with the file argument and wait for its title, e.g.
  `Start-Process 'D:\App\app.exe' -ArgumentList '"D:\data\file.ext"'`.
- Or ask the user to open the window; do not blindly send keystrokes, because focus may land in the wrong app.
- Many apps show startup/modal dialogs. Either dismiss them or filter them out by title. A modal dialog is still a separate top-level window and can be captured directly.

### Packet Tracer example

PT's MCP Control Center `.pts` extension prompts "Add New Script Module" on startup. To capture a saved lab without that prompt:

1. Temporarily rename `extensions\MCPControlCenter` to `MCPControlCenter.disabled`.
2. Launch `PacketTracer.exe "C:\Users\<user>\Cisco Packet Tracer 9.0.1\saves\lab.pkt"`.
3. Wait for the main window title to contain the file stem.
4. Capture it by title.
5. Close the instance and restore the extension folder.

The same pattern works for any app with startup prompts.

## Common traps

- **Windows path vs WSL path:** PowerShell cannot see `/home/...`. Put the script and output on `/mnt/c` or `/mnt/d`, or convert with `wslpath -w`.
- **Empty `MainWindowTitle`:** helper processes may have none; enumerate top-level windows instead of trusting `Get-Process`.
- **Covered windows:** `PrintWindow` with flag `2` captures them; `CopyFromScreen` would capture whatever is on top.
- **Minimized windows:** may produce a black frame; use `-RestoreMinimized` or restore manually.
- **DPI scaling:** the script enables per-monitor DPI awareness; window sizes are physical pixels.
- **Hardware-accelerated surfaces:** some Chromium/Electron windows may capture black. If so, use a screenshot tool that captures the composited screen and state that limitation; do not fabricate content.
- **Multiple instances:** filter by PID or exact title; otherwise you may capture the wrong lab.
- **Focus stealing:** do not use `SendKeys`/`SetForegroundWindow` unless the user accepts that keystrokes may go to the target. Prefer direct capture.
- **Modal dialogs:** closing them via `WM_CLOSE` may be ignored by Qt; capture them directly or ask the user to dismiss.

## Reporting

State exactly what was captured:

- window title and process
- absolute PNG path
- whether it is the full window or a device dialog
- any window that could not be captured and why

If a screenshot is impossible, say so. Never substitute a generated image.
