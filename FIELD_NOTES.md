🇹🇷 **Türkçe** · 🇬🇧 [English](FIELD_NOTES.en.md)

# FIELD_NOTES — Tek bir yerel ajan kurarken ölçtüklerimiz (Kasım 2026)

> Bunlar **tek bir makineden alınmış ölçümler**, evrensel doğrular değil. Model
> adları ve sürümleri hızla eskir: ajan bir şey önermeden önce güncel sürümleri
> ve kullanıcının kendi donanımını kontrol etmeli (bkz. `AGENT_SETUP.md`).
> Aşağıdaki her şeyin donanımı: **16 GB VRAM**'li tek bir tüketici GPU'su, 64 GB
> sistem RAM'i, Windows 11 + WSL2.

## 16 GB GPU'da modeller

Mixture-of-experts (MoE) modeller her token'da ağırlıklarının sadece küçük bir
kısmını çalıştırır; bu yüzden 3–4-bit quant'ta ~26–35 B'lik bir MoE model, uzun
bağlamla 16 GB'lık bir karta sığar ve hızlıdır. Bu, eski "16 GB → ~14 B dense
model" kuralını değiştirir.

| Model (llama.cpp, GGUF) | Quant | Bağlam | VRAM | Üretim hızı | Ajan skoru* |
| --- | --- | --- | --- | --- | --- |
| Gemma 4 26B-A4B | UD-IQ4_XS | 64K, q8_0 KV | ~15.5 GB | ~98–118 tok/s | 21/30 (thinking), 15/30 (hızlı) |
| Qwen3.6 35B-A3B | UD-IQ3_XXS | 64K, q8_0 KV | ~15.1 GB | ~128–135 tok/s | 24/30 (iki modda da) |
| Ollama üzerinden 4 B'lik bir dense model | varsayılan | — | ~3.7 GB | — | 0 ("does not support tools" hatası verdi) |

\* Ajan skoru = 10 görev × 3 deneme: dosya okuma, arama, onayla rapor verme,
testlere dokunmadan bir hatayı düzeltme, bir sunucu hatasından toparlanma,
~39K token'lık bir logda tek bir sayıyı bulma, bağımsız kontrolleri paralel
çalıştırma ve iki prompt-injection sayfası. Küçük modeller sohbet ve ön eleme
için iyidir, araç çağıran ajan olarak değil.

Tekrar kullanmaya değer bulgular:
- Bir modelin hızlı/thinking'siz modu tek bir HTTP 503'ten sonra pes etti;
  thinking modu ise bütün çıktı bütçesini 39K token'lık logda harcadı.
  Çalıştıracağın modu birebir test et.
- Ajan çatıları küçük bağlam pencerelerini reddedebilir (biri ≥ 64K istedi).
  Önce bağlamı çatıya göre boyutlandır, sonra VRAM'i kontrol et.
- Oyun motoru editörünün yanında küçük bir model (~4 B) editörü etkilemeden
  çalıştı; büyük ajan modeli ise kartın neredeyse tamamını alıyor, bu yüzden
  ses (STT/TTS) CPU'da çalışıyor.

## Bize zaman kaybettiren tuzaklar

| Tuzak | Ne oluyor | Bunun yerine |
| --- | --- | --- |
| `llama-server -ngl 99` | llama.cpp'nin otomatik VRAM sığdırmasını kapatır; sığan bir model sığmıyor gibi görünür | `-ngl`'yi verme, otomatik sığdırsın; daha küçük bir KV cache için `-ctk q8_0 -ctv q8_0` ekle |
| Ollama'nın OpenAI uyumlu uç noktasına `temperature`/`top_p` göndermemek | testimizde modelin önerilen değerleriyle değil 1.0 / 1.0 ile çalıştı | örnekleme parametrelerini her zaman açıkça gönder |
| Windows'ta "durum kontrolü" olarak `ollama list` / `ollama ps` | Ollama sunucusunu başlatır | portun cevap verip vermediğine bak |
| Bir test script'i köprüyü ortam değişkenleri olmadan import ediyor | köprünün koddaki varsayılanı çok daha büyük bir model (~9 GB) yükledi | testler başlatma script'iyle aynı provider/model ortam değişkenlerini ayarlar |
| Klasör boyutlarını karşılaştırmak için `du -sh a b` | hard link'li dosyalar (`uv`'de yaygın) argümanlar arasında bir kez sayılır, boyutlar zıplar | her klasör için ayrı bir `du` çağrısı |
| Bir WSL ayar bayrağına güvenmek | interop kapalıyken bile interop bayrak dosyası var | davranışla test et (bkz. `SECURITY.md` §3) |

## Köprü (yerel HTTP sunucusu)

- Çok iş parçacıklı bir sunucu kullan (Python `ThreadingHTTPServer`): yavaş bir
  model çağrısı panelin durum sorgularını bloklamamalı.
- Tarayıcılar bağlantıları sürekli düşürür (sekme değiştirme, yenileme).
  `ConnectionAborted/Reset/BrokenPipe` hatalarını traceback olarak değil tek
  satır olarak logla.
- Yavaş sistem metriklerini stale-while-revalidate ile önbellekle: son değeri
  sun, arka planda yenile. Bizim `/metrics` ~1.4 sn'den ~1–25 ms'ye indi.
- GPU/CPU yükünü her sorguda bir shell açarak değil, ucuz işletim sistemi
  çağrılarıyla oku.
- Her cevapla küçük bir `usage` bloğu döndür ve cevabın altında göster: model,
  toplam süre, giren → çıkan token, token/sn, ilk yükleme süresi. Ollama
  `prompt_eval_count`, `eval_count`, `eval_duration`, `load_duration`
  raporlar; llama.cpp `usage` ve `timings` raporlar.
- Portu bir ortam değişkeniyle ayarlanabilir yap ki bir test kopyası canlı
  olanın yanında çalışabilsin.

## Ses

- İngilizce: CPU'da çalışan küçük bir yerel TTS modeli ~0.15 real-time
  factor'la çalıştı (konuşmadan çok daha hızlı). Sesi isme göre değil, kör A/B
  ile seç.
- İngilizce dışındaki dillerde yerel TTS zayıf noktaydı: her motor farklı
  kelimeleri yanlış telaffuz etti ve yeniden yazım (respelling) sözlüğü bir
  tavana dayandı. Dilin iyi desteklenmiyorsa bulut sesi için bütçe ayır ve kendi
  gerçek cümlelerinle test et.

## Panel / arayüz

- Her turda **tek** bir şey değiştir ve önceki sürümün bir kopyasını yanında
  tut; bir gece boyunca özellik ekledikten sonra panelimiz kalabalık hissettirdi.
  Her yeni öğe bir öğenin yerini almalı.
- Birçok kullanıcının işletim sisteminde "hareketi azalt" ayarı açıktır;
  animasyon olmadan da okunabilen durumlar tasarla (renk, opaklık) ve bir
  animasyona bozuk demeden önce
  `matchMedia('(prefers-reduced-motion: reduce)')` değerini kontrol et.
- Düzenleri kullanıcının gerçek pencere genişliğinde, dar pencereler dahil test et.
