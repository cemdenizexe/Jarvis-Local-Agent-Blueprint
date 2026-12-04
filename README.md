<div align="center">

<img src="assets/banner.svg" alt="JARVIS // LOCAL AGENT — blueprint.init --local-first --agent-ready" width="100%">

![read_by](https://img.shields.io/badge/okuyan-AI__ajanlar-00ff41?style=flat-square&labelColor=000000)
![mode](https://img.shields.io/badge/mod-%C3%B6nce__yerel-00ff41?style=flat-square&labelColor=000000)
![os](https://img.shields.io/badge/os-win%20%7C%20mac%20%7C%20linux-00ff41?style=flat-square&labelColor=000000)
![gpu](https://img.shields.io/badge/gpu-0%20to%2024GB%2B-00ff41?style=flat-square&labelColor=000000)
![status](https://img.shields.io/badge/durum-blueprint-00ff41?style=flat-square&labelColor=000000)

🇹🇷 **`türkçe`** · 🇬🇧 [`english`](README.en.md)

[`hızlı_başlangıç`](#_-hızlı_başlangıç) · [`mimari`](#_-mimari) · [`donanım`](#_-donanım) · [`güvenlik`](#_-güvenlik) · [`sss`](#_-sss)

</div>

```text
> uyan.
> bilgisayarın kendi asistanını çalıştırabilir.
> rehberi takip et.
```

---

## `>_` whoami

Bu repo kurduğun bir uygulama değil. **Yapay zekâ kod ajanının seninle
birlikte okuyup uyguladığı bir kurulum rehberi:** bilgisayarını tarar, sana
sorular sorar, donanımına uyan bir yapı seçer ve adım adım kurar — her
değişiklikten önce seni uyararak.

Sonunda elinde bir **Jarvis** olur: `localhost` üzerinde çalışan bir panel ve
sesli asistan. Arkasında yerel bir model (ya da kullandığın bulut ajanı)
vardır ve her seferinde doğrulanmış tek bir yetenek eklenerek büyür.

```text
[ ok ] içinde kimsenin kişisel ayarı yok
[ ok ] her kullanıcı adı / klasör / anahtar bir yer tutucu:  <kullanıcı-adın>
[ ok ] ajan her birini sana sorar
```

## `>_` hızlı_başlangıç

```text
$ yapay zekâ kod ajanını aç         # Claude Code, Cursor, Copilot CLI, ...
$ bu repoyu ver
$ şunu yapıştır:

  Bu repodaki AGENT_SETUP.md dosyasını oku ve uygula. Önce bana sorular sor,
  sistemimi incele ve yerel Jarvis'imi adım adım kur. Her değişiklikten önce
  beni uyar ve kişisel bir değeri tahmin etmek yerine bana sor.

$ cevapla, onayla, tarayıcında test et
```

Çalışan ilk sürüm = yerel bir sunucu + bir panel. Gerisi sonra, her seferinde
tek adım.

## `>_` mimari

```text
   ┌──────────┐   ses / metin   ┌──────────────┐
   │   SEN    │ ──────────────> │    PANEL     │
   └──────────┘                 │  localhost   │
   ┌──────────┐       bot       └──────┬───────┘
   │  TELEFON │ ──────────────┐        │
   └──────────┘               v        v
                        ┌─────────────────────┐        ┌──────────────────────┐
                        │    YEREL KÖPRÜ      │──────> │ BEYİN                │
                        │    127.0.0.1        │        │  yerel: llama.cpp /  │
                        │    onay kapısı      │        │         Ollama       │
                        └──┬───────────────┬──┘        │  zor:   bulut ajanı  │
                           │               │           └──────────────────────┘
                           v               v
                    ┌────────────┐  ┌─────────────────────────────┐
                    │ SES ÇIKIŞI │  │ İZOLE AJAN (kendi distrosu) │
                    │ TTS        │  │ salt-okuma · tek klasör     │
                    └────────────┘  │ yazma -> senin onayın       │
                                    └─────────────────────────────┘
```

```text
FAZ    GÖREV                      AJANIN SENİNLE YAPTIĞI
─────  ─────────────────────────  ─────────────────────────────────────────────
 0     temel_kurallar             sadece localhost · sırlar env'de · önce salt-okuma
 1     tespit                     OS · GPU markası · VRAM · RAM · disk — tahmin yok
 2     görüşme                    amaç · arayüz · dil · okuma/yazma kapsamı
 3     öneri                      makinene göre bir yapı + bir alternatif
 4     kur_ve_doğrula             model sunucusu > köprü > prompt > ses > tek tık başlat
 5     büyüt                      bağlantılar · hafıza · telefon · izolasyon, tek tek
 6     devir                      README · "neyi neden seçtik" · REVERT.md
```

Rehberin tamamı → [`AGENT_SETUP.md`](AGENT_SETUP.md)

## `>_` donanım

```text
GPU BELLEĞİ     BEKLENTİ
──────────────  ──────────────────────────────────────────────────────────────
yok / <6 GB     beyin olarak bulut ajanı; yerelde sadece küçük sohbet
8 GB            sohbet için küçük modeller; uzmanları RAM'e alınmış büyük MoE
12 GB           sağlam asistan; ~35B MoE, offload ile ~20–35 tok/s (raporlanan)
16 GB           tam yerel ajan: 26–35B MoE @ 64K bağlam, ~100–135 tok/s [ölçüldü]
24 GB+          en güçlü tek GPU kurulumu; RAM offload ile 100B+ MoE
```

NVIDIA · AMD · Intel · Apple, sistem gereksinimleri ve kaynaklar →
[`HARDWARE.md`](HARDWARE.md)

## `>_` güvenlik

```text
[!] yerel modeller kibar gizli talimatlara uyuyor
    bir web sayfasına gömülen isteğe 24 denemenin 20'sinde uydular — uyarı satırına rağmen.
    asıl kontrol prompt değil, onay.

[!] okumak != eyleme geçmek
    web / e-posta / mesaj okuyan ajana yazma, gönderme ya da silme aracı verilmez.

[!] ajanı izole et
    kendi WSL distrosu · tek bağlı klasör · Windows programı yok · yönetici yetkisi yok
    + kendin çalıştırdığın bir kabul testi.

[!] yasak olanı deneyerek test et
    önce açığı bilinen bir kurulumda.
```

Ayrıntılar → [`SECURITY.md`](SECURITY.md) · ölçüm notları → [`FIELD_NOTES.md`](FIELD_NOTES.md)

## `>_` ağaç

```text
.
├── README.md · README.en.md        bu sayfa (TR · EN)
├── AGENT_SETUP(.en).md             ajanının takip ettiği kurulum rehberi
├── HARDWARE(.en).md                GPU belleğine ve markasına göre kademeler, gereksinimler
├── SECURITY(.en).md                güvenilmeyen metin okuyan ajanlar için kurallar
├── FIELD_NOTES(.en).md             ölçülmüş sonuçlar ve tuzaklar (16 GB GPU, Kasım 2026)
├── SYSTEM_PROMPT(.en).md           yer tutuculu persona şablonu
├── assets/                         banner
└── scripts/
    ├── wsl-isolation/              kilitli WSL distrosu + kabul testi (Windows)
    └── secret-scan/                commit öncesi gerçek sır taraması (PowerShell + bash)

her doküman: X.md = Türkçe (varsayılan) · X.en.md = English
```

## `>_` sss

<details>
<summary><code>GPU şart mı?</code></summary>

Hayır. GPU yoksa rehber, beyin olarak mevcut bulut yapay zekâ ajanını kullanır;
panel, ses ve araçlar yine yerelde kalır.
</details>

<details>
<summary><code>verilerim bilgisayarımdan çıkar mı?</code></summary>

Sadece bulut parçaları seçersen (bulut modeli ya da bulut sesi). Varsayılan
olarak her şey `127.0.0.1` üzerinde çalışır ve internete hiçbir şey açılmaz.
</details>

<details>
<summary><code>AMD kartım var. çalışır mı?</code></summary>

Genelde evet. Windows'ta en az kısıtlı başlangıç llama.cpp'nin **Vulkan**
sürümüdür; AMD'de Ollama için desteklenen bir kart ve sürücü gerekir. Ajan
önce senin kartını tam olarak kontrol eder — bkz. `HARDWARE.md`.
</details>

<details>
<summary><code>sadece windows için mi?</code></summary>

Rehber Windows, macOS ve Linux'u kapsar. İzolasyon script'leri Windows + WSL
içindir; Linux/macOS'ta `SECURITY.md`'deki aynı kurallarla ayrı bir kullanıcı,
container ya da sanal makine kullan.
</details>

<details>
<summary><code>hangi yapay zekâ ajanıyla çalıştırmalıyım?</code></summary>

Dosya okuyabilen ve onayınla komut çalıştırabilen herhangi bir kod ajanı.
Rehber bu yüzden bilerek düz Markdown.
</details>

## `>_` katkı

Kendi donanımında bir şey mi ölçtün? Sayılarınla bir issue ya da PR aç ve
dokümanlardaki gibi etiketle: **[M]** ölçüldü · **[R]** raporlandı (link ile)
· **[C]** hesaplandı. Loglarda ve ekran görüntülerinde kişisel bilgi olmasın.

## `>_` lisans

```text
[ -- ] henüz seçilmedi
```

## `>_` değişiklikler

```text
2026-12  Türkçe (varsayılan) + İngilizce dokümanlar · donanım kademeleri · güvenlik kuralları
         saha notları · izolasyon + sır taraması şablonları · ajan her değişiklikten önce uyarır
         · kişisel değerler için yer tutucular
2026-07  ilk sürüm: makineden bağımsız, ajanın yürüttüğü kurulum rehberi
```

---

<div align="center">

```text
> iletim sonu_
```

</div>
