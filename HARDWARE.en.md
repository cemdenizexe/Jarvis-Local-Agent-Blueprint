🇹🇷 [Türkçe](HARDWARE.md) · 🇬🇧 **English**

# HARDWARE — What runs on which machine

> **For the AI agent reading this:** detect the user's GPU vendor, VRAM, system
> RAM and free disk first (`AGENT_SETUP.en.md` Phase 1). Then show the user the one
> row below that matches, explain it in plain words, and **check current model
> releases and file sizes before recommending a download** — model names here
> are examples from late 2026 and will age. Tell the user how big each download
> is and where it will be stored before pulling anything.
>
> Every number is tagged: **[M]** measured by this project, **[R]** reported by
> others (source at the bottom), **[C]** calculated from a rule of thumb.

## Two ideas that decide everything

1. **Fit = file size + context + overhead.** [C] A model needs roughly its
   GGUF file size in VRAM, plus the KV cache for the context you want, plus
   ~1 GB. If it does not fit, it spills into system RAM and gets much slower.
2. **MoE models change the rules.** A mixture-of-experts model (names like
   `30B-A3B`, `26B-A4B`: total params / active params per token) only reads a
   few experts per token. llama.cpp can keep the experts in **system RAM** and
   the rest on the GPU (`--cpu-moe` for all experts, `--n-cpu-moe N` for the
   first N layers). So a 30–35 B MoE can run on a 8–12 GB card **if the PC has
   enough RAM**. MoE memory follows the *total* parameter count [R1].

## Tiers by GPU memory

| GPU memory | Good fit fully on GPU | With MoE expert offload | Suggested system RAM | Use it for |
| --- | --- | --- | --- | --- |
| **No GPU / < 6 GB** | — | small MoE possible but slow on CPU | 16 GB+ | cloud agent as the brain; local only for tiny chat |
| **8 GB** | 3–4 B dense, or 7–9 B at 4-bit with short context [C] | 26–35 B MoE with most experts in RAM; reported to run, speed depends on RAM bandwidth [R2][R3] | 32 GB (offload) | chat, triage, briefings; small agent tasks |
| **12 GB** | 7–9 B comfortably, ~12–14 B at 4-bit [C] | 35 B MoE reported at ~23 tok/s [R4] and 17→34 tok/s after tuning `--n-cpu-moe` [R5] | 32 GB | general assistant; light agent work |
| **16 GB** | ~14 B dense with long context, or a 26–35 B MoE at 3–4-bit **fully on GPU** at 64K context: ~15 GB VRAM, ~100–135 tok/s [M] | bigger MoE with offload | 32 GB (64 GB comfortable) | full local agent (see `FIELD_NOTES.en.md`) |
| **24 GB** | ~24–32 B dense at 4-bit, or 35 B MoE at higher quality [C] | 100 B+ MoE with experts in RAM, e.g. a 120 B model on a 24 GB card [R6][R7] | 64 GB+ (offload of 100 B+) | strongest single-GPU local setup |
| **32 GB+ / unified memory** | most open models up to ~30 B at good quality [C] | large MoE | as large as the model | power users; Apple Silicon and AMD APUs share RAM as VRAM |

Agent work (tool calls, multi-step tasks) needs a model that supports tool
calling and a long context window: one framework we used refused anything
under 64K tokens [M]. A ~4 B model could not call tools at all [M]. Small
models are fine for chat and triage, not as the tool-calling agent.

### Suggested whole-system requirements

| | Minimum (chat) | Recommended (local agent) |
| --- | --- | --- |
| GPU | any, or none (cloud brain) | 12–16 GB+ VRAM |
| System RAM | 16 GB | 32 GB; 64 GB if you offload large MoE models |
| Disk | 30 GB free SSD | 100 GB+ free SSD (models are 5–25 GB each) |
| CPU | 4 cores | 6–8+ modern cores; fast RAM matters for MoE offload |
| OS | Windows 10/11, macOS, Linux | same; WSL2 on Windows if you isolate the agent (`SECURITY.en.md`) |

## By GPU vendor

