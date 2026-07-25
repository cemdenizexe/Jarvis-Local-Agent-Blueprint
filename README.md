# Jarvis Local Agent Blueprint

A reusable, machine-agnostic blueprint for building your own local "Jarvis"
assistant: a voice/browser interface backed by a local LLM, with optional
cloud fallback, TTS, memory, and MCP tool connections.

This repo is designed to be **read by an AI agent** (Claude Code, Cursor,
Copilot CLI, etc.), not just by humans.

## How to use this repo

1. Open your AI coding agent on your own computer.
2. Point it at this repository and say:

   > Read AGENT_SETUP.md in this repo and follow it. Interview me, inspect my
   > system, and set up my local Jarvis step by step.

3. The agent will detect your hardware, ask you a few questions about your
   goals, recommend the right models and tools for **your** machine, and
   install everything with your approval at each step.

## Target architecture

```
Browser / voice UI  ->  local bridge (HTTP server)  ->  LLM backend
                                                        |- local: Ollama + open model
                                                        '- cloud: your agent CLI / API
Reply  ->  TTS (local, cloud, or browser speech)  ->  speakers
```

Every component is optional and swappable. The blueprint scales from
"CPU-only laptop using a cloud agent as the brain" up to "24 GB GPU running
everything locally".

## What's inside

| File | Purpose |
| --- | --- |
| `AGENT_SETUP.md` | The interactive runbook your AI agent follows: system detection, interview questions, model selection tables, install steps, security gates. |
| `SYSTEM_PROMPT.md` | A customizable system prompt template for your Jarvis persona. |

## Core principles

- **Detect, don't assume.** The agent inspects OS, GPU, VRAM, RAM, and disk
  before recommending anything.
- **Ask, then act.** Purpose shapes the stack: a coding assistant, a home
  dashboard, and a content-production copilot need different tools.
- **Read-only first.** Every capability starts read-only. Write access,
  connectors, and automation are added one at a time, verified, then trusted.
- **Local by default, localhost only.** No API exposed to the internet, no
  keys committed to the repo, secrets live in environment variables.
