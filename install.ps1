$ErrorActionPreference = "Stop"

$RepoUrl     = "https://github.com/m7mod22/mahmod-skills-pack.git"
$TargetDir   = Join-Path $env:USERPROFILE ".gemini\config\plugins\conversation-history"
$SkillsDir   = Join-Path $env:USERPROFILE ".gemini\config\skills"
$MetaPackDir = Join-Path $env:USERPROFILE "skills-disabled\packs\meta"
$BinDir      = Join-Path $env:USERPROFILE ".local\bin"
$ConfigDir   = Join-Path $env:USERPROFILE ".config"

function Find-Python {
    foreach ($cand in @("python", "python3")) {
        $cmd = Get-Command $cand -ErrorAction SilentlyContinue
        if ($cmd) {
            try {
                $ver = & $cmd.Source -c "import sys; print(sys.version_info[0])" 2>$null
                if ($ver -eq "3") { return @($cmd.Source) }
            } catch {}
        }
    }
    $py = Get-Command "py" -ErrorAction SilentlyContinue
    if ($py) { return @($py.Source, "-3") }
    throw "Python 3 is required. Install Python 3 from https://www.python.org/ or winget install Python.Python.3.12"
}

$PyCmd = Find-Python

New-Item -ItemType Directory -Force -Path (Split-Path $TargetDir), $SkillsDir, $MetaPackDir, $BinDir, $ConfigDir | Out-Null

# Support both local execution (.\install.ps1) and one-line `irm ... | iex`
$SourceDir = $null
if ($PSScriptRoot -and (Test-Path (Join-Path $PSScriptRoot "plugin.json"))) {
    $SourceDir = (Resolve-Path $PSScriptRoot).Path
} else {
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        throw "git is required."
    }
    if (Test-Path (Join-Path $TargetDir ".git")) {
        Write-Host "[mahmod-skills-pack] Updating existing repo at: $TargetDir"
        git -C $TargetDir pull --ff-only --quiet
    } else {
        if (Test-Path $TargetDir) { Remove-Item -Recurse -Force $TargetDir }
        Write-Host "[mahmod-skills-pack] Cloning $RepoUrl -> $TargetDir"
        git clone --quiet $RepoUrl $TargetDir
    }
    $SourceDir = (Resolve-Path $TargetDir).Path
}

if ($SourceDir -ne $TargetDir) {
    if (Test-Path $TargetDir) { Remove-Item -Recurse -Force $TargetDir }
    Copy-Item -Path $SourceDir -Destination $TargetDir -Recurse -Force
    foreach ($skip in @(".git", ".state")) {
        $p = Join-Path $TargetDir $skip
        if (Test-Path $p) { Remove-Item -Recurse -Force $p }
    }
    Write-Host "[mahmod-skills-pack] Installed plugin to: $TargetDir"
} else {
    Write-Host "[mahmod-skills-pack] Plugin installed at: $TargetDir"
}

# Install custom skills
$RouterSrc = Join-Path $SourceDir "custom-skills\skill-pack-router"
if (Test-Path $RouterSrc) {
    $RouterDst = Join-Path $SkillsDir "skill-pack-router"
    if (Test-Path $RouterDst) { Remove-Item -Recurse -Force $RouterDst }
    Copy-Item -Path $RouterSrc -Destination $RouterDst -Recurse -Force
    Write-Host "[mahmod-skills-pack] Installed skill-pack-router -> $RouterDst"
}

$AuditSrc = Join-Path $SourceDir "custom-skills\skill-collision-audit"
$AuditActive = Join-Path $SkillsDir "skill-collision-audit"
if ((Test-Path $AuditSrc) -and -not (Test-Path $AuditActive)) {
    $AuditDst = Join-Path $MetaPackDir "skill-collision-audit"
    if (Test-Path $AuditDst) { Remove-Item -Recurse -Force $AuditDst }
    Copy-Item -Path $AuditSrc -Destination $AuditDst -Recurse -Force
    Write-Host "[mahmod-skills-pack] Installed skill-collision-audit -> $AuditDst"
}

# Install Python CLI tools + Windows .cmd wrappers
$PyPrefix = if ($PyCmd.Count -gt 1) { "`"$($PyCmd[0])`" $($PyCmd[1])" } else { "`"$($PyCmd[0])`"" }
foreach ($tool in @("skill-pack", "skill-tokens", "list-skills")) {
    $src = Join-Path $SourceDir "tools\$tool"
    if (Test-Path $src) {
        $pyDst = Join-Path $BinDir "$tool.py"
        Copy-Item -Path $src -Destination $pyDst -Force
        $cmdDst = Join-Path $BinDir "$tool.cmd"
        "@echo off`r`n$PyPrefix `"%~dp0$tool.py`" %*`r`n" | Set-Content -Path $cmdDst -Encoding ASCII
    }
}

# skill-audit.cmd wrapper
$AuditCmd = @"
@echo off
if exist "%USERPROFILE%\.gemini\config\skills\skill-collision-audit\scripts\audit.py" (
  $PyPrefix "%USERPROFILE%\.gemini\config\skills\skill-collision-audit\scripts\audit.py" %*
  exit /b %ERRORLEVEL%
)
if exist "%USERPROFILE%\skills-disabled\packs\meta\skill-collision-audit\scripts\audit.py" (
  $PyPrefix "%USERPROFILE%\skills-disabled\packs\meta\skill-collision-audit\scripts\audit.py" %*
  exit /b %ERRORLEVEL%
)
$PyPrefix "%USERPROFILE%\.gemini\config\plugins\conversation-history\custom-skills\skill-collision-audit\scripts\audit.py" %*
"@
$AuditCmd | Set-Content -Path (Join-Path $BinDir "skill-audit.cmd") -Encoding ASCII
Write-Host "[mahmod-skills-pack] Installed CLI tools -> $BinDir"

# Ensure ~/.local/bin is on user PATH
$UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
if (-not $UserPath) { $UserPath = "" }
$PathParts = $UserPath -split ";" | Where-Object { $_ -ne "" }
if ($PathParts -notcontains $BinDir) {
    $NewPath = (($PathParts + $BinDir) -join ";")
    [Environment]::SetEnvironmentVariable("Path", $NewPath, "User")
    $env:Path = "$BinDir;$env:Path"
    Write-Host "[mahmod-skills-pack] Added $BinDir to User PATH"
} elseif (($env:Path -split ";") -notcontains $BinDir) {
    $env:Path = "$BinDir;$env:Path"
}

# Install default pack config if missing
$PackCfgSrc = Join-Path $SourceDir "config\skill-packs.json"
$PackCfgDst = Join-Path $ConfigDir "skill-packs.json"
if ((Test-Path $PackCfgSrc) -and -not (Test-Path $PackCfgDst)) {
    Copy-Item -Path $PackCfgSrc -Destination $PackCfgDst -Force
    Write-Host "[mahmod-skills-pack] Installed default pack config -> $PackCfgDst"
}

# Run unit tests
$TestsDir = Join-Path $TargetDir "tests"
if ($PyCmd.Count -gt 1) {
    & $PyCmd[0] $PyCmd[1] -m unittest discover -s $TestsDir -v
} else {
    & $PyCmd[0] -m unittest discover -s $TestsDir -v
}
if ($LASTEXITCODE -ne 0) {
    throw "Unit tests failed with exit code $LASTEXITCODE"
}

Write-Host "[mahmod-skills-pack] Ready! Restart or open any Antigravity session to use it."
