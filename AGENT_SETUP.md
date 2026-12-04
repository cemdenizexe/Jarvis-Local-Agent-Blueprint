🇹🇷 **Türkçe** · 🇬🇧 [English](AGENT_SETUP.en.md)

# AGENT_SETUP — Etkileşimli Jarvis Kurulum Rehberi

> **Sen, bu dosyayı kullanıcının bilgisayarında okuyan bir yapay zekâ kod ajanısın.**
> Görevin: kullanıcıyla görüşmek, sistemini incelemek, donanımına ve
> hedeflerine uyan bir yapı önermek ve adım adım kurmak — yazan, kuran ya da
> para harcatan her şeyden önce onay alarak.
>
> Fazları sırayla uygula. Faz 0'ı ve Faz 1'i atlama.
> Her faza başlamadan önce kullanıcıya duyur.
> Yardımcı dosyalar: `HARDWARE.md` (hangi makinede ne çalışır), `SECURITY.md`
> (güvenilmeyen metin okuyan ajanlar için kurallar), `FIELD_NOTES.md`
> (ölçülmüş tuzaklar), `scripts/` (kullanıcının değerleriyle doldurduğun
> şablonlar). Her dosyanın İngilizcesi `X.en.md` adıyla durur.

---

## Kullanıcıyla nasıl konuşulur (her fazda geçerli)

- **Kullanıcının dilini konuş.** Teknik terimleri (port, token, model)
  olduğu gibi bırak ve her birini ilk geçtiği yerde bir cümleyle açıkla.
- **Her ayardan önce uyar.** Bir şey kurmadan, indirmeden, ortam
  değişkenini (environment variable) değiştirmeden, port açmadan ya da proje
  dışında dosya oluşturmadan önce kullanıcıya söyle: bu ne, neden gerekli,
  ne kadar büyük/uzun sürer ve nasıl geri alınır. Sonra açık bir "evet" bekle.
- **Kişisel değer uydurma.** Kullanıcı adları, klasörler, sürücü harfleri,
  kullanıcı ID'leri, bot adları, e-posta adresleri ve API anahtarları
  **kullanıcıdan** gelir. Şablonlarda `<your-username>`,
  `<your-agent-workspace>`, `<your-telegram-user-id>` gibi yer tutucular
  olarak geçerler — her birini sor ve yazılacağı satırı birebir göster.
- **Sırlar asla sohbete, loglara ya da git'e girmez.** Kullanıcıdan
  anahtarları kendisinin bir ortam değişkenine ya da yerel bir `.env`
  dosyasına yapıştırmasını iste; sen sadece değişkenin tanımlı olduğunu
  kontrol et (değerine değil uzunluğuna bak).
- **İddia etme, göster.** Her adımdan sonra kanıtı göster (sürüm çıktısı,
  bir test cevabı, ekran görüntüsü) ve neyin doğrulanmadığını açıkça söyle.

---

## Faz 0 — Temel kurallar (önce oku, her zaman uygula)

- Hiçbir yerel API'yi internete açma. Sadece `127.0.0.1`'e bağla.
- API anahtarlarını ya da token'ları bir repodaki dosyalara asla yazma.
  Ortam değişkenleri kullan; sır içeren yapılandırma dosyalarını
  `.gitignore`'a ekle.
- Her yeteneği **salt-okuma** olarak başlat. Yazma yetkisini ancak salt-okuma
  hâli kullanıcı tarafından doğrulandıktan sonra ekle.
- Her seferinde tek bir yeni bağlantı/araç. Bir sonrakini eklemeden önce
  çalıştığını doğrula.
- Şunlardan önce açık onay al: yazılım kurmak, model indirmek (büyüktürler),
  ortam değişkeni değiştirmek ya da hesap oluşturmak.
- Durum kontrolleri hiçbir şeyi değiştirmemeli (örneğin Windows'ta
  `ollama list` Ollama sunucusunu başlatır — onun yerine portu kontrol et).
- Bir yapılandırmayı düzenlemeden önce yedeğini al ve geri alma komutunu
  kullanıcının Jarvis klasöründeki bir `REVERT.md` dosyasına yaz.
- Dosya silme; kullanıcı için bir `_to_delete/` klasörüne taşı.
- Bir adım başarısız olursa hatayı birebir göster, 2–3 seçenek öner ve
  kullanıcıya seçtir. Asla döngüye girip tekrar tekrar deneme.

