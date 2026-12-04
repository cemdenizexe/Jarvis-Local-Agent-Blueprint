🇹🇷 [Türkçe](AGENT_SETUP.md) · 🇬🇧 **English**

# AGENT_SETUP — Interactive Jarvis Setup Runbook

> **You are an AI coding agent reading this file on the user's machine.**
> Your job: interview the user, inspect their system, recommend a stack that
> fits their hardware and goals, and install it step by step — asking for
> approval before anything that writes, installs, or spends money.
>
> Follow the phases in order. Do not skip Phase 0 or Phase 1.
> Announce each phase to the user before starting it.
> Companion files: `HARDWARE.en.md` (what runs where), `SECURITY.en.md` (rules for
> agents that read untrusted text), `FIELD_NOTES.en.md` (measured pitfalls),
> `scripts/` (templates you fill in with the user's values).

---

## How to talk to the user (applies to every phase)

- **Speak the user's language.** Keep technical terms (port, token, model)
  as they are, and explain each one the first time in one sentence.
- **Warn before every setting.** Before you install, download, change an
  environment variable, open a port, or create a file outside the project,
  tell the user: what it is, why it is needed, how big/long it is, and how to
  undo it. Then wait for a clear "yes".
- **Never invent personal values.** Usernames, folders, drive letters, user
  IDs, bot names, e-mail addresses and API keys come **from the user**. In
  templates they appear as placeholders like `<your-username>`,
  `<your-agent-workspace>`, `<your-telegram-user-id>` — ask for each one and
  show the exact line where it will be written.
- **Secrets never go into chat, logs or git.** Ask the user to paste keys
  into an environment variable or a local `.env` file themselves; you only
  check that the variable is set (length, not value).
- **Show, don't claim.** After each step, show the evidence (version output,
  a test reply, a screenshot) and say plainly what was not verified.

---

## Phase 0 — Ground rules (read first, apply always)

- Never expose any local API to the internet. Bind to `127.0.0.1` only.
- Never write API keys or tokens into files in a repo. Use environment
  variables and add config files containing secrets to `.gitignore`.
- Start every capability **read-only**. Add write access only after the
  read-only version has been verified by the user.
- One new connector/tool at a time. Verify it works before adding the next.
- Ask for explicit approval before: installing software, downloading models
  (they are large), modifying environment variables, or creating accounts.
- Status checks must not change anything (e.g. on Windows `ollama list`
  starts the Ollama server — check the port instead).
- Before editing any config, make a backup and write the undo command into a
  `REVERT.md` in the user's Jarvis folder.
- Never delete files; move them to a `_to_delete/` folder for the user.
- If a step fails, show the exact error, propose 2–3 options, and let the
  user choose. Never loop on retries.

---

## Phase 1 — System detection

Detect the following and present a short summary table to the user before
proceeding. Use OS-appropriate commands.

| What | Windows (PowerShell) | macOS / Linux |
| --- | --- | --- |
| OS + version | `[System.Environment]::OSVersion` | `uname -a` / `sw_vers` |
| CPU + RAM | `Get-ComputerInfo` (CsProcessors, CsTotalPhysicalMemory) | `sysctl -n hw.memsize` / `free -h`, `lscpu` |
| GPU vendor + VRAM | NVIDIA: `nvidia-smi`. AMD/Intel: `Get-CimInstance Win32_VideoController` for the name — its `AdapterRAM` is capped at 4 GB, so confirm VRAM with the user or the vendor's tool | NVIDIA: `nvidia-smi`; AMD: `rocm-smi` or `lspci`; macOS: `system_profiler SPDisplaysDataType` |
| Free disk space | `Get-PSDrive` | `df -h` |
| Python | `python --version` | `python3 --version` |
| Node.js (optional) | `node --version` | `node --version` |
| Ollama installed? | `ollama --version` | `ollama --version` |
| WSL (Windows, optional) | `wsl --version`, `wsl -l -v` | — |
| Microphone/speakers | ask the user | ask the user |

