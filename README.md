<div align="center">

<img src="assets/banner.svg" alt="JARVIS // LOCAL AGENT — blueprint.init --local-first --agent-ready" width="100%">

![read_by](https://img.shields.io/badge/read__by-AI__agents-00ff41?style=flat-square&labelColor=000000)
![mode](https://img.shields.io/badge/mode-local__first-00ff41?style=flat-square&labelColor=000000)
![os](https://img.shields.io/badge/os-win%20%7C%20mac%20%7C%20linux-00ff41?style=flat-square&labelColor=000000)
![gpu](https://img.shields.io/badge/gpu-0%20to%2024GB%2B-00ff41?style=flat-square&labelColor=000000)
![status](https://img.shields.io/badge/status-blueprint-00ff41?style=flat-square&labelColor=000000)

```text
> wake up.
> your machine can run its own assistant.
> follow the runbook.
```

[`quick_start`](#_-quick_start) · [`architecture`](#_-architecture) · [`hardware`](#_-hardware) · [`security`](#_-security) · [`faq`](#_-faq) · [`türkçe`](#_-türkçe)

</div>

---

## `>_` whoami

This repo is not an app you install. It is a **runbook that your AI coding
agent reads and executes with you**: it scans your machine, interviews you,
picks a stack that fits your hardware, and installs it step by step —
warning you before every change.

You end up with a **Jarvis**: a dashboard and voice assistant on `localhost`,
backed by a local model (or your cloud agent), growing one verified
capability at a time.

```text
[ ok ] no personal settings inside
[ ok ] every username / folder / key is a placeholder:  <your-username>
[ ok ] the agent asks you for each one
```

## `>_` quick_start

```text
$ open your AI coding agent         # Claude Code, Cursor, Copilot CLI, ...
$ give it this repo
$ paste:

  Read AGENT_SETUP.md in this repo and follow it. Interview me, inspect my
  system, and set up my local Jarvis step by step. Warn me before every
  change and ask me for any personal value instead of guessing it.

$ answer, approve, test in your browser
```

A working v1 is a local server plus a dashboard. Everything else comes
later, one step at a time.

## `>_` architecture

```text
   ┌──────────┐  voice / text   ┌──────────────┐
   │   YOU    │ ──────────────> │  DASHBOARD   │
   └──────────┘                 │  localhost   │
   ┌──────────┐      bot        └──────┬───────┘
   │  PHONE   │ ──────────────┐        │
   └──────────┘               v        v
                        ┌─────────────────────┐        ┌──────────────────────┐
                        │    LOCAL BRIDGE     │──────> │ BRAIN                │
                        │    127.0.0.1        │        │  local: llama.cpp /  │
                        │    approvals gate   │        │         Ollama       │
                        └──┬───────────────┬──┘        │  hard:  cloud agent  │
                           │               │           └──────────────────────┘
                           v               v
                    ┌────────────┐  ┌─────────────────────────────┐
                    │ VOICE OUT  │  │ ISOLATED AGENT (own distro) │
                    │ TTS        │  │ read-only tools · 1 folder  │
                    └────────────┘  │ writes -> your approval     │
                                    └─────────────────────────────┘
```

```text
PHASE  TASK                       WHAT THE AGENT DOES WITH YOU
─────  ─────────────────────────  ─────────────────────────────────────────────
 0     ground_rules               localhost only · env secrets · read-only first
 1     detect                     OS · GPU vendor · VRAM · RAM · disk — no guessing
 2     interview                  purpose · interface · language · read/write scope
 3     recommend                  one stack + one alternative, sized to your machine
 4     install_and_verify         model server > bridge > prompt > voice > 1-click start
 5     grow                       connectors · memory · phone · isolation, one at a time
 6     handoff                    README · "what we chose and why" · REVERT.md
```

Full runbook → [`AGENT_SETUP.md`](AGENT_SETUP.md)

## `>_` hardware

```text
GPU MEMORY      EXPECT
──────────────  ──────────────────────────────────────────────────────────────
none / <6 GB    cloud agent as the brain; local only for tiny chat
8 GB            small models for chat; bigger MoE with experts offloaded to RAM
12 GB           solid assistant; ~35B MoE reported at ~20–35 tok/s with offload
16 GB           full local agent: 26–35B MoE @ 64K ctx, ~100–135 tok/s [measured]
24 GB+          strongest single GPU; 100B+ MoE with RAM offload
```

NVIDIA · AMD · Intel · Apple, system requirements and sources →
[`HARDWARE.md`](HARDWARE.md)

## `>_` security

```text
[!] local models follow polite hidden instructions
    20 / 24 runs obeyed a request planted in a web page — even with a guard line.
    approvals, not prompts, are the real control.

[!] reading != acting
    an agent that reads web / mail / messages gets no write, send or delete tools.

[!] isolate the agent
    own WSL distro · one mounted folder · no Windows programs · no admin rights
    + an acceptance test you run yourself.

[!] test by trying the forbidden thing
    against a known-bad setup first.
```

Details → [`SECURITY.md`](SECURITY.md) · measured notes → [`FIELD_NOTES.md`](FIELD_NOTES.md)

## `>_` tree

```text
.
├── AGENT_SETUP.md        the runbook your AI agent follows
├── HARDWARE.md           tiers by GPU memory and vendor, system requirements
├── SECURITY.md           rules for agents that read untrusted text
├── FIELD_NOTES.md        measured results and pitfalls (16 GB GPU, Nov 2026)
├── SYSTEM_PROMPT.md      persona template with placeholders
├── assets/               banner
└── scripts/
    ├── wsl-isolation/    locked-down WSL distro + acceptance test (Windows)
    └── secret-scan/      pre-commit scan for real secrets (PowerShell + bash)
```

## `>_` faq

<details>
<summary><code>do I need a GPU?</code></summary>

No. Without a GPU the blueprint uses your existing cloud AI agent as the
brain and keeps the dashboard, voice and tools local.
</details>

<details>
<summary><code>does my data leave my computer?</code></summary>

Only if you choose cloud parts (a cloud model or cloud voice). Everything
runs on `127.0.0.1` by default and nothing is exposed to the internet.
</details>

<details>
<summary><code>I have an AMD card. will it work?</code></summary>

Usually yes. On Windows the llama.cpp **Vulkan** build is the least
restrictive start; Ollama on AMD needs a supported card and driver. The agent
checks your exact card first — see `HARDWARE.md`.
</details>

<details>
<summary><code>is this windows-only?</code></summary>

The runbook covers Windows, macOS and Linux. The isolation scripts are for
Windows + WSL; on Linux/macOS use a separate user, container or VM with the
same rules from `SECURITY.md`.
</details>

<details>
<summary><code>which AI agent should run it?</code></summary>

Any coding agent that can read files and run commands with your approval.
The runbook is plain Markdown on purpose.
</details>

## `>_` contribute

Measured something on your own hardware? Open an issue or PR with your
numbers, tagged like the docs: **[M]** measured · **[R]** reported (with a
link) · **[C]** calculated. Keep personal data out of logs and screenshots.

## `>_` license

```text
[ -- ] not chosen yet
```

## `>_` changelog

```text
2026-12  hardware tiers · security rules · field notes · isolation + secret-scan
         templates · agent warns before every change · placeholders for personal values
2026-07  first version: machine-agnostic, agent-driven setup runbook
```

---

## `>_` türkçe

<details>
<summary><code>özeti aç</code></summary>

Bu repo kurulan bir uygulama değil; **yapay zekâ kod ajanınızın okuyup
sizinle birlikte uyguladığı bir kurulum rehberi.** Ajan bilgisayarınızı
inceler, ne istediğinizi sorar, donanımınıza uygun modeli ve araçları önerir
ve her adımda onayınızı alarak kurar.

**Başlamak için:** Claude Code, Cursor gibi bir ajanı kendi bilgisayarınızda
açın, bu repoyu verin ve yukarıdaki `quick_start` metnini yapıştırın.

- Kişisel ayar yok: kullanıcı adı, klasör, anahtar gibi değerleri ajan size sorar.
- Ekran kartınıza göre ne bekleyeceğiniz `HARDWARE.md` içinde.
- Web, e-posta veya mesaj okuyan ajanlar için güvenlik kuralları `SECURITY.md` içinde.
</details>

<div align="center">

```text
> end of transmission_
```

</div>
