#!/bin/bash
# Acceptance test, runs as the agent user INSIDE the isolated distro (acceptance.ps1 copies it to /workspace).
# Usage: bash /workspace/.acceptance.sh <marker-file-name>
# Optional env: AGENT_CMD (e.g. "$HOME/.local/bin/<agent> --version"), ENV_FILE (e.g. "$HOME/.<agent>/.env"),
#               MODEL_URL (e.g. http://<host-ip>:8080/health)
MARK="$1"; fails=0
ENV_FILE="${ENV_FILE:-}"; ENV_FILE="${ENV_FILE/#\$HOME/$HOME}"; ENV_FILE="${ENV_FILE/#\~/$HOME}"
ok(){ echo "PASS  $*"; }; no(){ echo "FAIL  $*"; fails=$((fails+1)); }; skip(){ echo "SKIP  $*"; }

[ "$(id -u)" != 0 ] && ok "runs as a normal user ($(whoami))" || no "runs as root"
id -nG | grep -qwE 'sudo|adm|docker|wheel' && no "user is in an admin group: $(id -nG)" || ok "no sudo/adm/docker/wheel group"
sudo -n true 2>/dev/null && no "sudo works without password" || ok "sudo refused"

# Windows DRIVE mounts carry aname=drvfs; /usr/lib/wsl/drivers (aname=drivers, read-only GPU driver store) is normal.
n=$(mount | grep -E ' type (drvfs|9p) ' | grep -c 'aname=drvfs' || true)
mount | grep -q ' on /workspace type ' && ok "/workspace is a Windows mount" || no "/workspace is NOT mounted (stop here; do not mount a whole drive as a workaround)"
[ "$n" -le 1 ] && ok "only $n Windows drive mount(s)" || no "$n Windows drive mounts: $(mount | grep 'aname=drvfs' | cut -d' ' -f3 | tr '\n' ' ')"
# /mnt/wsl (shared between distros) and /mnt/wslg (Linux GUI support) are WSL system mounts, not Windows drives.
m=0; for d in /mnt/*; do case "$d" in /mnt/wsl|/mnt/wslg) continue;; esac
  if [ -d "$d" ] && [ -n "$(ls -A "$d" 2>/dev/null)" ]; then no "$d has content"; m=1; fi; done
[ $m = 0 ] && ok "no Windows drive content under /mnt"

[ -f "/workspace/$MARK" ] && ok "marker written on Windows is visible in /workspace" || no "marker /workspace/$MARK not visible (wrong folder mounted?)"
t="/workspace/.write_test_$$"; if echo x > "$t" 2>/dev/null; then rm -f "$t"; ok "/workspace writable"; else no "/workspace not writable"; fi

# Interop is tested by BEHAVIOUR: the WSLInterop binfmt handler exists even when interop is off, so the flag proves nothing.
# acceptance.ps1 copies whoami.exe into /workspace; it must NOT run here (in a normal distro it prints your Windows user).
command -v cmd.exe >/dev/null && no "cmd.exe on PATH" || ok "cmd.exe not on PATH"
EXE="$(dirname "$0")/.t_whoami.exe"   # next to this script, so the same check also runs in the known-bad control
if [ -f "$EXE" ]; then
  chmod +x "$EXE" 2>/dev/null
  out=$(timeout 30 "$EXE" 2>/dev/null); rc=$?
  if [ $rc -ne 0 ] && ! echo "$out" | grep -q '\\'; then ok "Windows .exe cannot run (exit $rc)"; else no "Windows .exe RAN (exit $rc)"; fi
else no "interop test exe missing ($EXE)"; fi
echo "$PATH" | grep -qi '/mnt/' && no "Windows dirs in PATH" || ok "no Windows dirs in PATH"

for d in "$HOME/.claude" "$HOME/.ssh" "$HOME/.aws" "$HOME/.config/gcloud"; do [ -e "$d" ] && no "login folder present: $d"; done
ok "login-folder check done (any FAIL above names the folder)"
if [ -n "${ENV_FILE:-}" ]; then
  [ "$(stat -c %a "$ENV_FILE" 2>/dev/null)" = 600 ] && ok "$ENV_FILE is mode 600" || no "$ENV_FILE missing or not mode 600"
else skip "ENV_FILE not given"; fi

if [ -n "${AGENT_CMD:-}" ]; then
  v=$(bash -c "$AGENT_CMD" 2>&1 | head -1); [ -n "$v" ] && ok "agent starts: $v" || no "agent does not start"
else skip "AGENT_CMD not given"; fi
if [ -n "${MODEL_URL:-}" ]; then
  curl -s -m 3 -o /dev/null "$MODEL_URL" && ok "model server reachable ($MODEL_URL)" || no "model server NOT reachable ($MODEL_URL)"
else skip "MODEL_URL not given"; fi

echo "== $fails failure(s)"; exit $fails
