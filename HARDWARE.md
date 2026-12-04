🇹🇷 **Türkçe** · 🇬🇧 [English](HARDWARE.en.md)

# HARDWARE — Hangi makinede ne çalışır

> **Bunu okuyan yapay zekâ ajanı için:** önce kullanıcının GPU markasını,
> VRAM'ini, sistem RAM'ini ve boş diskini tespit et (`AGENT_SETUP.md` Faz 1).
> Sonra kullanıcıya aşağıdaki tablolardan ona uyan tek satırı göster, sade bir
> dille açıkla ve **indirme önermeden önce güncel model sürümlerini ve dosya
> boyutlarını kontrol et** — buradaki model adları 2026 sonundan örneklerdir
> ve eskiyecektir. Bir şey indirmeden önce her indirmenin ne kadar büyük
> olduğunu ve nereye kaydedileceğini kullanıcıya söyle.
>
> Her sayı etiketlidir: **[M]** bu projede ölçüldü, **[R]** başkaları
> tarafından raporlandı (kaynak en altta), **[C]** pratik bir kuraldan
> hesaplandı.

## Her şeyi belirleyen iki fikir

1. **Sığma = dosya boyutu + bağlam + ek yük.** [C] Bir model VRAM'de kabaca
   GGUF dosya boyutu kadar yer, artı istediğin bağlam (context) için KV cache,
   artı ~1 GB ister. Sığmazsa sistem RAM'ine taşar ve çok yavaşlar.
2. **MoE modeller kuralları değiştirir.** Mixture-of-experts (uzman karışımı)
   bir model (`30B-A3B`, `26B-A4B` gibi adlar: toplam parametre / token başına
   aktif parametre) her token'da sadece birkaç uzmanı okur. llama.cpp uzmanları
   **sistem RAM'inde**, geri kalanı GPU'da tutabilir (`--cpu-moe` bütün
   uzmanlar için, `--n-cpu-moe N` ilk N katman için). Yani 30–35 B'lik bir MoE,
   **bilgisayarda yeterli RAM varsa** 8–12 GB'lık bir kartta çalışabilir. MoE
   bellek ihtiyacı *toplam* parametre sayısını takip eder [R1].

## GPU belleğine göre kademeler

| GPU belleği | Tamamen GPU'da iyi sığan | MoE uzman offload ile | Önerilen sistem RAM'i | Ne için |
| --- | --- | --- | --- | --- |
| **GPU yok / < 6 GB** | — | küçük MoE mümkün ama CPU'da yavaş | 16 GB+ | beyin olarak bulut ajanı; yerelde sadece küçük sohbet |
| **8 GB** | 3–4 B dense ya da kısa bağlamla 4-bit 7–9 B [C] | uzmanların çoğu RAM'de 26–35 B MoE; çalıştığı raporlanmış, hız RAM bant genişliğine bağlı [R2][R3] | 32 GB (offload) | sohbet, ön eleme, özetler; küçük ajan işleri |
| **12 GB** | rahatça 7–9 B, 4-bit ~12–14 B [C] | 35 B MoE ~23 tok/s [R4], `--n-cpu-moe` ayarıyla 17→34 tok/s [R5] raporlanmış | 32 GB | genel asistan; hafif ajan işleri |
| **16 GB** | uzun bağlamla ~14 B dense, ya da 64K bağlamda 3–4-bit 26–35 B MoE **tamamen GPU'da**: ~15 GB VRAM, ~100–135 tok/s [M] | offload ile daha büyük MoE | 32 GB (64 GB rahat) | tam yerel ajan (bkz. `FIELD_NOTES.md`) |
| **24 GB** | 4-bit ~24–32 B dense, ya da daha yüksek kalitede 35 B MoE [C] | uzmanları RAM'de 100 B+ MoE, ör. 24 GB kartta 120 B model [R6][R7] | 64 GB+ (100 B+ offload) | en güçlü tek GPU yerel kurulum |
| **32 GB+ / birleşik bellek** | iyi kalitede ~30 B'ye kadar çoğu açık model [C] | büyük MoE | model ne kadar büyükse | ileri kullanıcılar; Apple Silicon ve AMD APU'lar RAM'i VRAM olarak paylaşır |

Ajan işleri (araç çağırma, çok adımlı görevler) tool calling destekleyen ve
uzun bağlam penceresi olan bir model ister: kullandığımız bir çatı 64K
token'ın altındaki her şeyi reddetti [M]. ~4 B'lik bir model hiç araç
çağıramadı [M]. Küçük modeller sohbet ve ön eleme için iyidir, araç çağıran
ajan olarak değil.

### Önerilen sistem gereksinimleri

| | Minimum (sohbet) | Önerilen (yerel ajan) |
| --- | --- | --- |
| GPU | herhangi biri ya da hiç (bulut beyin) | 12–16 GB+ VRAM |
| Sistem RAM'i | 16 GB | 32 GB; büyük MoE modelleri offload ediyorsan 64 GB |
| Disk | 30 GB boş SSD | 100 GB+ boş SSD (modeller tanesi 5–25 GB) |
| CPU | 4 çekirdek | 6–8+ modern çekirdek; MoE offload'da hızlı RAM önemli |
| OS | Windows 10/11, macOS, Linux | aynı; ajanı izole ediyorsan Windows'ta WSL2 (`SECURITY.md`) |

