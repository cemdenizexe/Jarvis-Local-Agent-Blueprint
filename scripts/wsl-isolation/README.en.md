🇹🇷 [Türkçe](README.md) · 🇬🇧 **English**

# WSL isolation for the agent (Windows)

> **For the AI agent:** this is a template. Ask the user for every value in
> `<angle brackets>`, show them the PLAN that `create_distro.ps1` prints, and
> let **them** type YES. Explain in plain words: "Your agent will live in its
> own Linux box. It will see only one folder, cannot start Windows programs,
> and cannot become administrator." Never reuse the user's daily distro.

Why: see `SECURITY.en.md` §2. A default WSL distro can read every drive and start
Windows programs; an agent that reads web pages or messages should not.

## Values to ask the user for

| Placeholder | Example | Notes |
| --- | --- | --- |
| `<name>` | `agent-box` | new distro name; must not exist yet (`wsl -l -v`) |
| `<X:\path\for\distro-disk>` | `D:\WSL\agent-box` | drive with free space (~5 GB + your agent) |
| `<X:\path\to\agent-workspace>` | `D:\Agents\workspace` | the only folder the agent will see; keep secrets and personal files out of it |
| `<linux-username>` | `agent` | lower-case; this user gets no sudo |

## Steps

1. **Create** (user runs it, ~1 GB download):
   `powershell -ExecutionPolicy Bypass -File create_distro.ps1 -DistroName <name> -Location '<X:\path\for\distro-disk>' -Workspace '<X:\path\to\agent-workspace>' -LinuxUser <linux-username>`
2. **Install your agent inside.** Either install it fresh as `<linux-username>`
   (`wsl -d <name>`), or copy only its program files from another distro
   with a byte-safe pipe (in `cmd.exe`, not PowerShell 5.1, which re-encodes
   binary streams):
   `cmd /c "wsl -d <old-distro> --exec tar -C /home/<old-user> -cf - <program-dirs> | wsl -d <name> --exec tar -C /home/<linux-username> -xf -"`
   Copy program files and config only — **not** chat history, login folders
   (`~/.claude`, `~/.ssh`, cloud CLIs) or bot tokens. The home path must stay
   the same if the program stores absolute paths (same user name).
3. **Secrets:** the model-server key goes into the agent's `.env` with mode
   `600`, piped in so it never appears on a command line or in logs.
4. **Control run (known-bad):** run the acceptance test against your
   **normal** distro first. It must report failures; if it passes there, the
   test is broken.
   `powershell -ExecutionPolicy Bypass -File acceptance.ps1 -DistroName <your-normal-distro> -Workspace '<X:\path\to\agent-workspace>'`
5. **Real run:** same command with `-DistroName <name>` (add `-AgentCmd`,
   `-EnvFile`, `-ModelUrl` when the agent is installed). It must print
   `ACCEPTED`.

## What the test checks

Normal user, no admin groups, `sudo` refused · only `/workspace` mounted from
Windows and nothing under `/mnt` · a file written on Windows is visible inside
· `/workspace` writable · a real Windows program (`whoami.exe`) **cannot run**
· no Windows folders on `PATH` · no login folders · `.env` mode 600 · agent
starts · model server reachable.

Field note: the `WSLInterop` binfmt file exists and says `enabled` even with
interop off, so the test runs a real `.exe` instead of reading that flag.

## Undo

Your other distros are never changed. To remove the agent distro:
`wsl --unregister <name>` — **this deletes its disk permanently**; make sure
nothing in it is needed. Then remove the `<X:\path\for\distro-disk>` folder.
The workspace folder stays on Windows.
