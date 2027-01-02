#Requires -Version 5.1
<#
.SYNOPSIS
Shut down WSL and compact one distribution's VHDX via `wsl --manage <distro> --compact`.
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string]$Distro
)

$ErrorActionPreference = 'Stop'

function Get-WslDistros {
    $root = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Lxss'
    Get-ChildItem $root -ErrorAction SilentlyContinue | ForEach-Object {
        $p = Get-ItemProperty $_.PSPath
        if (-not $p.DistributionName -or -not $p.BasePath) { return }
        $vhdx = Join-Path $p.BasePath 'ext4.vhdx'
        [pscustomobject]@{
            Name = $p.DistributionName
            Vhdx = $vhdx
            Size = if (Test-Path -LiteralPath $vhdx) { (Get-Item -LiteralPath $vhdx).Length } else { 0 }
        }
    }
}

function Format-Size([long]$Bytes) {
    '{0:N2} GB' -f ($Bytes / 1GB)
}

$distros = @(Get-WslDistros)
if ($distros.Count -eq 0) {
    Write-Host 'No WSL distributions found.'
    return
}

$target = $null
if ($Distro) {
    $target = $distros | Where-Object { $_.Name -ieq $Distro } | Select-Object -First 1
} else {
    Write-Host 'Select a WSL distribution to compact:'
    for ($i = 0; $i -lt $distros.Count; $i++) {
        $d = $distros[$i]
        Write-Host ('  [{0}] {1}  ({2})  {3}' -f ($i + 1), $d.Name, (Format-Size $d.Size), $d.Vhdx)
    }
    $choice = Read-Host 'Enter number or name (q to quit)'
    if ($choice -match '^\s*q\s*$') { return }
    if ($choice -match '^\s*\d+\s*$') {
        $idx = [int]$choice - 1
        if ($idx -ge 0 -and $idx -lt $distros.Count) { $target = $distros[$idx] }
    } else {
        $target = $distros | Where-Object { $_.Name -ieq $choice.Trim() } | Select-Object -First 1
    }
}

if (-not $target) {
    throw ('Distribution not found: {0}' -f $(if ($Distro) { $Distro } else { $choice }))
}

$fromWsl = ($env:WSL_DISTRO_NAME -and $env:WSL_DISTRO_NAME -ieq $target.Name) -or
    ($PSCommandPath -match '^\\\\wsl(\.localhost|\$)')
if ($fromWsl) {
    throw 'Run this script from Windows, not from the target WSL distribution.'
}

Write-Host ('About to shut down WSL and compact "{0}" ({1}).' -f $target.Name, (Format-Size $target.Size))
$answer = Read-Host 'Continue? [y/N]'
if ($answer -notmatch '^\s*(y|yes)\s*$') {
    Write-Host 'Cancelled.'
    return
}

& wsl.exe --shutdown
Start-Sleep -Seconds 2

$exit = 1
for ($try = 1; $try -le 10; $try++) {
    & wsl.exe --manage $target.Name --compact
    $exit = $LASTEXITCODE
    if ($exit -eq 0) { break }
    Start-Sleep -Seconds 2
}
if ($exit -ne 0) {
    throw ('wsl --manage {0} --compact failed (exit {1})' -f $target.Name, $exit)
}

$after = if (Test-Path -LiteralPath $target.Vhdx) { (Get-Item -LiteralPath $target.Vhdx).Length } else { 0 }
Write-Host ('Done: {0} -> {1}' -f (Format-Size $target.Size), (Format-Size $after))
