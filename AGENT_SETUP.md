# AGENT_SETUP.md — Interactive Jarvis Setup Runbook

> **You are an AI coding agent reading this file on the user's machine.**
> Your job: interview the user, inspect their system, recommend a stack that
> fits their hardware and goals, and install it step by step — asking for
> approval before anything that writes, installs, or spends money.
>
> Follow the phases in order. Do not skip Phase 0 or Phase 1.
> Announce each phase to the user before starting it.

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
| GPU + VRAM | `nvidia-smi` (fallback: `Get-CimInstance Win32_VideoController`) | `nvidia-smi` / `system_profiler SPDisplaysDataType` |
| Free disk space | `Get-PSDrive` | `df -h` |
| Python | `python --version` | `python3 --version` |
| Node.js (optional) | `node --version` | `node --version` |
| Ollama installed? | `ollama --version` | `ollama --version` |
| Microphone/speakers | ask the user | ask the user |

**Record**: OS, VRAM (GB), RAM (GB), free disk (GB). These drive every later
recommendation. If `nvidia-smi` is missing and there is no discrete GPU,
treat the machine as **CPU-only / cloud-brain tier**.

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
2. Should the "brain" run fully local, fully cloud (via your existing AI
   agent subscription/CLI), or hybrid (local for chat, cloud for hard tasks)?

**Interface**
3. Browser dashboard, voice, or both?
4. Which language should Jarvis speak, and any persona preference (formal
   butler, casual, etc.)? (This feeds `SYSTEM_PROMPT.md`.)

**Boundaries**
5. Which folders/apps may Jarvis read? Which (if any) may it write to?
6. Any paid APIs you're willing to use (cloud TTS, cloud LLM), or free-only?

---

## Phase 3 — Recommend the stack

Combine Phase 1 hardware with Phase 2 answers. Use these tables, then present
**one recommended stack** plus one alternative, and let the user confirm.

### 3a. Brain (LLM backend) by VRAM

| Hardware tier | Recommended local model | Notes |
| --- | --- | --- |
| No GPU / < 6 GB VRAM | none — use cloud agent CLI as the brain | Local models will be slow; the bridge calls the user's agent CLI instead |
| 6–8 GB VRAM | small model, ~4–8 B params (e.g. `ollama pull` a current 7–8 B instruct model) | Quantized, fine for chat/briefings |
| 10–12 GB VRAM | ~8–14 B model | Good general assistant |
| 16 GB VRAM | ~14 B model (+ optional small vision model) | Sweet spot: quality vs. headroom |
| 24 GB+ VRAM | ~30 B class model or 14 B + vision + embeddings simultaneously | Fully local everything |

Check the current Ollama model library for up-to-date model names and sizes
before pulling — do not rely on memorized model names. Confirm the download
size against free disk space and ask before pulling.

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
| Text-to-speech | Browser `speechSynthesis` | Cloud TTS voice of user's choice (key in env var) |

Start with browser STT/TTS — zero install. Upgrade later only if the user
wants better voices.

### 3d. Interface (the bridge)

Minimal viable Jarvis = two pieces:
1. A small local HTTP server (Python stdlib or FastAPI) bound to
   `127.0.0.1` on a free port, with:
   - `GET /` → serves the dashboard HTML
   - `POST /ask` → forwards the text to the chosen brain (Ollama
     `http://127.0.0.1:11434/api/chat` or the user's agent CLI in print/pipe
     mode), returns the reply text
2. A single-page dashboard (`dashboard.html`) with a text box, a VOICE
   button (browser STT), and TTS playback of replies. Build/style it to the
   user's taste — this is the fun part; ask what look they want.

Keep user-editable data (numbers, log, ticker items) in a separate small
`data.js`-style file so the user can update content without touching code.

---

## Phase 4 — Install and verify (one step at a time)

For the confirmed stack, execute in this order, verifying each step:

1. **Ollama** (if local brain): install → `ollama --version` → set model
   path → pull model → test: `ollama run <model> "Say hello in one line."`
2. **Bridge server**: create project folder (ask where), write server +
   dashboard, start it, have the user open `http://127.0.0.1:<port>` and
   send one message. Note: microphone access requires `http://localhost`,
   not `file://`.
3. **System prompt**: copy `SYSTEM_PROMPT.md` template, fill in language,
   persona, and boundary answers from Phase 2, wire it into the bridge.
4. **Voice**: enable browser STT/TTS in the dashboard; test a round trip.
5. **Startup script**: a small script (`.cmd` / shell) that launches the
   server, so the user starts Jarvis with one double-click.

Stop here. This is the working v1. Ask the user to use it for a bit before
adding anything else.

---

## Phase 5 — Growth path (later sessions, in this order)

Follow the "read-only → write, one connector → two, verified → trusted" rule.

1. One **read-only MCP connector** relevant to the user's purpose
   (filesystem read, GitHub read, calendar read). Verify it.
2. A **skill/instruction file** for their most common recurring task.
3. **Memory**: embeddings + a local vector store for notes, if the user
   wants recall across sessions.
4. First **write-capable** connector, drafts-only where possible (e.g.
   email drafts, never auto-send).
5. **Automation**: recurring jobs behind an approval queue — nothing fires
   without the user confirming.
6. Optional: vision model for screenshots/UI questions, wake-word or
   clap-to-wake helper, niche tool MCPs (3D, video, DAW) — narrow scope,
   read-only first.

---

## Phase 6 — Handoff

Finish by generating for the user:
- A short `README` in their Jarvis folder: how to start, stop, and edit it.
- A "what we chose and why" summary (hardware tier, model, interface).
- The next three suggested steps from Phase 5, tailored to their answers.