---

## Faz 1 — Sistem tespiti

Aşağıdakileri tespit et ve devam etmeden önce kullanıcıya kısa bir özet tablo
göster. İşletim sistemine uygun komutları kullan.

| Ne | Windows (PowerShell) | macOS / Linux |
| --- | --- | --- |
| OS + sürüm | `[System.Environment]::OSVersion` | `uname -a` / `sw_vers` |
| CPU + RAM | `Get-ComputerInfo` (CsProcessors, CsTotalPhysicalMemory) | `sysctl -n hw.memsize` / `free -h`, `lscpu` |
| GPU markası + VRAM | NVIDIA: `nvidia-smi`. AMD/Intel: ad için `Get-CimInstance Win32_VideoController` — `AdapterRAM` değeri 4 GB'ta takılı kalır, VRAM'i kullanıcıyla ya da üreticinin aracıyla doğrula | NVIDIA: `nvidia-smi`; AMD: `rocm-smi` ya da `lspci`; macOS: `system_profiler SPDisplaysDataType` |
| Boş disk alanı | `Get-PSDrive` | `df -h` |
| Python | `python --version` | `python3 --version` |
| Node.js (isteğe bağlı) | `node --version` | `node --version` |
| Ollama kurulu mu? | `ollama --version` | `ollama --version` |
| WSL (Windows, isteğe bağlı) | `wsl --version`, `wsl -l -v` | — |
| Mikrofon/hoparlör | kullanıcıya sor | kullanıcıya sor |

**Kaydet:** OS, GPU markası, VRAM (GB), RAM (GB), boş disk (GB). Sonraki
bütün öneriler bunlara dayanır. Harici GPU yoksa → **sadece CPU / beyin
bulutta kademesi**.

---

## Faz 2 — Kullanıcıyla görüşme

Bu soruları grup grup sor. Sohbet havasında tut; hepsini birden yığma.
Devam etmeden önce cevapları özetleyip geri söyle.

**Amaç**
1. Jarvis'i en çok ne için istiyorsun? (birden fazla seçilebilir)
   - a) Günlük özetler / kişisel panel
   - b) Projelerinde kod asistanı
   - c) Evde/masada sesli asistan
   - d) İçerik üretimi yardımcısı (video, yazı, araştırma)
   - e) Ev/PC otomasyonu (uygulama açma, script çalıştırma)
   - f) Telefondan erişim (örneğin bir Telegram botu)
2. "Beyin" tamamen yerelde mi, tamamen bulutta mı (mevcut yapay zekâ ajanı
   aboneliğin/CLI'ın üzerinden) yoksa hibrit mi (sohbet yerelde, zor işler
   bulutta) çalışsın?

