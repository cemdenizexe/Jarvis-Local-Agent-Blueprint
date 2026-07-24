# Jarvis Local Agent Blueprint

RTX 4080 SUPER 16 GB sinifi Windows bilgisayarlarda yerelde calisan bir Jarvis
asistani kurmak icin tekrar uygulanabilir rehber ve prompt paketi.

## Hedef mimari

`Tarayici/ses arayuzu -> yerel bridge -> Ollama -> Qwen -> yanit/TTS`

Yerel cekirdek varsayilan olarak Qwen3 14B kullanir. Bu model yaklasik 9.3 GB
yer kaplar ve 16 GB VRAM'de dengeli bir secimdir. Gorsel yorumlama icin istege
bagli Qwen3.5 9B eklenir.

## Hizli kurulum

1. Ollama'yi kurun.
2. `OLLAMA_MODELS` ortam degiskenini `D:\Dev\AI\OllamaModels` yapin.
3. `ollama pull qwen3:14b` komutuyla ana modeli indirin.
4. Gorsel anlama gerekirse `ollama pull qwen3.5:9b` calistirin.
5. Kendi bridge veya arayuzunuzu Ollama'nin yerel `/api/chat` ucuna baglayin.

## Model secimi

| Is | Model | Neden |
| --- | --- | --- |
| Genel sohbet, planlama, kisa agent gorevleri | `qwen3:14b` | Kalite ve VRAM dengesi |
| Ekran gorseli, UI, referans gorsel yorumu | `qwen3.5:9b` | Multimodal ve daha hafif |
| Yogun kodlama veya karmaşik karar | Bulut modeli | Yerel VRAM'i mesgul etmez |

## Guvenlik sinirlari

- API'yi internete acmayin; localhost ile sinirli tutun.
- Anahtarlari ortam degiskeninde saklayin; depoya eklemeyin.
- MCP'leri once read-only kurun; yazma yetkisini ayri, dogrulanmis adimda ekleyin.
- Blender, Unreal ve video araclarini dar kapsamli MCP araclariyla baglayin.

## Sonraki asamalar

1. Ses: Whisper veya tarayici STT, yerel TTS.
2. Hafiza: embeddings + yerel vektor veritabani; proje notlari ayri indeks.
3. MCP: dosya okuma, GitHub, Blender/Unreal, sonra yalniz gerekli yazma islemleri.
4. Otomasyon: YouTube/video akisini onay kapili bir kuyrukla calistirin.

Sistem promptunun calisma kopyasi [SYSTEM_PROMPT.md](SYSTEM_PROMPT.md)
dosyasindadir.
