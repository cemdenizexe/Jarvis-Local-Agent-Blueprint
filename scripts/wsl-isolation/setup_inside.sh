#!/bin/bash
# Runs ONCE as root inside the NEW agent distro (called by create_distro.ps1 while drive automount is still on).
# Creates a user without sudo, one mount point, /etc/wsl.conf and one fstab line. Changes nothing outside this distro.
# Usage: setup_inside.sh <linux-username> '<windows-folder, e.g. D:\Agents\workspace>'
set -euo pipefail
U="${1:-}"; WIN="${2:-}"
[ "$(id -u)" = 0 ] || { echo "FAIL: must run as root"; exit 1; }
[[ "$U" =~ ^[a-z_][a-z0-9_-]{0,31}$ ]] || { echo "FAIL: '<linux-username>' must be lower-case letters/digits"; exit 1; }
[[ "$WIN" =~ ^[A-Za-z]:\\ ]] || { echo "FAIL: '<windows-folder>' must look like X:\\folder"; exit 1; }
[ -e /etc/agent-isolation-done ] && { echo "already set up - nothing to do"; exit 0; }

# 1) the agent's user: NOT in sudo/adm/docker, password locked, so it cannot undo the settings below
id "$U" >/dev/null 2>&1 || useradd -m -s /bin/bash "$U"
for g in sudo adm docker lxd; do gpasswd -d "$U" "$g" >/dev/null 2>&1 || true; done
passwd -l "$U" >/dev/null
chmod 750 "/home/$U"
UID_N=$(id -u "$U"); GID_N=$(id -g "$U")

# 2) the ONLY Windows folder the agent will see
install -d -o "$U" -g "$U" -m 755 /workspace

# 3) no drive automount (fstab only), no Windows interop, default user
cat > /etc/wsl.conf <<EOF
[automount]
enabled=false
mountFsTab=true

[interop]
enabled=false
appendWindowsPath=false

[user]
default=$U
EOF

# 4) fstab: in fstab a backslash is written \134 and a space \040 (octal escapes)
SRC=$(printf '%s' "$WIN" | sed -e 's/\\/\\134/g' -e 's/ /\\040/g')
LINE="$SRC /workspace drvfs rw,noatime,uid=$UID_N,gid=$GID_N,umask=022,fmask=011 0 0"
grep -qF ' /workspace drvfs' /etc/fstab || echo "$LINE" >> /etc/fstab

date -Is > /etc/agent-isolation-done
echo "OK: user $U (no sudo), /workspace <- $WIN, /etc/wsl.conf written. Restart the distro to apply."