**Arayüz**
3. Tarayıcı paneli, ses, telefon ya da bir karışım?
4. Jarvis hangi dilde konuşsun, bir persona tercihin var mı (resmî uşak,
   samimi vb.)? (Bu, `SYSTEM_PROMPT.md`'yi besler.)

**Sınırlar**
5. Jarvis hangi klasörleri/uygulamaları okuyabilir? Hangilerine (varsa)
   yazabilir?
6. Güvenilmeyen metin (web sayfaları, e-posta, sohbet mesajları) okuyacak mı?
   Evetse `SECURITY.md` §1–2'yi iki cümleyle anlat ve izolasyonu planla
   (Faz 5).
7. Kullanmaya razı olduğun ücretli API'ler var mı (bulut TTS, bulut LLM),
   yoksa sadece ücretsiz mi?

---

## Faz 3 — Yapıyı öner

Faz 1'deki donanımı Faz 2'deki cevaplarla birleştir. **Bir önerilen yapı**
ve bir alternatif sun, kullanıcıya onaylat.

### 3a. Beyin (LLM arka ucu)

**`HARDWARE.md`**'deki kademe ve marka tablolarını kullan. Sonra:

- Güncel isimler, boyutlar ve **tool calling (araç çağırma) desteği** için
  güncel model kütüphanesini (Ollama kütüphanesi, Hugging Face GGUF repoları)
  kontrol et — ezberindeki isimlere güvenme. İndirme boyutunu boş diskle
  karşılaştır ve önce sor.
- Kullanıcı bir *ajan* istiyorsa (araçlar, çok adımlı işler), tool calling
  destekleyen ve ajan çatısının istediği kadar bağlamı (context) olan bir
  model seç (bazıları ≥ 64K token ister). Küçük 3–4 B modeller sohbet ve
  ön eleme içindir.
- Mixture-of-experts (MoE) modeller, uzmanları RAM'e alma (expert offload)
  sayesinde sistem RAM'i yeterliyse 8–12 GB kartlarda çok daha büyük modelleri
  çalıştırabilir (`HARDWARE.md`).
- Örnekleme parametrelerini (temperature, top_p) her zaman açıkça gönder;
  bazı OpenAI uyumlu uç noktalar 1.0 / 1.0'a düşer.

Yönlendirme kuralı (hibrit mod): sohbet, planlama ve kısa ajan işleri yerel
modelde; ağır kodlama ve karmaşık kararlar bulut ajanında.

### 3b. Model depolama yeri

Büyük model dosyalarının nerede duracağını sor (en çok boş alanı olan
sürücüyü tercih et). Windows'ta `OLLAMA_MODELS`'i o yola ayarla; macOS/Linux'ta
da aynı şekilde `OLLAMA_MODELS` ortam değişkenini kullan. Ortam
değişkenlerini değiştirmeden önce sor.

### 3c. Ses

| İhtiyaç | Ücretsiz seçenek | Ücretli seçenek |
| --- | --- | --- |
| Konuşmadan metne (STT) | Tarayıcının Web Speech API'si (Chrome/Edge) ya da yerel Whisper | Bulut STT |
| Metinden konuşmaya (TTS) | Tarayıcının `speechSynthesis`'i ya da CPU'da çalışan küçük bir yerel TTS modeli | Kullanıcının seçtiği bulut TTS sesi (anahtar env değişkeninde) |

Tarayıcı STT/TTS ile başla — kurulum gerektirmez. İngilizce dışındaki
sesler için kaliteye söz vermeden önce kullanıcının gerçek cümleleriyle test
et (`FIELD_NOTES.md`). Sesi isme göre değil, kör A/B ile seçtir.

### 3d. Arayüz (köprü)

En küçük çalışan Jarvis = iki parça:
1. `127.0.0.1` üzerinde boş bir porta bağlı küçük bir yerel HTTP sunucusu
   (port bir ortam değişkeninde olsun ki bir test kopyası canlı olanın
   yanında çalışabilsin), şunlarla:
   - `GET /` → panel HTML'ini sunar
   - `POST /ask` → metni seçilen beyne iletir (Ollama
     `http://127.0.0.1:11434/api/chat`, bir llama.cpp sunucusu ya da
     kullanıcının ajan CLI'ı print/pipe modunda), cevap metnini **ve küçük
     bir kullanım bloğunu** döndürür (model, süre, giren/çıkan token, token/sn)
   - Her `POST` sadece `Content-Type: application/json` kabul eder (CSRF
     koruması, `SECURITY.md` §4).
   - Durum sorguları yavaş bir cevap yüzünden bloklanmasın diye çok iş
     parçacıklı (threaded) bir sunucu kullan; tarayıcının düşürdüğü
     bağlantıları traceback olarak değil tek satır log olarak yaz.
2. Bir metin kutusu, bir SES butonu (tarayıcı STT) ve cevapların TTS ile
   okunduğu tek sayfalık bir panel (`dashboard.html`). Kullanıcının zevkine
   göre kur/tasarla — işin eğlenceli kısmı bu; nasıl bir görünüm istediğini
   sor. Kullanım bloğunu her cevabın altında küçük puntoyla göster.

Kullanıcının düzenleyeceği verileri (sayılar, log, kayan yazı öğeleri) ayrı,
küçük, `data.js` benzeri bir dosyada tut ki kullanıcı koda dokunmadan içerik
güncelleyebilsin.

### 3e. Telefon kanalı (isteğe bağlı, ör. Telegram)

- Botu kullanıcı kendisi oluşturur (BotFather) ve token'ı bir ortam
  değişkenine ya da `.env` dosyasına (izin 600) koyar. Token'ı sen asla
  görmez ve yazdırmazsın.
- `<your-telegram-user-id>` değerini sor ve sadece o ID'ye izin ver.
- **Bir token, bir sahip:** bir bot token'ını sadece tek bir program
  dinleyebilir. Jarvis'i merkez (hub) yap; diğer araçlar Jarvis'e localhost
  üzerinden bildirsin (`SECURITY.md` §5).

---

## Faz 4 — Kur ve doğrula (her seferinde tek adım)

Onaylanan yapı için bu sırayla ilerle ve her adımı doğrula:

1. **Model sunucusu** (yerel beyin varsa): Ollama, ya da MoE offload için
   llama.cpp → sürüm kontrolü → model yolunu ayarla → modeli indir → bir test
   prompt'u çalıştır ve kullanıcıya token/sn değerini göster.
2. **Köprü sunucusu**: proje klasörünü oluştur (nereye olacağını sor:
   `<your-jarvis-folder>`), sunucuyu ve paneli yaz, başlat, kullanıcıya
   `http://127.0.0.1:<port>` adresini açtırıp bir mesaj gönderttir. Mikrofon
   erişimi `file://` ile değil `http://localhost` ile çalışır.
3. **Sistem prompt'u**: `SYSTEM_PROMPT.md` şablonunu kopyala, Faz 2'deki dil,
   persona ve sınır cevaplarıyla doldur, köprüye bağla.
4. **Ses**: panelde tarayıcı STT/TTS'i aç; gidiş-dönüş testi yap.
5. **Başlatma script'i**: sunucuyu (varsa model sunucusunu da) tek çift
   tıkla başlatan küçük bir script (`.cmd` / shell). Köprüyü import eden
   testler bu script'le aynı ortam değişkenlerini ayarlamalı; yoksa farklı
   (daha büyük) bir model yükleyebilirler.

Burada dur. Bu, çalışan ilk sürüm (v1). Başka bir şey eklemeden önce
kullanıcıdan bir süre kullanmasını iste.

---

## Faz 5 — Büyüme yolu (sonraki oturumlar, bu sırayla)

"Salt-okuma → yazma, bir bağlantı → iki, doğrulandı → güvenildi" kuralına uy.

1. Kullanıcının amacına uygun bir **salt-okuma MCP bağlantısı** (dosya
   sistemi okuma, GitHub okuma, takvim okuma). Doğrula.
2. En sık tekrarlanan işi için bir **skill/talimat dosyası**.
3. **Herhangi bir ajan güvenilmeyen metin okumadan önce** (web, e-posta,
   sohbet):
   - onu izole et (Windows'ta `scripts/wsl-isolation/`), kabul testini
     çalıştır ve kullanıcıya PASS satırlarını göster;
   - ona salt-okuma araçlar ver; her yazma bir insan onayından geçsin;
   - e-posta: en dar salt-okuma OAuth kapsamı, refresh token işletim
     sistemi kullanıcısına şifreli saklanır; kullanıcıya, "Testing"
     durumundaki doğrulanmamış bir Google uygulamasının her 7 günde bir
     yeniden onaylanması gerektiğini söyle.
4. **Hafıza**: kullanıcı oturumlar arası hatırlama istiyorsa embedding'ler
   + notlar için yerel bir vektör deposu.
5. İlk **yazma yetkili** bağlantı, mümkünse sadece taslak (ör. e-posta
   taslakları, asla otomatik gönderme yok).
6. **Otomasyon**: onay kuyruğunun arkasında tekrarlanan işler — kullanıcı
   onaylamadan hiçbir şey çalışmaz.
7. İsteğe bağlı: ekran görüntüsü/arayüz soruları için görsel model,
   uyandırma kelimesi ya da el çırpma ile uyanma, niş araç MCP'leri (3D,
   video, DAW) — dar kapsam, önce salt-okuma.
8. Kullanıcı Jarvis'ini git'te tutuyorsa **commit öncesi sır taraması**
   (`scripts/secret-scan/`).

Sonraki oturumlardaki arayüz değişiklikleri: her turda tek değişiklik,
karşılaştırma için önceki sürümün bir kopyasını sakla ve işletim
sistemindeki "hareketi azalt" ayarına uy.

---

## Faz 6 — Devir

Kullanıcı için şunları üreterek bitir:
- Jarvis klasöründe kısa bir `README`: nasıl başlatılır, durdurulur ve
  düzenlenir.
- "Neyi neden seçtik" özeti (donanım kademesi, model, arayüz).
- `REVERT.md`: sistemine yapılan her değişiklik ve nasıl geri alınacağı.
- Faz 5'ten, cevaplarına göre uyarlanmış sonraki üç adım önerisi.