| Vendor | Backend | Notes |
| --- | --- | --- |
| **NVIDIA** | CUDA | Best supported. Ollama supports cards with CUDA compute capability 5.0+ [R8]. For llama.cpp use the CUDA build. |
| **AMD, Windows** | Vulkan (start here) or ROCm/HIP | Ollama on Windows needs a ROCm 7 / HIP 7-capable driver and a supported card; other AMD cards can work via its Vulkan library [R8]. For llama.cpp-style runtimes on Windows, Vulkan is generally the least restrictive route [R9]. |
| **AMD, Linux** | ROCm or Vulkan — test both | In a late-2026 comparison, Vulkan gave better throughput than ROCm in llama.cpp, while ROCm had lower latency [R10]. Benchmark your own card. |
| **Intel Arc** | Vulkan | Community llama.cpp Vulkan results exist for Arc cards [R11]; expect less tooling than NVIDIA. |
| **Apple Silicon** | Metal | Ollama uses the GPU through Metal [R8]; unified memory means system RAM is the limit, not VRAM. |

**Agent instructions for AMD/Intel:** check the user's exact card against the
current Ollama / ROCm support list before installing; if it is not listed,
offer the llama.cpp **Vulkan** build instead of forcing ROCm overrides. Run a
short speed test (`llama-bench` or one timed prompt) and show the user the
tokens/s before calling the setup done.

## Tuning MoE offload (llama.cpp)

- Start simple: leave `-ngl` unset and let llama.cpp's default fitting place
  the model. Passing `-ngl 99` by hand without offload flags turned off the
  automatic fitting in our test [M].
- If you tune by hand: all layers on GPU plus `--n-cpu-moe N`, then lower N
  step by step while VRAM allows; speed climbs, then drops sharply when VRAM
  runs out [R12]. Write the final N into the start script.
- Watch system RAM as well as VRAM: the offloaded experts live there.

## Sources

- [R1] LLM Hardware — MoE hybrid GPU/CPU offloading guide: https://llmhardware.io/guides/moe-hybrid-gpu-cpu-offloading-guide
- [R2] Gemma 4 26B on a GTX 1080 (8 GB) with `--n-cpu-moe`: https://dev.to/mdda/running-gemma-4-26b-on-an-old-gtx-1080-with-llamacpp-4fi5
- [R3] `-ncmoe` on an 8 GB GPU: https://medium.com/coding-nexus/one-flag-tripled-my-tokens-per-second-on-an-8gb-gpu-238f55d1e3bd
- [R4] Qwen 3.6 35B MoE on an RTX 3060 12 GB: https://jeanfbrito.github.io/posts/running-qwen3.6-35b-moe-rtx3060-ncmoe/
- [R5] Qwen3 35B-A3B, `--n-cpu-moe` 8 → 30 on 12 GB: https://aiweekly.co/alerts/qwen3-moe-cpu-expert-offload-doubles-decode-speed-on-12gb-vram
- [R6] MoE offload, 100 B+ on a 24 GB GPU: https://leanopstech.com/blog/llama-cpp-moe-offload/
- [R7] GPT-OSS 120B offloading on RTX 3090/5090: https://www.hardware-corner.net/guides/gpt-oss-offloading-moe-layers/
- [R8] Ollama GPU documentation: https://docs.ollama.com/gpu
- [R9] ROCm vs Vulkan for AMD local LLM hosting (2026): https://glukhov.org/llm-hosting/comparisons/amd-rocm-vs-vulkan-llm-hosting/
- [R10] Phoronix, ROCm vs Vulkan with llama.cpp (Oct 2026): https://www.phoronix.com/review/lemonade-vulkan-rocm/2
- [R11] llama.cpp Vulkan performance discussion: https://github.com/ggml-org/llama.cpp/discussions/10879
- [R12] llama.cpp MoE offload flags explained: https://openclawdc.com/blog/llama-cpp-moe-offload-flags-explained/
- llama-server flags (`--cpu-moe`, `--n-cpu-moe`): https://manpages.debian.org/unstable/llama.cpp-tools/llama-server.1.en.html