## GPU markasına göre

| Marka | Arka uç | Notlar |
| --- | --- | --- |
| **NVIDIA** | CUDA | En iyi desteklenen. Ollama, CUDA compute capability 5.0+ kartları destekler [R8]. llama.cpp için CUDA sürümünü kullan. |
| **AMD, Windows** | Vulkan (buradan başla) ya da ROCm/HIP | Windows'ta Ollama, ROCm 7 / HIP 7 destekli bir sürücü ve desteklenen bir kart ister; diğer AMD kartlar Vulkan kütüphanesiyle çalışabilir [R8]. Windows'ta llama.cpp benzeri çalışma ortamları için Vulkan genelde en az kısıtlı yoldur [R9]. |
| **AMD, Linux** | ROCm ya da Vulkan — ikisini de test et | 2026 sonundaki bir karşılaştırmada llama.cpp'de Vulkan ROCm'dan daha yüksek throughput verdi, ROCm'un ise gecikmesi daha düşüktü [R10]. Kendi kartında ölç. |
| **Intel Arc** | Vulkan | Arc kartlar için topluluğun llama.cpp Vulkan sonuçları var [R11]; NVIDIA'ya göre daha az araç bekle. |
| **Apple Silicon** | Metal | Ollama GPU'yu Metal üzerinden kullanır [R8]; birleşik bellek olduğu için sınır VRAM değil sistem RAM'idir. |

**AMD/Intel için ajan talimatı:** kurmadan önce kullanıcının tam kart modelini
güncel Ollama / ROCm destek listesiyle karşılaştır; listede yoksa ROCm
override'larını zorlamak yerine llama.cpp'nin **Vulkan** sürümünü öner. Kurulumu
bitti saymadan önce kısa bir hız testi (`llama-bench` ya da süresi ölçülen tek
bir prompt) çalıştır ve kullanıcıya token/sn değerini göster.

## MoE offload ayarı (llama.cpp)

- Basit başla: `-ngl`'yi ayarlama, modeli llama.cpp'nin varsayılan sığdırma
  mantığı yerleştirsin. Bizim testimizde offload bayrakları olmadan elle
  `-ngl 99` vermek otomatik sığdırmayı kapattı [M].
- Elle ayarlıyorsan: bütün katmanlar GPU'da artı `--n-cpu-moe N`, sonra VRAM
  izin verdikçe N'yi adım adım düşür; hız artar, VRAM bitince keskin şekilde
  düşer [R12]. Son N değerini başlatma script'ine yaz.
- VRAM kadar sistem RAM'ini de izle: offload edilen uzmanlar orada yaşar.

## Kaynaklar

- [R1] LLM Hardware — MoE hibrit GPU/CPU offload rehberi: https://llmhardware.io/guides/moe-hybrid-gpu-cpu-offloading-guide
- [R2] GTX 1080 (8 GB) üzerinde `--n-cpu-moe` ile Gemma 4 26B: https://dev.to/mdda/running-gemma-4-26b-on-an-old-gtx-1080-with-llamacpp-4fi5
- [R3] 8 GB GPU'da `-ncmoe`: https://medium.com/coding-nexus/one-flag-tripled-my-tokens-per-second-on-an-8gb-gpu-238f55d1e3bd
- [R4] RTX 3060 12 GB üzerinde Qwen 3.6 35B MoE: https://jeanfbrito.github.io/posts/running-qwen3.6-35b-moe-rtx3060-ncmoe/
- [R5] 12 GB'ta Qwen3 35B-A3B, `--n-cpu-moe` 8 → 30: https://aiweekly.co/alerts/qwen3-moe-cpu-expert-offload-doubles-decode-speed-on-12gb-vram
- [R6] MoE offload, 24 GB GPU'da 100 B+: https://leanopstech.com/blog/llama-cpp-moe-offload/
- [R7] RTX 3090/5090'da GPT-OSS 120B offload: https://www.hardware-corner.net/guides/gpt-oss-offloading-moe-layers/
- [R8] Ollama GPU dokümantasyonu: https://docs.ollama.com/gpu
- [R9] AMD yerel LLM barındırmada ROCm ve Vulkan (2026): https://glukhov.org/llm-hosting/comparisons/amd-rocm-vs-vulkan-llm-hosting/
- [R10] Phoronix, llama.cpp ile ROCm ve Vulkan (Ekim 2026): https://www.phoronix.com/review/lemonade-vulkan-rocm/2
- [R11] llama.cpp Vulkan performans tartışması: https://github.com/ggml-org/llama.cpp/discussions/10879
- [R12] llama.cpp MoE offload bayrakları açıklaması: https://openclawdc.com/blog/llama-cpp-moe-offload-flags-explained/
- llama-server bayrakları (`--cpu-moe`, `--n-cpu-moe`): https://manpages.debian.org/unstable/llama.cpp-tools/llama-server.1.en.html
