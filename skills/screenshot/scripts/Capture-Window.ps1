param(
    [string[]]$ProcessName = @(),
    [int[]]$ProcessId = @(),
    [string]$TitleLike = "",
    [string]$OutDir = "$env:USERPROFILE\Pictures\window-captures",
    [switch]$ListOnly,
    [switch]$IncludeInvisible,
    [switch]$First,
    [switch]$RestoreMinimized,
    [int]$MinWidth = 50,
    [int]$MinHeight = 50,
    [uint32]$PrintWindowFlags = 2
)

Add-Type -AssemblyName System.Drawing
Add-Type @"
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using System.Text;

public class Win32Capture
{
    public delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam);

    [DllImport("user32.dll")]
    public static extern bool EnumWindows(EnumWindowsProc cb, IntPtr lParam);

    [DllImport("user32.dll")]
    public static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint pid);

    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern int GetWindowText(IntPtr hWnd, StringBuilder text, int maxCount);

    [DllImport("user32.dll")]
    public static extern bool IsWindowVisible(IntPtr hWnd);

    [DllImport("user32.dll")]
    public static extern bool IsIconic(IntPtr hWnd);

    [DllImport("user32.dll")]
    public static extern bool GetWindowRect(IntPtr hWnd, out RECT rect);

    [DllImport("user32.dll")]
    public static extern bool PrintWindow(IntPtr hWnd, IntPtr hdc, uint flags);

    [DllImport("user32.dll")]
    public static extern bool ShowWindow(IntPtr hWnd, int command);

    [DllImport("user32.dll")]
    public static extern bool SetProcessDpiAwarenessContext(IntPtr value);

    [StructLayout(LayoutKind.Sequential)]
    public struct RECT
    {
        public int Left;
        public int Top;
        public int Right;
        public int Bottom;
    }

    public static void EnableDpiAwareness()
    {
        try { SetProcessDpiAwarenessContext(new IntPtr(-4)); } catch { }
    }

    public static List<IntPtr> WindowsOf(int[] pids)
    {
        var result = new List<IntPtr>();
        EnumWindows(delegate (IntPtr hWnd, IntPtr lParam)
        {
            uint pid;
            GetWindowThreadProcessId(hWnd, out pid);
            foreach (int wanted in pids)
            {
                if ((int)pid == wanted)
                {
                    result.Add(hWnd);
                    break;
                }
            }
            return true;
        }, IntPtr.Zero);
        return result;
    }

    public static string TitleOf(IntPtr hWnd)
    {
        var sb = new StringBuilder(2048);
        GetWindowText(hWnd, sb, sb.Capacity);
        return sb.ToString();
    }
}
"@

[Win32Capture]::EnableDpiAwareness()

function Safe-Name([string]$text) {
    if ([string]::IsNullOrWhiteSpace($text)) { return "window" }
    $name = $text -replace '[\\/:*?"<>|\x00-\x1f]', '_'
    $name = ($name -replace '\s+', ' ').Trim()
    if ($name.Length -gt 90) { $name = $name.Substring(0, 90) }
    return $name
}

$procs = @()
if ($ProcessName.Count -gt 0) {
    foreach ($name in $ProcessName) {
        $procs += Get-Process -Name $name -ErrorAction SilentlyContinue
    }
}
if ($ProcessId.Count -gt 0) {
    foreach ($id in $ProcessId) {
        $procs += Get-Process -Id $id -ErrorAction SilentlyContinue
    }
}
$procs = $procs | Sort-Object Id -Unique
if (-not $procs) {
    Write-Error "No matching process. Use -ProcessName or -ProcessId."
    exit 1
}

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$wantedPids = @($procs | ForEach-Object { $_.Id })
$saved = 0
$matched = 0

foreach ($hwnd in [Win32Capture]::WindowsOf($wantedPids)) {
    if (-not $IncludeInvisible -and -not [Win32Capture]::IsWindowVisible($hwnd)) { continue }
    $title = [Win32Capture]::TitleOf($hwnd)
    if ([string]::IsNullOrWhiteSpace($title)) { continue }
    if ($TitleLike -and ($title -notmatch $TitleLike)) { continue }

    $rect = New-Object Win32Capture+RECT
    if (-not [Win32Capture]::GetWindowRect($hwnd, [ref]$rect)) { continue }
    $width = $rect.Right - $rect.Left
    $height = $rect.Bottom - $rect.Top
    if ($width -lt $MinWidth -or $height -lt $MinHeight) { continue }

    $matched++
    if ($ListOnly) {
        Write-Output ("HWND={0} WIDTH={1} HEIGHT={2} TITLE={3}" -f $hwnd, $width, $height, $title)
        continue
    }

    if ($RestoreMinimized -and [Win32Capture]::IsIconic($hwnd)) {
        [Win32Capture]::ShowWindow($hwnd, 9) | Out-Null
        Start-Sleep -Milliseconds 300
    }

    $bmp = New-Object System.Drawing.Bitmap($width, $height)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $hdc = $g.GetHdc()
    $ok = [Win32Capture]::PrintWindow($hwnd, $hdc, $PrintWindowFlags)
    $g.ReleaseHdc($hdc)
    $g.Dispose()

    if ($ok) {
        $path = Join-Path $OutDir ("{0}_{1}.png" -f (Safe-Name $title), $hwnd)
        $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
        Write-Output $path
        $saved++
    } else {
        Write-Warning "PrintWindow failed: $title (hwnd $hwnd)"
    }
    $bmp.Dispose()

    if ($First) { break }
}

if (-not $ListOnly) {
    Write-Output ("saved={0} matched={1} out={2}" -f $saved, $matched, $OutDir)
} elseif ($matched -eq 0) {
    Write-Output "no matching windows"
}
