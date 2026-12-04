# Jarvis Local Agent Blueprint

A reusable, machine-agnostic blueprint for building your own local "Jarvis"
assistant: a voice/browser interface backed by a local LLM, with optional
cloud fallback, TTS, memory, MCP tool connections and a phone channel.

This repo is designed to be **read by an AI agent** (Claude Code, Cursor,
Copilot CLI, etc.), not just by humans.

## How to use this repo

1. Open your AI coding agent on your own computer.
2. Point it at this repository and say:

   > Read AGENT_SETUP.md in this repo and follow it. Interview me, inspect my
   > system, and set up my local Jarvis step by step. Warn me before every
   > change and ask me for any personal value instead of guessing it.

3. The agent will detect your hardware, ask you a few questions about your
   goals, recommend the right models and tools for **your** machine, and
   install everything with your approval at each step.

Nothing in this repo contains anyone's personal settings: every username,
folder, ID or key appears as a placeholder like `<your-username>`, and the
agent asks you for it.

## Target architecture

```
Browser / voice UI / phone  ->  local bridge (HTTP, 127.0.0.1)  ->  LLM backend
                                     |                               |- local: Ollama or llama.cpp + open model
                                     |                               '- cloud: your agent CLI / API
                                     '- optional: isolated agent (own WSL distro, read-only tools)
Reply  ->  TTS (local, cloud, or browser speech)  ->  speakers
```

Every component is optional and swappable. The blueprint scales from
"CPU-only laptop using a cloud agent as the brain" up to "24 GB GPU running
everything locally".

## What's inside

| File | Purpose |
| --- | --- |
| `AGENT_SETUP.md` | The interactive runbook your AI agent follows: how to talk to you, system detection, interview, stack choice, install steps, security gates. |
| `HARDWARE.md` | What runs on which machine: tiers for 8 / 12 / 16 / 24 GB+ GPUs, NVIDIA vs AMD vs Intel vs Apple, recommended system requirements, MoE offload. |
| `SECURITY.md` | Rules for agents that read web pages, mail or messages: prompt injection (measured), isolation, approvals, CSRF, one-bot-one-listener, secrets. |
| `FIELD_NOTES.md` | Measured results and pitfalls from building one local agent on a 16 GB GPU (Nov 2026). |
| `SYSTEM_PROMPT.md` | A customizable system prompt template for your Jarvis persona. |
| `scripts/wsl-isolation/` | Templates: create a locked-down WSL distro for the agent and an acceptance test (Windows). |
| `scripts/secret-scan/` | Pre-commit scanner for your real secret values and common token shapes (PowerShell + bash). |

## Core principles

- **Detect, don't assume.** The agent inspects OS, GPU, VRAM, RAM, and disk
  before recommending anything, and checks current model releases.
- **Ask, then act.** Purpose shapes the stack, and every change is announced
  with what it does and how to undo it.
- **Read-only first.** Every capability starts read-only. Write access,
  connectors, and automation are added one at a time, verified, then trusted.
- **Reading untrusted text ≠ acting.** An agent that reads web pages, mail or
  messages gets no write/send/delete tools; actions go through your approval.
- **Test security by trying the forbidden thing,** against a known-bad case
  first.
- **Local by default, localhost only.** No API exposed to the internet, no
  keys committed to the repo, secrets live in environment variables.

## Changelog

- **2026-12** — Added `HARDWARE.md`, `SECURITY.md`, `FIELD_NOTES.md` and
  `scripts/`; `AGENT_SETUP.md` now tells the agent how to warn the user and
  use placeholders, covers GPU vendors, MoE models, a phone channel, bridge
  hardening and agent isolation.
- **2026-07** — First version: machine-agnostic, agent-driven setup runbook.