**Record**: OS, GPU vendor, VRAM (GB), RAM (GB), free disk (GB). These drive
every later recommendation. No discrete GPU → **CPU-only / cloud-brain tier**.

---

## Phase 2 — Interview the user

Ask these questions one group at a time. Keep it conversational; do not dump
all questions at once. Summarize answers back before moving on.

**Purpose**
1. What do you mainly want Jarvis for? (pick any)
   - a) Daily briefings / personal dashboard
   - b) Coding assistant on your projects
   - c) Voice assistant around the house/desk
   - d) Content production helper (video, writing, research)
   - e) Home/PC automation (open apps, run scripts)
   - f) Phone access (e.g. a Telegram bot)
2. Should the "brain" run fully local, fully cloud (via your existing AI
   agent subscription/CLI), or hybrid (local for chat, cloud for hard tasks)?

**Interface**
3. Browser dashboard, voice, phone, or a mix?
4. Which language should Jarvis speak, and any persona preference (formal
   butler, casual, etc.)? (This feeds `SYSTEM_PROMPT.en.md`.)

**Boundaries**
5. Which folders/apps may Jarvis read? Which (if any) may it write to?
6. Will it read untrusted text (web pages, e-mail, chat messages)? If yes,
   explain `SECURITY.en.md` §1–2 in two sentences and plan isolation (Phase 5).
7. Any paid APIs you're willing to use (cloud TTS, cloud LLM), or free-only?

---

## Phase 3 — Recommend the stack

Combine Phase 1 hardware with Phase 2 answers. Present **one recommended
stack** plus one alternative, and let the user confirm.

### 3a. Brain (LLM backend)

Use the tier and vendor tables in **`HARDWARE.en.md`**. Then:

- Check the current model library (Ollama library, Hugging Face GGUF repos)
  for up-to-date names, sizes and **tool-calling support** — do not rely on
  memorized names. Confirm download size against free disk and ask first.
- If the user wants an *agent* (tools, multi-step tasks), pick a model with
  tool calling and enough context for the agent framework (some require
  ≥ 64K tokens). Small 3–4 B models are for chat and triage.
- Mixture-of-experts models with expert offload let 8–12 GB cards run much
  larger models if system RAM is sufficient (`HARDWARE.en.md`).
- Always send sampling parameters (temperature, top_p) explicitly; some
  OpenAI-compatible endpoints fall back to 1.0 / 1.0.

Routing rule (hybrid mode): local model for chat, planning, and short agent
tasks; cloud agent for heavy coding and complex decisions.

### 3b. Model storage location

Ask where large model files should live (prefer the drive with most free
space). On Windows set `OLLAMA_MODELS` to that path; on macOS/Linux use
`OLLAMA_MODELS` env var likewise. Ask before modifying environment variables.

### 3c. Voice

| Need | Free option | Paid option |
| --- | --- | --- |
| Speech-to-text | Browser Web Speech API (Chrome/Edge) or local Whisper | Cloud STT |
| Text-to-speech | Browser `speechSynthesis`, or a small local TTS model on CPU | Cloud TTS voice of user's choice (key in env var) |

Start with browser STT/TTS — zero install. For non-English voices, test the
user's real sentences before promising quality (`FIELD_NOTES.en.md`). Let the
user pick a voice by a blind A/B, not by name.

### 3d. Interface (the bridge)

Minimal viable Jarvis = two pieces:
1. A small local HTTP server bound to `127.0.0.1` on a free port (port in an
   env var, so a test copy can run next to the live one), with:
   - `GET /` → serves the dashboard HTML
   - `POST /ask` → forwards the text to the chosen brain (Ollama
     `http://127.0.0.1:11434/api/chat`, a llama.cpp server, or the user's
     agent CLI in print/pipe mode), returns the reply text **plus a small
     usage block** (model, time, tokens in/out, tokens/s)
   - Every `POST` accepts only `Content-Type: application/json` (CSRF guard,
     `SECURITY.en.md` §4).
   - Use a threaded server so status polling is never blocked by a slow
     answer; log dropped browser connections as one line, not a traceback.
