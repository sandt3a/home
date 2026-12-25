import pexpect, sys, time, re, secrets

EXE = "/mnt/c/Program Files/NetEase/GameViewer/bin/uuyc-cli.exe"
DEV = "aeawt2myueaxscbn"

def pump(p, seconds, buf):
    end = time.time() + seconds
    while time.time() < end:
        try:
            s = p.read_nonblocking(size=8192, timeout=0.1)
        except pexpect.TIMEOUT:
            continue
        except pexpect.EOF:
            return buf, True
        if not s:
            continue
        while "\x1b[6n" in s:
            p.send("\x1b[1;1R")
            s = s.replace("\x1b[6n", "", 1)
        buf += s
    return buf, False

def clean(s):
    s = re.sub(r"\x1b\][^\x07\x1b]*(\x07|\x1b\\)", "", s)
    s = re.sub(r"\x1b\[[0-9;?]*[ -/]*[@-~]", "", s)
    s = re.sub(r"\x1b[()][0-9A-Za-z]", "", s)
    return s.replace("\r", "")

def run(session, shell, commands, timeout=25.0):
    tok = secrets.token_hex(3)
    p = pexpect.spawn(EXE, ["term", "-d", DEV, "attach", session], encoding="utf-8", codec_errors="replace", timeout=0.5, dimensions=(40, 160))
    buf = ""
    buf, _ = pump(p, 2.0, buf)
    if not commands:
        p.send("\x1d"); pump(p, 1.0, ""); p.close(force=True); return []
    # clear replay buffer
    p.sendline("cls" if shell == "powershell" else "clear")
    pump(p, 1.2, "")
    results = []
    for i, c in enumerate(commands):
        marker = f"UUD{tok}_{i}"
        full = f"{c}; Write-Output '{marker}'" if shell == "powershell" else f"{c}; echo {marker}"
        p.sendline(full)
        chunk = ""
        t0 = time.time()
        pat = re.compile(r"(?m)^\s*" + marker + r"\s*$")
        while time.time() - t0 < timeout:
            chunk, eof = pump(p, 0.3, chunk)
            txt = clean(chunk)
            if eof or pat.search(txt):
                break
        txt = clean(chunk)
        m = pat.search(txt)
        if m:
            txt = txt[:m.start()]
        lines = [ln for ln in txt.split("\n") if marker not in ln]
        results.append("\n".join(lines).strip())
    p.send("\x1d")
    pump(p, 1.2, "")
    try:
        p.close(force=True)
    except Exception:
        pass
    return results

if __name__ == "__main__":
    session, shell = sys.argv[1], sys.argv[2]
    cmds = sys.argv[3:]
    for c, r in zip(cmds, run(session, shell, cmds)):
        print(f"### {c}\n{r}\n")
