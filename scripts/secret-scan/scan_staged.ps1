# Scans the STAGED git diff (added lines only) for your real secret values and common token shapes.
# Prints counts only, never the values. Exit 1 if anything is found.
#   powershell -ExecutionPolicy Bypass -File scan_staged.ps1 -SecretEnvNames '<VAR_1>,<VAR_2>'
# <VAR_n> = names of environment variables that hold your keys/tokens (user or process scope). ONE comma-separated string.
param([string]$SecretEnvNames = '')
$ErrorActionPreference = 'Stop'
$added = @(git diff --cached -U0 --no-color | Where-Object { $_ -like '+*' -and $_ -notlike '+++*' })
$shapes = [ordered]@{
  'telegram-bot-token' = '\b\d{8,10}:[A-Za-z0-9_-]{35}\b'
  'openai-style-key'   = '\bsk-[A-Za-z0-9_-]{20,}'
  'github-token'       = '\bgh[pousr]_[A-Za-z0-9]{36,}\b'
  'aws-access-key'     = '\bAKIA[0-9A-Z]{16}\b'
  'private-key-block'  = '-----BEGIN [A-Z ]*PRIVATE KEY-----'
}
# positive control: samples are built at runtime so this file never contains a match itself
$samples = @{
  'telegram-bot-token' = ('1234567' + '89:' + ('A' * 35))
  'openai-style-key'   = ('s' + 'k-' + ('a' * 24))
  'github-token'       = ('gh' + 'p_' + ('b' * 36))
  'aws-access-key'     = ('AK' + 'IA' + ('C' * 16))
  'private-key-block'  = ('-----BEGIN ' + 'RSA PRIVATE KEY-----')
}
$bad = 0
foreach ($k in $shapes.Keys) {
  if ($samples[$k] -notmatch $shapes[$k]) { Write-Host "CONTROL FAILED for $k - scanner broken"; exit 2 }
  $n = @($added | Where-Object { $_ -match $shapes[$k] }).Count
  Write-Host ("shape {0,-20} hits={1}" -f $k, $n); $bad += $n
}
foreach ($name in ($SecretEnvNames -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })) {
  $v = [Environment]::GetEnvironmentVariable($name, 'User'); if (-not $v) { $v = [Environment]::GetEnvironmentVariable($name, 'Process') }
  if (-not $v) { Write-Host ("value {0,-20} n/a (not set)" -f $name); continue }
  $n = @($added | Where-Object { $_.Contains($v) }).Count
  Write-Host ("value {0,-20} hits={1}" -f $name, $n); $bad += $n
}
Write-Host ("staged added lines: {0}" -f $added.Count)
if ($bad -gt 0) { Write-Host "VERDICT: FOUND - unstage and remove the secret before committing" -ForegroundColor Red; exit 1 }
Write-Host "VERDICT: CLEAN" -ForegroundColor Green
