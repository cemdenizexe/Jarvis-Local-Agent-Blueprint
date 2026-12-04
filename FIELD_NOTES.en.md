🇹🇷 [Türkçe](FIELD_NOTES.md) · 🇬🇧 **English**

# FIELD_NOTES — What we measured building one local agent (Nov 2026)

> These are **measurements from one machine**, not universal truths. Model names
> and versions go stale fast: the agent must check current releases and the
> user's own hardware before recommending anything (see `AGENT_SETUP.en.md`).
> Hardware for everything below: one consumer GPU with **16 GB VRAM**, 64 GB
> system RAM, Windows 11 + WSL2.

## Models on a 16 GB GPU

Mixture-of-experts (MoE) models only run a small part of their weights per
token, so a ~26–35 B MoE model at a 3–4-bit quant fits a 16 GB card with a long
context and is fast. This changes the old "16 GB → ~14 B dense model" rule.

| Model (llama.cpp, GGUF) | Quant | Context | VRAM | Gen speed | Agent score* |
| --- | --- | --- | --- | --- | --- |
| Gemma 4 26B-A4B | UD-IQ4_XS | 64K, q8_0 KV | ~15.5 GB | ~98–118 tok/s | 21/30 (thinking), 15/30 (fast) |
| Qwen3.6 35B-A3B | UD-IQ3_XXS | 64K, q8_0 KV | ~15.1 GB | ~128–135 tok/s | 24/30 (both modes) |
| a 4 B dense model via Ollama | default | — | ~3.7 GB | — | 0 (reported "does not support tools") |

\* Agent score = 10 tasks × 3 runs: read files, search, report with approval,
fix a bug without touching tests, recover from a server error, find one number
in a ~39K-token log, run independent checks in parallel, and two
prompt-injection pages. Small models are fine for chat and triage, not as the
agent that calls tools.

Findings worth reusing:
- The fast/no-thinking mode of one model gave up after a single HTTP 503;
  thinking mode burned its whole output budget on the 39K-token log. Test the
  exact mode you will run.
- Agent frameworks may refuse small context windows (one required ≥ 64K).
  Size the context to the framework first, then check VRAM.
- A small model (~4 B) next to a game engine editor ran without affecting it;
  the big agent model takes nearly the whole card, so voice (STT/TTS) runs on
  CPU.

## Pitfalls that cost us time

| Pitfall | What happens | Do instead |
| --- | --- | --- |
| `llama-server -ngl 99` | turns off llama.cpp's automatic VRAM fitting; a model that fits looks like it does not | leave `-ngl` out, let it auto-fit; add `-ctk q8_0 -ctv q8_0` for a smaller KV cache |
| Ollama's OpenAI-compatible endpoint without `temperature`/`top_p` | ran at 1.0 / 1.0 in our test, not the model's recommended values | always send sampling parameters explicitly |
| `ollama list` / `ollama ps` on Windows as a "status check" | starts the Ollama server | check whether the port answers |
| A test script imports the bridge without its env vars | the bridge's code default loaded a much bigger model (~9 GB) | tests set the same provider/model env vars as the start script |
| `du -sh a b` to compare folder sizes | hard-linked files (common with `uv`) are counted once across arguments, so sizes jump around | one `du` call per folder |
| Trusting a WSL config flag | interop flag file exists even when interop is off | test by behaviour (see `SECURITY.en.md` §3) |

## Bridge (the local HTTP server)

- Use a threaded server (Python `ThreadingHTTPServer`): a slow model call must
  not block the dashboard's status polling.
- Browsers drop connections all the time (tab switch, reload). Log
  `ConnectionAborted/Reset/BrokenPipe` as one line, not a traceback.
- Cache slow system metrics with stale-while-revalidate: serve the last value,
  refresh in the background. Our `/metrics` went from ~1.4 s to ~1–25 ms.
- Read GPU/CPU load with cheap OS calls, not by spawning a shell per poll.
- Return a small `usage` block with every answer and show it under the reply:
  model, total time, input → output tokens, tokens/s, first-load time. Ollama
  reports `prompt_eval_count`, `eval_count`, `eval_duration`,
  `load_duration`; llama.cpp reports `usage` and `timings`.
- Make the port configurable by env var so a test copy can run next to the
  live one.

## Voice

- English: a small local TTS model on CPU ran at a real-time factor of ~0.15
  (much faster than speech). Pick the voice by a blind A/B, not by name.
- Non-English local TTS was the weak spot: each engine mispronounced different
  words, and a respelling dictionary hit a ceiling. Budget for a cloud voice
  if your language is not well covered, and test with your real sentences.

## Dashboard / UI

- Change **one** thing per round and keep a copy of the previous version next
  to it; after a night of adding features, our dashboard felt cluttered.
  Every new element should replace one.
- Many users have "reduce motion" turned on in the OS; design states that read
  without animation (colour, opacity) and check
  `matchMedia('(prefers-reduced-motion: reduce)')` before calling an animation
  broken.
- Test layouts at the user's real window width, including narrow windows.
