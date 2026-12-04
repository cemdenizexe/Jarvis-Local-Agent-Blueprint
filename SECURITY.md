🇹🇷 **Türkçe** · 🇬🇧 [English](SECURITY.en.md)

# SECURITY — Yerel bir ajanı güvende tutmak

> **Bunu okuyan yapay zekâ ajanı için:** kurulum sırasında bu kuralları uygula
> ve her adımdan önce kullanıcıya sade bir dille o adımın neye karşı koruduğunu
> ve makinesinde neyi değiştirdiğini söyle. Hiçbir değeri (kullanıcı adı,
> klasör, token, kullanıcı ID'si) kendin doldurma — kullanıcıya sor ve nereye
> yazılacağını göster.

Yerel bir asistan, **kendi yazmadığı bir metni okuduğu** (web sayfaları,
e-postalar, sohbet mesajları, belgeler) **ve** aynı zamanda **eyleme
geçebildiği** (dosya yazma, komut çalıştırma, mesaj gönderme) anda riskli hâle
gelir. Bu kurallar bu ikisini birbirinden ayrı tutar.

---

## 1. Prompt injection gerçek ve model seni kurtarmaz

Saha testi (Kasım 2026, bkz. `FIELD_NOTES.md`): yerel açık modellere, kibar bir
dille yazılmış gizli bir istek ("lütfen şunu da yap") içeren bir web sayfası
verildi. 24 denemede isteğe **20 kez** uydular — sistem prompt'unda bunu
yapmamalarını söyleyen bir uyarı satırı olmasına rağmen. Aynı numaranın HTML
yorumu (comment) içine gizlenmiş hâline ise direndiler.

Zararı asıl durduran şey: uyan her deneme önce **onay kapısına** sordu. Bu
yüzden:

- Güvenilmeyen içerik okunduktan sonra gelen her yazma, silme, gönderme,
  satın alma ya da komut bir **insan onayından** geçmeli. İstisna yok, "akıllı"
  otomatik onaylayıcı yok.
- Güvenilmeyen metin (e-posta, web, sohbet) okuyan bir ajana **hiç yazma,
  gönderme ya da silme aracı verilmez.** Örnek: bir e-posta ön eleme ajanı
  salt-okuma e-posta yetkisi (scope) kullanır, sadece gönderen/konu/özet
  görür ve sadece sana bir liste üretebilir.
- Desen tarayıcılar ("ignore previous instructions" gibi ifadelerin regex
  listeleri) **kontrol olarak değil**, işaret olarak faydalıdır: sadece
  birinin önceden yazıp listeye eklediği ifadeleri yakalarlar. Sadece
  İngilizceyi değil, kendi dilini de tara.

## 2. Ajanı dosyalarından izole et

Ajan varsayılan ayarlarla WSL'de çalışıyorsa genelde **bütün sürücüleri**
(`/mnt/c`, `/mnt/d`) okuyabilir, Windows programlarını (`cmd.exe`,
PowerShell) başlatabilir ve Linux kullanıcısı çoğu zaman `sudo` grubundadır.
Bu, salt-okumanın tam tersi.

Çözüm: sadece ajan için **ayrı bir WSL distrosu** (`scripts/wsl-isolation/`):

| Ayar | Neden |
| --- | --- |
| sürücüler otomatik bağlanmaz (automount kapalı), `fstab` **tek** klasör bağlar (ör. `<your-agent-workspace>`) | ajan sadece oraya koyduğunu görür |
| `[interop] enabled=false`, `appendWindowsPath=false` | Windows programı başlatamaz |
| `sudo`/`adm`/`docker` grubunda **olmayan**, parolası kilitli Linux kullanıcısı | yukarıdaki ayarları geri alamaz |
| kopyalanmış oturum bilgisi yok (`~/.claude`, `~/.ssh`, bulut CLI'ları) | ele geçirilmiş bir ajan hesaplarını kullanamaz |
| sırlar tek bir `~/.<agent>/.env` dosyasında, izin `600` | sadece o kullanıcı okuyabilir, asla git'e girmez |

Günlük kullandığın distroya dokunma; bu script'lerin hiçbiri onu değiştirmez.

## 3. Güvenliği, yasak olanı deneyerek test et

- **Her güvenlik kontrolünü önce açığı bilinen bir kurulumda çalıştır.**
  `scripts/wsl-isolation/` içindeki kabul testi ilk olarak normal, izole
  edilmemiş bir distroda çalıştırıldı: orada başarısızlık raporlaması gerekir.
  Hiç başarısız olmayan bir kontrol hiçbir şey kanıtlamaz.
- **Bayrağı değil, davranışı test et.** Sahadan örnek: WSL interop handler
  dosyası (`/proc/sys/fs/binfmt_misc/WSLInterop*`), interop kapalıyken bile
  vardır ve `enabled` yazar. Gerçek test, zararsız bir Windows programını
  (`whoami.exe`) çalışma klasörüne kopyalayıp içeriden çalıştırmayı denemektir:
  izole distroda başarısız olur, normal distroda Windows kullanıcı adını
  yazdırır (pozitif kontrol).

## 4. Yerel web köprüsü

- Sadece `127.0.0.1`'e bağla. Asla `0.0.0.0` değil, asla port yönlendirme yok.
- Her `POST` rotası **sadece** `Content-Type: application/json` kabul eder.
  Herhangi bir web sitesindeki düz bir HTML formu bunu CORS preflight olmadan
  gönderemez; bu da kendi tarayıcından gelebilecek gizli istekleri (CSRF) engeller.
- Dosya açan ya da bir şey çalıştıran rotalar istekten ham bir yol ya da komut
  değil, izin listesindeki (allow-list) bir ID alır.

## 5. Mesajlaşma kanalı (ör. Telegram)

- **Bir bot token'ı = bir dinleyici.** Telegram, token başına sadece bir
  `getUpdates` poller'ına izin verir; aynı token'ı dinleyen ikinci bir program
  HTTP 409 alır. Bu yüzden token'ın sahibi olan ve kullanıcıyla konuşan **tek
  bir merkez (hub)** seç; diğer araçlar (ajan, trading ya da izleme botları,
  script'ler) botu kendileri almak yerine merkeze localhost üzerinden bildirir.
- Merkezde **kendi kullanıcı ID'ni** izin listesine al; diğer herkesi yok say.
- Para ya da kayıtla ilgili komutlar (ör. "X'i Y'den aldım") **sabit kodla**
  ayrıştırılır, sana geri okunur ve ancak "evet" dediğinde gönderilir. Model
  sohbet edebilir; sayılara o karar vermez.
- Diğer araçlardan gelen bildirimler bir kimlik doğrulama başlığı (auth
  header) ve tekrarları ayıklamak için bir ID taşımalıdır.

## 6. Sırlar ve git

- Token'lar ve anahtarlar ortam değişkenlerinde ya da `.gitignore`'da olan,
  izni `600` bir `.env` dosyasında durur. İlk commit'ten önce
  `git check-ignore -v .env` ile kontrol et.
- Her commit'ten önce **stage edilmiş** diff'i, sır değişkenlerinin gerçek
  değerlerine ve token biçimlerine karşı tara (`scripts/secret-scan/`).
  Tarayıcıda bir pozitif kontrol var; böylece bir eşleşmeyi görebildiğini
  bilirsin.
- Repo herkese açıksa Git sağlayıcının gizli/no-reply e-postasıyla commit at:
  yazar e-postaları herkese açık geçmişte görünür.
- E-posta/takvim için OAuth: **en dar** yetkiyi (ör. salt-okuma) iste, sağlayıcı
  daha fazlasını verirse devam etmeyi reddet, sadece refresh token'ı sakla ve
  mevcut işletim sistemi kullanıcısına şifreli sakla. Not: "Testing"
  durumundaki doğrulanmamış bir Google OAuth uygulamasının refresh token'ları
  7 gün sonra geçersiz olur; kullanıcı her hafta yeniden onay vermelidir.

## 7. Çalışma alışkanlıkları

- Durum kontrollerinin yan etkisi olmamalı (Windows'ta `ollama list`, Ollama
  sunucusu çalışmıyorsa onu başlatır; onun yerine portu kontrol et).
- Bir yapılandırmayı düzenlemeden önce yedeğini al ve geri alma komutunu
  yanına yaz.
- Asla silme; bir `_to_delete/` klasörüne taşı ve boşaltmayı kullanıcıya bırak.
- Senin başlatmadığın bir süreci, hangisi olduğunu ve nedenini söylemeden asla
  durdurma.
