# Creates a NEW, locked-down WSL distro for the agent. Your existing distros are not touched.
# Template: the AI agent fills in the values WITH the user, shows the plan, and the user runs it.
#   powershell -ExecutionPolicy Bypass -File create_distro.ps1 -DistroName <name> -Location '<X:\path\for\distro-disk>' `
#       -Workspace '<X:\path\to\agent-workspace>' -LinuxUser <linux-username>
# Downloads an Ubuntu image (internet, ~1 GB). Prints no secrets. Undo: see README.md.
param(
  [Parameter(Mandatory)][string]$DistroName,   # e.g. agent-box
  [Parameter(Mandatory)][string]$Location,     # where the distro's virtual disk lives, e.g. D:\WSL\agent-box
  [Parameter(Mandatory)][string]$Workspace,    # the ONLY Windows folder the agent will see (as /workspace)
  [Parameter(Mandatory)][string]$LinuxUser,    # lower-case Linux user name for the agent
  [string]$Image = 'Ubuntu-24.04'              # see: wsl --list --online
)
$ErrorActionPreference = 'Stop'
function Distros { ((wsl -l -q) -replace "`0", '' | Where-Object { $_.Trim() }) | ForEach-Object { $_.Trim() } }
function ToWslPath([string]$p) { $f = (Resolve-Path $p).Path; '/mnt/' + $f.Substring(0,1).ToLower() + ($f.Substring(2) -replace '\\', '/') }

if ((Distros) -contains $DistroName) { throw "A distro named '$DistroName' already exists - choose another name." }
if ($LinuxUser -notmatch '^[a-z_][a-z0-9_-]{0,31}$') { throw "LinuxUser must be lower-case letters/digits." }

Write-Host "PLAN:" -ForegroundColor Cyan
Write-Host "  new distro      : $DistroName ($Image) on $Location"
Write-Host "  agent user      : $LinuxUser (no sudo, password locked)"
Write-Host "  visible folder  : $Workspace  ->  /workspace   (nothing else from Windows)"
Write-Host "  Windows programs: cannot be started from inside (interop off)"
if ((Read-Host "Type YES to continue") -ne 'YES') { Write-Host "Cancelled."; exit 1 }

New-Item -ItemType Directory -Force $Location, $Workspace | Out-Null
Write-Host "== 1/4 installing $Image as '$DistroName'"
wsl --install $Image --name $DistroName --location $Location --no-launch
if ($LASTEXITCODE -ne 0) { throw "wsl --install failed ($LASTEXITCODE)" }
if (-not ((Distros) -contains $DistroName)) { throw "install returned 0 but '$DistroName' is not listed" }

Write-Host "== 2/4 first-time setup as root"
$inside = ToWslPath (Join-Path $PSScriptRoot 'setup_inside.sh')   # reachable now: automount is still on
wsl -d $DistroName -u root --exec /bin/bash $inside $LinuxUser $Workspace
if ($LASTEXITCODE -ne 0) { throw "setup inside failed ($LASTEXITCODE)" }

Write-Host "== 3/4 restarting the distro so wsl.conf + fstab apply"
wsl --terminate $DistroName | Out-Null
Start-Sleep 2

Write-Host "== 4/4 quick look (full test: acceptance.ps1)"
wsl -d $DistroName --exec /bin/sh -c 'echo "user=$(whoami)"; echo "mnt: $(ls -A /mnt 2>/dev/null | tr "\n" " ")"'
Write-Host "Done. Next: install/copy your agent (README.md), then run acceptance.ps1."
