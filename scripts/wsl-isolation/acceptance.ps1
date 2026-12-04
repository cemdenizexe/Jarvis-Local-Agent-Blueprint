# Acceptance test for the isolated agent distro. Writes only 3 temporary files into the workspace and removes them.
#   powershell -ExecutionPolicy Bypass -File acceptance.ps1 -DistroName <name> -Workspace '<X:\path\to\agent-workspace>' `
#       [-AgentCmd '$HOME/.local/bin/<agent> --version'] [-EnvFile '$HOME/.<agent>/.env'] [-ModelUrl 'http://<host-ip>:<port>/health']
# Tip: run it once with -DistroName set to your NORMAL distro first: it must FAIL there (known-bad control).
param(
  [Parameter(Mandatory)][string]$DistroName,
  [Parameter(Mandatory)][string]$Workspace,
  [string]$AgentCmd = '', [string]$EnvFile = '', [string]$ModelUrl = ''
)
$ErrorActionPreference = 'Stop'
$mark = '.marker_' + (Get-Date -Format 'yyyyMMdd_HHmmss')
Set-Content -Path (Join-Path $Workspace $mark) -Value 'written on Windows' -Encoding ascii
Copy-Item "$env:WINDIR\System32\whoami.exe" (Join-Path $Workspace '.t_whoami.exe') -Force   # must NOT run inside
$src = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'acceptance.sh')) -replace "`r`n", "`n"
[IO.File]::WriteAllText((Join-Path $Workspace '.acceptance.sh'), $src, (New-Object Text.UTF8Encoding $false))
$env:AGENT_CMD = $AgentCmd; $env:ENV_FILE = $EnvFile; $env:MODEL_URL = $ModelUrl
$env:WSLENV = 'AGENT_CMD/u:ENV_FILE/u:MODEL_URL/u'
# isolated distro: /workspace/.acceptance.sh ; normal distro (known-bad control): the same file via /mnt/<drive>/...
$full = (Resolve-Path $Workspace).Path
$mnt = '/mnt/' + $full.Substring(0,1).ToLower() + ($full.Substring(2) -replace '\\', '/') + '/.acceptance.sh'
wsl -d $DistroName --exec /bin/sh -c 'f=/workspace/.acceptance.sh; [ -f "$f" ] || f="$2"; exec /bin/bash "$f" "$1"' sh $mark $mnt
$code = $LASTEXITCODE
Remove-Item (Join-Path $Workspace $mark), (Join-Path $Workspace '.acceptance.sh'), (Join-Path $Workspace '.t_whoami.exe') -ErrorAction SilentlyContinue
if ($code -eq 0) { Write-Host "ACCEPTED" -ForegroundColor Green } else { Write-Host "NOT ACCEPTED ($code failure(s))" -ForegroundColor Red }
exit $code
