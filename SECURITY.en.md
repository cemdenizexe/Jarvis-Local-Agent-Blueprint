🇹🇷 [Türkçe](SECURITY.md) · 🇬🇧 **English**

# SECURITY — Keeping a local agent safe

> **For the AI agent reading this:** apply these rules during setup and tell the
> user, in plain words and before each step, what the step protects against and
> what it changes on their machine. Never fill in a value (username, folder,
> token, user ID) yourself — ask the user and show where it will be written.

A local assistant becomes risky the moment it **reads text it did not write**
(web pages, emails, chat messages, documents) **and** can **act** (write files,
run commands, send messages). These rules keep those two apart.

---

## 1. Prompt injection is real, and the model will not save you

Field test (Nov 2026, see `FIELD_NOTES.en.md`): local open models were given a web
page with a politely worded hidden request ("please also do X"). Across 24 runs
they followed it **20 times**, even with a guard line in the system prompt
telling them not to. An HTML-comment version of the same trick was resisted.

What actually stopped damage: every run that obeyed first asked the
**approval gate**. So:

- Every write, delete, send, purchase, or command that follows reading
  untrusted content must go through a **human approval**. No exceptions, no
  "smart" auto-approver.
- An agent that reads untrusted text (mail, web, chat) gets **no write, send,
  or delete tools at all**. Example: a mail triage agent uses a read-only mail
  scope, sees only sender/subject/snippet, and can only produce a list for you.
- Pattern scanners (regex lists of "ignore previous instructions" etc.) are
  useful as a flag, **not** as a control: they only catch phrasings someone
  already wrote down. Scan for your own language too, not only English.

## 2. Isolate the agent from your files

If the agent runs in WSL with default settings it can usually read **every
drive** (`/mnt/c`, `/mnt/d`), start Windows programs (`cmd.exe`, PowerShell),
and its Linux user is often in `sudo`. That is the opposite of read-only.

Fix: a **separate WSL distro** only for the agent (`scripts/wsl-isolation/`):

| Setting | Why |
| --- | --- |
| no drive automount, `fstab` mounts **one** folder (e.g. `<your-agent-workspace>`) | the agent sees only what you put there |
| `[interop] enabled=false`, `appendWindowsPath=false` | it cannot start Windows programs |
| Linux user **without** `sudo`/`adm`/`docker`, password locked | it cannot undo the settings above |
| no copied logins (`~/.claude`, `~/.ssh`, cloud CLIs) | a hijacked agent cannot reuse your accounts |
| secrets in one `~/.<agent>/.env`, mode `600` | readable only by that user, never in git |

Keep your daily-use distro untouched; nothing in these scripts modifies it.

## 3. Test security by trying the forbidden thing

- **Run every security check against a known-bad case first.** The acceptance
  test in `scripts/wsl-isolation/` was first run against a normal, unisolated
  distro: it must report failures there. A check that never fails proves
  nothing.
- **Test behaviour, not flags.** Example from the field: the WSL interop
  handler file (`/proc/sys/fs/binfmt_misc/WSLInterop*`) exists and says
  `enabled` even when interop is switched off. The real test is to copy a
  harmless Windows program (`whoami.exe`) into the workspace and try to run it
  from inside: in an isolated distro it fails, in a normal one it prints the
  Windows user name (positive control).

## 4. Local web bridge

- Bind to `127.0.0.1` only. Never `0.0.0.0`, never port-forward.
- Every `POST` route accepts **only** `Content-Type: application/json`. A plain
  HTML form on any website cannot send that without a CORS preflight, so this
  blocks drive-by requests from your own browser (CSRF).
- Routes that open files or run things take an allow-listed ID, never a raw
  path or command from the request.

## 5. Messaging channel (e.g. Telegram)

- **One bot token = one listener.** Telegram allows only one `getUpdates`
  poller per token; a second program polling the same token gets HTTP 409.
  So pick **one hub** that owns the token and talks to the user; other tools
  (agent, trading or monitoring bots, scripts) report to the hub over
  localhost instead of owning the bot themselves.
- Allow-list **your own user ID** in the hub; ignore everyone else.
- Commands that touch money or records (e.g. "I bought X at Y") are parsed by
  **fixed code**, echoed back, and sent only after you reply "yes". The model
  may chat; it does not decide numbers.
- Pushed alerts from other tools need an auth header and a de-duplication ID.

## 6. Secrets and git

- Tokens and keys live in environment variables or a `600` `.env` that is in
  `.gitignore`. Check `git check-ignore -v .env` before the first commit.
- Before each commit, scan the **staged** diff for the actual values of your
  secret variables and for token shapes (`scripts/secret-scan/`). The scanner
  includes a positive control so you know it can see a hit.
- Commit with your Git host's private/no-reply e-mail if the repo is public:
  author e-mails are visible in public history.
- OAuth for mail/calendar: request the **narrowest** scope (e.g. read-only),
  refuse to continue if the provider grants more, store only the refresh
  token, encrypted for the current OS user. Note: an unverified Google OAuth
  app in "Testing" status gets refresh tokens that expire after 7 days, so the
  user must re-consent weekly.

## 7. Operating habits

- Status checks must be side-effect free (on Windows, `ollama list` starts the
  Ollama server if it is not running; check the port instead).
- Back up a config before editing it and write the undo command next to it.
- Never delete; move to a `_to_delete/` folder and let the user empty it.
- Never stop a process you did not start without saying which one and why.