2. A single-page dashboard (`dashboard.html`) with a text box, a VOICE
   button (browser STT), and TTS playback of replies. Build/style it to the
   user's taste — this is the fun part; ask what look they want. Show the
   usage block in small type under each reply.

Keep user-editable data (numbers, log, ticker items) in a separate small
`data.js`-style file so the user can update content without touching code.

### 3e. Phone channel (optional, e.g. Telegram)

- The user creates the bot themselves (BotFather) and puts the token in an
  env var or `.env` (mode 600). You never see or print the token.
- Ask for `<your-telegram-user-id>` and allow-list only that ID.
- **One token, one owner:** only one program may poll a bot token. Make
  Jarvis the hub; other tools report to Jarvis over localhost
  (`SECURITY.en.md` §5).

---

## Phase 4 — Install and verify (one step at a time)

For the confirmed stack, execute in this order, verifying each step:

1. **Model server** (if local brain): Ollama, or llama.cpp for MoE offload →
   version check → set model path → pull model → one test prompt, and show
   the user tokens/s.
2. **Bridge server**: create project folder (ask where: `<your-jarvis-folder>`),
   write server + dashboard, start it, have the user open
   `http://127.0.0.1:<port>` and send one message. Microphone access requires
   `http://localhost`, not `file://`.
3. **System prompt**: copy `SYSTEM_PROMPT.en.md` template, fill in language,
   persona, and boundary answers from Phase 2, wire it into the bridge.
4. **Voice**: enable browser STT/TTS in the dashboard; test a round trip.
5. **Startup script**: a small script (`.cmd` / shell) that launches the
   server (and the model server, if any) with one double-click. Tests that
   import the bridge must set the same env vars as this script, or they may
   load a different (bigger) model.

Stop here. This is the working v1. Ask the user to use it for a bit before
adding anything else.

---

## Phase 5 — Growth path (later sessions, in this order)

Follow the "read-only → write, one connector → two, verified → trusted" rule.

1. One **read-only MCP connector** relevant to the user's purpose
   (filesystem read, GitHub read, calendar read). Verify it.
2. A **skill/instruction file** for their most common recurring task.
3. **Before any agent reads untrusted text** (web, mail, chat):
   - isolate it (`scripts/wsl-isolation/` on Windows), run the acceptance
     test, and show the user the PASS lines;
   - give it read-only tools; every write goes through a human approval;
   - mail: narrowest read-only OAuth scope, refresh token encrypted for the
     OS user; tell the user that an unverified Google app in "Testing" status
     must be re-approved every 7 days.
4. **Memory**: embeddings + a local vector store for notes, if the user
   wants recall across sessions.
5. First **write-capable** connector, drafts-only where possible (e.g.
   email drafts, never auto-send).
6. **Automation**: recurring jobs behind an approval queue — nothing fires
   without the user confirming.
7. Optional: vision model for screenshots/UI questions, wake-word or
   clap-to-wake helper, niche tool MCPs (3D, video, DAW) — narrow scope,
   read-only first.
8. **Secret scan before commits** if the user keeps their Jarvis in git
   (`scripts/secret-scan/`).

UI changes in later sessions: one change per round, keep a copy of the
previous version for comparison, and respect the OS "reduce motion" setting.

---

## Phase 6 — Handoff

Finish by generating for the user:
- A short `README` in their Jarvis folder: how to start, stop, and edit it.
- A "what we chose and why" summary (hardware tier, model, interface).
- `REVERT.md`: every change made to their system and how to undo it.
- The next three suggested steps from Phase 5, tailored to their answers.
